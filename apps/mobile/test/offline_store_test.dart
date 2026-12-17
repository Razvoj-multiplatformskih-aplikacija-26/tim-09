import 'dart:io';

import 'package:domain/domain.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/data/fake_car_wash.dart';
import 'package:mobile/data/offline/drift_wash_store.dart';
import 'package:mobile/data/offline/local_database.dart';
import 'package:mobile/data/offline/offline_auth_repository.dart';
import 'package:mobile/dependencies.dart';
import 'package:use_cases/testing.dart';
import 'package:use_cases/use_cases.dart';

import 'support.dart';

const marko = AppDependencies.currentClient;
const ana = User(id: UserId('u-other'), username: 'ana', role: Role.client);

/// Lokalna baza, server u memoriji i prijava, kao u aplikaciji, ali bez ekrana.
final class Device {
  Device(QueryExecutor executor, {InMemoryWashRequests? server, InMemoryAuth? remote, TestClock? clock})
    : clock = clock ?? TestClock(testNow) {
    this.remote =
        remote ??
        InMemoryAuth(application: ClientApplication.mobile, users: AppDependencies.demoUsers, clock: this.clock);
    this.server =
        server ??
        createFakeCarWash(clock: this.clock, currentUser: () => this.remote.currentUser, latency: Duration.zero);
    db = LocalDatabase(executor);
    store = DriftWashStore(db: db, remote: this.server, activeSession: () => auth.activeSession(), clock: this.clock);
    auth = OfflineAuthRepository(remote: this.remote, store: store, clock: this.clock);
  }

  final TestClock clock;
  late final InMemoryAuth remote;
  late final InMemoryWashRequests server;
  late final LocalDatabase db;
  late final DriftWashStore store;
  late final OfflineAuthRepository auth;

  late final sync = WashSync(queue: store, sender: server, activeSession: auth.activeSession, clock: clock);

  Future<WashRequest> view(User user, bool Function(WashRequest) where) async {
    final snapshot = await store.watch(user.id, const RequestQuery(scope: RequestScope.mine, limit: 50)).first;
    return snapshot.page.items.firstWhere(where);
  }

  Future<OfflineRequestsSnapshot> snapshot(User user) =>
      store.watch(user.id, const RequestQuery(scope: RequestScope.mine, limit: 50)).first;

  Future<Result<WashRequest>> record(User user, WashRequest request, WashChangeKind kind) => store.enqueue(
    WashChange(
      key: WashChange.newKey(),
      ownerId: user.id,
      requestId: request.id,
      kind: kind,
      expectedVersion: request.version,
      reason: kind == WashChangeKind.cancel ? 'Otkazao klijent.' : '',
    ),
  );

  Future<void> close() async {
    await sync.close();
    await auth.dispose();
    await db.close();
  }
}

