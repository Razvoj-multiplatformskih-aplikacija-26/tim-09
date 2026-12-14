import 'dart:async';

import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';
import 'package:use_cases/use_cases.dart';

const client = User(id: UserId('u-client'), username: 'marko', role: Role.client);
const washer = User(id: UserId('u-washer'), username: 'jovan', role: Role.washer, washerId: WasherId('w-1'));
final now = DateTime.utc(2026, 12, 14, 8);

WashRequest request(String id, WashStatus status, {Duration startsIn = const Duration(hours: 3), int version = 1}) =>
    WashRequest(
      id: WashRequestId(id),
      clientId: client.id,
      vehicle: Vehicle(type: VehicleType.sedan, plate: LicensePlate.existing('BG 123-AB')),
      tier: ServiceTier.economy,
      address: const Address.existing('Knez Mihailova 6, Beograd'),
      slot: WashSlot.existing(now.add(startsIn), const Duration(minutes: 45)),
      createdAt: now.subtract(const Duration(days: 1)),
      status: status,
      version: version,
    );

final accepted = Accepted(washerId: const WasherId('w-1'), acceptedBy: const UserId('u-dispatcher'), at: now);

/// Lokalna baza u memoriji: prikaz je projekcija preko potvrđenih zapisa, kao u Drift adapteru.
final class MemoryOfflineRequests implements OfflineRequests {
  MemoryOfflineRequests(List<WashRequest> requests) : rows = {for (final r in requests) r.id: r};

  final Map<WashRequestId, WashRequest> rows;
  final pending = <WashRequestId>{};
  final rejected = <({WashChange change, DomainError reason})>[];
  final queued = <WashChange>[];
  final _changes = StreamController<void>.broadcast();
  DateTime? refreshedAt;

  void changed() => _changes.add(null);

  OfflineRequestsSnapshot _snapshot(RequestQuery query) {
    final items = rows.values.toList()..sort((a, b) => a.slot.start.compareTo(b.slot.start));
    return (
      page: RequestPage(
        items: items.skip(query.offset).take(query.limit).toList(),
        total: items.length,
        limit: query.limit,
        offset: query.offset,
      ),
      refreshedAt: refreshedAt,
      pending: {...pending},
      rejected: [...rejected],
    );
  }

  Stream<T> _live<T>(T Function() read) => Stream.multi((controller) {
    controller.add(read());
    final subscription = _changes.stream.listen((_) => controller.add(read()));
    controller.onCancel = subscription.cancel;
  });

  @override
  Stream<OfflineRequestsSnapshot> watch(UserId owner, RequestQuery query) => _live(() => _snapshot(query));

  @override
  Stream<WashRequest?> watchRequest(UserId owner, WashRequestId id) => _live(() => rows[id]);

  @override
  Future<Result<WashRequest>> enqueue(WashChange change) async {
    final view = rows[change.requestId];
    if (view == null) return const Failure(NotFound());
    final user = change.ownerId == washer.id ? washer : client;
    final result = applyWashChange(view, change, by: user, now: now);
    if (result case Success(:final value)) {
      rows[value.id] = value;
      pending.add(value.id);
      queued.add(change);
      changed();
    }
    return result;
  }

  @override
  Future<void> acknowledge(UserId owner, String changeKey) async {
    rejected.removeWhere((item) => item.change.key == changeKey);
    changed();
  }

  @override
  Future<void> refresh(UserId owner) async {}
}

FieldRequestsBloc bloc(
  MemoryOfflineRequests requests,
  User user, {
  Future<void> Function()? refresh,
  int pageSize = 20,
}) => FieldRequestsBloc(
  requests: requests,
  record: RecordWashChange(requests: requests),
  refresh: refresh ?? () async => requests.refreshedAt = now,
  clock: FixedClock(now),
  user: user,
  pageSize: pageSize,
);

Future<FieldRequestsReady> ready(FieldRequestsBloc bloc, bool Function(FieldRequestsReady state) test) async =>
    await bloc.stream.firstWhere((state) => state is FieldRequestsReady && test(state)) as FieldRequestsReady;