bool _submitted(WashRequest request) => request.status is Submitted;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('carwash-offline-'));
  tearDown(() => dir.deleteSync(recursive: true));

  test('lokalni unos: projekcija i operacija u istoj transakciji, potvrđeni zapis ostaje odvojen', () async {
    final device = Device(NativeDatabase.memory());
    addTearDown(device.close);
    await device.auth.login(username: 'marko', password: 'DemoPass123!');
    await device.store.refresh(marko.id);
    final before = await device.view(marko, _submitted);

    final result = await device.record(marko, before, WashChangeKind.cancel);
    expect(result.isSuccess, isTrue);
    final snapshot = await device.snapshot(marko);
    expect(snapshot.pending, {before.id});
    expect((await device.store.watchRequest(marko.id, before.id).first)!.status, isA<Cancelled>());
    final confirmed = await (device.db.select(
      device.db.confirmedRequests,
    )..where((r) => r.requestId.equals(before.id.value))).getSingle();
    expect(confirmed.body, contains('"submitted"'));
    expect(await device.db.select(device.db.queuedChanges).get(), hasLength(1));
  });

  test('lokalno pravilo odbija radnju bez upisa; zastarela verzija se ne upisuje', () async {
    final device = Device(NativeDatabase.memory());
    addTearDown(device.close);
    await device.auth.login(username: 'marko', password: 'DemoPass123!');
    await device.store.refresh(marko.id);
    final request = await device.view(marko, _submitted);
    final stale = request.copyWith(version: request.version + 3);

    expect((await device.record(marko, stale, WashChangeKind.cancel)).errorOrNull, isA<RequestChanged>());
    expect((await device.record(marko, request, WashChangeKind.start)).errorOrNull, isA<NotAllowed>());
    expect(await device.db.select(device.db.queuedChanges).get(), isEmpty);
    expect(await device.db.select(device.db.projections).get(), isEmpty);
  });

  test('perač: početak i završetak se vezuju ključem i verzijom, pa se šalju redom', () async {
    final device = Device(NativeDatabase.memory());
    addTearDown(device.close);
    await device.auth.login(username: 'nikola', password: 'DemoPass123!');
    await device.store.refresh(washerUser.id);
    final accepted = await device.view(washerUser, (r) => r.status is Accepted);

    await device.record(washerUser, accepted, WashChangeKind.start);
    final started = await device.store.watchRequest(washerUser.id, accepted.id).first;
    expect(started!.status, isA<InProgress>());
    expect(started.version, accepted.version + 1);
    await device.record(washerUser, started, WashChangeKind.complete);

    final rows = await (device.db.select(device.db.queuedChanges)..orderBy([(r) => OrderingTerm.asc(r.seq)])).get();
    expect(rows.map((r) => r.kind), ['start', 'complete']);
    expect(rows[1].previousKey, rows[0].changeKey);
    expect(rows[1].expectedVersion, accepted.version + 1);

    await device.sync.sync();
    expect(device.server.appliedChanges, [rows[0].changeKey, rows[1].changeKey]);
    expect(await device.db.select(device.db.queuedChanges).get(), isEmpty);
    expect(await device.db.select(device.db.projections).get(), isEmpty);
    expect((await device.store.watchRequest(washerUser.id, accepted.id).first)!.status, isA<Completed>());
  });

  test('confirm sa novijom lokalnom operacijom ponovo izvodi njenu projekciju iz potvrđenog zapisa', () async {
    final device = Device(NativeDatabase.memory());
    addTearDown(device.close);
    await device.auth.login(username: 'nikola', password: 'DemoPass123!');
    await device.store.refresh(washerUser.id);
    final accepted = await device.view(washerUser, (r) => r.status is Accepted);
    await device.record(washerUser, accepted, WashChangeKind.start);
    final started = (await device.store.watchRequest(washerUser.id, accepted.id).first)!;
    await device.record(washerUser, started, WashChangeKind.complete);

    final first = (await device.store.first(washerUser.id))!.change;
    final confirmed = (await device.server.send(first)).valueOrNull!;
    await device.store.confirm(first, confirmed);

    final view = (await device.store.watchRequest(washerUser.id, accepted.id).first)!;
    expect(view.status, isA<Completed>());
    expect(view.version, confirmed.version + 1);
    expect((await device.snapshot(washerUser)).pending, {accepted.id});
  });

  test('confirm sa null uklanja zapis iz keša; reject vraća potvrđeni prikaz i čuva razlog', () async {
    final device = Device(NativeDatabase.memory());
    addTearDown(device.close);
    await device.auth.login(username: 'marko', password: 'DemoPass123!');
    await device.store.refresh(marko.id);
    final requests = (await device.snapshot(marko)).page.items.where((r) => r.status is Submitted).toList();
    final request = requests.first;

    await device.record(marko, request, WashChangeKind.cancel);
    final queued = (await device.store.first(marko.id))!.change;
    await device.store.reject(queued, const RequestChanged());
    final afterReject = await device.snapshot(marko);
    expect(afterReject.pending, isEmpty);
    expect(afterReject.rejected.single.change.key, queued.key);
    expect(afterReject.rejected.single.reason, isA<RequestChanged>());
    expect((await device.store.watchRequest(marko.id, request.id).first)!.status, isA<Submitted>());
    expect(await device.store.needsRefresh(marko.id), isTrue);

    // Potvrda pripada vlasniku: tuđi nalog je ne može ukloniti.
    await device.store.acknowledge(ana.id, queued.key);
    expect((await device.snapshot(marko)).rejected, hasLength(1));
    await device.store.acknowledge(marko.id, queued.key);
    expect((await device.snapshot(marko)).rejected, isEmpty);

    await device.record(marko, request, WashChangeKind.cancel);
    await device.store.confirm((await device.store.first(marko.id))!.change, null);
    expect(await device.store.watchRequest(marko.id, request.id).first, isNull);
  });

  test('retry čuva broj pokušaja i vreme sledećeg pokušaja; red se čita samo za vlasnika', () async {
    final device = Device(NativeDatabase.memory());
    addTearDown(device.close);
    await device.auth.login(username: 'marko', password: 'DemoPass123!');
    await device.store.refresh(marko.id);
    await device.record(marko, await device.view(marko, _submitted), WashChangeKind.cancel);
    final item = (await device.store.first(marko.id))!;

    final next = testNow.add(const Duration(seconds: 20));
    await device.store.retry(item.change, attempts: 2, nextAttemptAt: next);
    final again = (await device.store.first(marko.id))!;
    expect(again.attempts, 2);
    expect(again.nextAttemptAt, next.toUtc());
    expect(await device.store.first(ana.id), isNull);
  });

  test('restart: lista, red i odbijanja ostaju u bazi; pokretanje bez mreže koristi potvrđen nalog', () async {
    final file = File('${dir.path}/carwash.sqlite');
    final first = Device(NativeDatabase(file));
    await first.auth.login(username: 'marko', password: 'DemoPass123!');
    await first.store.refresh(marko.id);
    final submitted = (await first.snapshot(marko)).page.items.where(_submitted).toList();
    await first.record(marko, submitted.first, WashChangeKind.cancel);
    await first.store.reject((await first.store.first(marko.id))!.change, const RequestChanged());
    await first.record(marko, submitted.first, WashChangeKind.cancel);
    final total = (await first.snapshot(marko)).page.total;
    await first.close();

    // Isti uređaj, bez mreže: server i prijava ne odgovaraju.
    final second = Device(NativeDatabase(file), server: first.server, remote: first.remote);
    addTearDown(second.close);
    second.remote.failingRequests = 1;
    final session = await second.auth.restore();
    expect(session!.user, marko);
    expect(second.auth.isConfirmed, isFalse);
    expect(second.auth.activeSession(), isNull, reason: 'nepotvrđena prijava ne šalje red');

    final snapshot = await second.snapshot(marko);
    expect(snapshot.page.total, total);
    expect(snapshot.refreshedAt, isNotNull);
    expect(snapshot.pending, {submitted.first.id});
    expect(snapshot.rejected, hasLength(1));
    expect((await second.store.watchRequest(marko.id, submitted.first.id).first)!.status, isA<Cancelled>());

    // Sledeći uspešan /auth/me potvrđuje prijavu, i tek tada red ide na server.
    await second.sync.sync();
    expect(second.server.appliedChanges, isEmpty);
    expect(await second.auth.confirm(), isTrue);
    expect(second.auth.activeSession()!.owner, marko.id);
    await second.sync.sync();
    expect(second.server.appliedChanges, hasLength(1));
    expect((await second.snapshot(marko)).pending, isEmpty);
  });

  test('bez mreže se ne otvara nalog koji je istekao ili nikada nije potvrđen', () async {
    final file = File('${dir.path}/carwash.sqlite');
    final first = Device(NativeDatabase(file));
    await first.auth.login(username: 'marko', password: 'DemoPass123!');
    await first.close();

    final later = Device(
      NativeDatabase(file),
      server: first.server,
      remote: first.remote,
      clock: TestClock(testNow.add(const Duration(hours: 2))),
    );
    addTearDown(later.close);
    later.remote.failingRequests = 1;
    await expectLater(later.auth.restore(), throwsA(isA<NetworkException>()));

    final fresh = Device(NativeDatabase.memory());
    addTearDown(fresh.close);
    fresh.remote.failingRequests = 1;
    await expectLater(fresh.auth.restore(), throwsA(isA<NetworkException>()));
  });

  test('istek prijave briše lokalne podatke i prijavu; red ostaje vlasniku', () async {
    final device = Device(NativeDatabase.memory());
    addTearDown(device.close);
    await device.auth.login(username: 'marko', password: 'DemoPass123!');
    await device.store.refresh(marko.id);
    await device.record(marko, await device.view(marko, _submitted), WashChangeKind.cancel);
    var expired = 0;
    device.auth.sessionExpired.listen((_) => expired++);

    device.clock.advance(const Duration(hours: 2));
    expect(device.auth.activeSession(), isNull);
    await device.auth.checkExpiry();
    await pumpEventQueue();
    expect(expired, 1);
    expect(await device.store.signedInAccount(), isNull);
    expect((await device.snapshot(marko)).page.total, 0);
    expect(await device.db.select(device.db.projections).get(), isEmpty);
    expect(await device.store.first(marko.id), isNotNull);
    expect(await device.store.watchWaitingOwners().first, [(username: 'marko', waiting: 1)]);
  });

  test('osvežavanje koje je počelo pre odjave ne upisuje ništa', () async {
    final clock = TestClock(testNow);
    late final InMemoryAuth remote;
    remote = InMemoryAuth(application: ClientApplication.mobile, users: AppDependencies.demoUsers, clock: clock);
    final slow = createFakeCarWash(
      clock: clock,
      currentUser: () => remote.currentUser ?? marko,
      latency: const Duration(milliseconds: 50),
    );
    final device = Device(NativeDatabase.memory(), server: slow, remote: remote, clock: clock);
    addTearDown(device.close);
    await device.auth.login(username: 'marko', password: 'DemoPass123!');
    final refreshing = device.store.refresh(marko.id);
    await device.auth.logout();
    await refreshing;
    expect(await device.db.select(device.db.confirmedRequests).get(), isEmpty);
    expect(await device.db.select(device.db.ownerStates).get(), isEmpty);
    await expectLater(device.store.refresh(marko.id), throwsA(isA<NetworkException>()));
  });

  test('osvežavanje ne vraća stariju verziju preko potvrde koja je stigla u međuvremenu', () async {
    final device = Device(NativeDatabase.memory());
    addTearDown(device.close);
    await device.auth.login(username: 'marko', password: 'DemoPass123!');
    await device.store.refresh(marko.id);
    final request = await device.view(marko, _submitted);
    final newer = request.copyWith(version: request.version + 5);
    await device.db
        .into(device.db.confirmedRequests)
        .insertOnConflictUpdate(
          ConfirmedRequestsCompanion.insert(
            ownerId: marko.id.value,
            requestId: request.id.value,
            body: (await device.db.select(device.db.confirmedRequests).get())
                .firstWhere((r) => r.requestId == request.id.value)
                .body
                .replaceFirst('"version":${request.version}', '"version":${newer.version}'),
          ),
        );
    await device.store.refresh(marko.id);
    expect((await device.store.watchRequest(marko.id, request.id).first)!.version, newer.version);
  });
}