void main() {
  test('prikazuje lokalnu listu i bez mreže, uz razlog neuspelog osvežavanja', () async {
    final requests = MemoryOfflineRequests([request('wr-1', accepted)])..refreshedAt = now;
    final fields = bloc(requests, washer, refresh: () async => throw const NetworkException('offline'));
    fields.add(const FieldRequestsStarted());
    final state = await ready(fields, (s) => !s.refreshing && s.offline != null);
    expect(state.page.items.single.id.value, 'wr-1');
    expect(state.offline, isA<NetworkException>());
    expect(state.allows(state.page.items.single, WashChangeKind.start), isTrue);
    expect(state.allows(state.page.items.single, WashChangeKind.complete), isFalse);
    await fields.close();
  });

  test('početak bez mreže menja prikaz odmah i označava zahtev kao nepotvrđen', () async {
    final requests = MemoryOfflineRequests([request('wr-1', accepted)]);
    final fields = bloc(requests, washer)..add(const FieldRequestsStarted());
    final first = await ready(fields, (s) => !s.refreshing);
    fields.add(FieldChangeRequested(first.page.items.single, WashChangeKind.start));
    final state = await ready(fields, (s) => s.notice is FieldChangeQueued && s.pending.isNotEmpty);
    final job = state.page.items.single;
    expect(job.status, isA<InProgress>());
    expect(job.version, 2);
    expect(state.isPending(job), isTrue);
    expect(state.allows(job, WashChangeKind.complete), isTrue);
    expect(requests.queued.single.expectedVersion, 1);
    await fields.close();
  });

  test('otkazivanje posle roka odbija domen lokalno i ništa ne ide u red', () async {
    final late = request('wr-1', accepted, startsIn: const Duration(minutes: 20));
    final requests = MemoryOfflineRequests([late]);
    final fields = bloc(requests, client)..add(const FieldRequestsStarted());
    final first = await ready(fields, (s) => !s.refreshing);
    expect(first.allows(late, WashChangeKind.cancel), isFalse);
    fields.add(FieldChangeRequested(late, WashChangeKind.cancel, reason: 'Otkazao klijent.'));
    final state = await ready(fields, (s) => s.notice != null);
    expect((state.notice! as FieldChangeRefused).error, isA<CancellationTooLate>());
    expect(requests.queued, isEmpty);
    await fields.close();
  });

  test('odbijanje ostaje u pregledu dok ga korisnik ne potvrdi', () async {
    final change = WashChange(
      key: 'k1',
      ownerId: washer.id,
      requestId: const WashRequestId('wr-1'),
      kind: WashChangeKind.start,
      expectedVersion: 1,
    );
    final requests = MemoryOfflineRequests([request('wr-1', accepted)])
      ..rejected.add((change: change, reason: const RequestChanged()));
    final fields = bloc(requests, washer)..add(const FieldRequestsStarted());
    final shown = await ready(fields, (s) => s.rejected.isNotEmpty);
    expect(shown.rejected.single.reason, isA<RequestChanged>());
    fields.add(const FieldRejectionAcknowledged('k1'));
    await ready(fields, (s) => s.rejected.isEmpty);
    await fields.close();
  });

  test('dok jedna radnja traje, druga se ignoriše', () async {
    final requests = MemoryOfflineRequests([request('wr-1', accepted)]);
    final fields = bloc(requests, washer)..add(const FieldRequestsStarted());
    final first = await ready(fields, (s) => !s.refreshing);
    fields
      ..add(FieldChangeRequested(first.page.items.single, WashChangeKind.start))
      ..add(FieldChangeRequested(first.page.items.single, WashChangeKind.start));
    await ready(fields, (s) => s.notice is FieldChangeQueued);
    await Future<void>.delayed(Duration.zero);
    expect(requests.queued, hasLength(1));
    await fields.close();
  });

  test('prazna stranica posle promene prelazi na poslednju postojeću', () async {
    final requests = MemoryOfflineRequests([
      for (var i = 0; i < 3; i++) request('wr-$i', accepted, startsIn: Duration(hours: 3 + i)),
    ]);
    final fields = bloc(requests, washer, pageSize: 2)..add(const FieldRequestsStarted());
    await ready(fields, (s) => !s.refreshing);
    fields.add(const FieldRequestsPageRequested(2));
    await ready(fields, (s) => s.page.offset == 2);
    requests.rows.remove(const WashRequestId('wr-2'));
    requests.changed();
    final state = await ready(fields, (s) => s.page.offset == 0 && s.page.items.length == 2);
    expect(state.page.total, 2);
    await fields.close();
  });

  test('detalj prati lokalni zapis i javlja kada nestane', () async {
    final requests = MemoryOfflineRequests([request('wr-1', accepted)]);
    final detail = FieldRequestDetailBloc(requests: requests, owner: washer.id, id: const WashRequestId('wr-1'));
    expect(await detail.stream.first, isA<FieldRequestDetailLoaded>());
    requests.rows.clear();
    requests.changed();
    expect(await detail.stream.first, isA<FieldRequestDetailUnavailable>());
    await detail.close();
  });

  test('dozvoljene radnje dolaze iz domena: perač samo svoj posao, klijent samo otkazivanje', () {
    final job = request('wr-1', accepted);
    expect(availableWashChanges(washer, job, now), {WashChangeKind.start});
    expect(availableWashChanges(client, job, now), {WashChangeKind.cancel});
    const stranger = User(id: UserId('u-x'), username: 'x', role: Role.washer, washerId: WasherId('w-9'));
    expect(availableWashChanges(stranger, job, now), isEmpty);
    final running = request('wr-2', InProgress(washerId: const WasherId('w-1'), arrivedAt: now));
    expect(availableWashChanges(washer, running, now), {WashChangeKind.complete});
    expect(availableWashChanges(client, running, now), isEmpty);
  });
}
