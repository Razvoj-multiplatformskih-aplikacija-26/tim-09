import 'dart:convert';

import 'package:api_mapping/api_mapping.dart';
import 'package:contracts/contracts.dart';
import 'package:domain/domain.dart';
import 'package:drift/drift.dart';
import 'package:use_cases/use_cases.dart';

import 'local_database.dart';

typedef ActiveSession = ({UserId owner, int generation})? Function();

/// Lokalna baza mobilne aplikacije: prikaz, red operacija i potvrđena prijava za rad bez mreže.
///
/// - Prikaz (liste i detalja) čita se isključivo iz SQLite-a: privremena projekcija, ako postoji, inače poslednji
///   potvrđeni zapis. Potvrđeni zapis se čuva odvojeno i menja ga samo odgovor servera.
/// - Lokalna radnja u jednoj transakciji primenjuje domen nad trenutnim prikazom i upisuje projekciju i operaciju.
/// - Svaka izmena iz reda dira samo redove vlasnika operacije (`ownerId`).
final class DriftWashStore implements OfflineRequests, WashChangeQueue {
  DriftWashStore({
    required this.db,
    required this.remote,
    required this.activeSession,
    this.clock = const SystemClock(),
    this.onRejected,
  });

  final LocalDatabase db;

  /// Server za preuzimanje liste; poziva se samo iz [refresh].
  final WashRequestRepository remote;

  /// Potvrđena mrežna prijava; osvežavanje koje je počelo u drugoj prijavi se ne upisuje.
  final ActiveSession activeSession;
  final Clock clock;

  /// Poziva se posle trajnog odbijanja, da se prikaz što pre osveži sa servera.
  final void Function(UserId owner)? onRejected;

  // ---------------------------------------------------------------- prikaz

  @override
  Stream<OfflineRequestsSnapshot> watch(UserId owner, RequestQuery query) => db
      .customSelect(
        'SELECT 1',
        readsFrom: {db.confirmedRequests, db.projections, db.queuedChanges, db.rejectedChanges, db.ownerStates},
      )
      .watch()
      .asyncMap((_) => _snapshot(owner, query));

  @override
  Stream<WashRequest?> watchRequest(UserId owner, WashRequestId id) => db
      .customSelect('SELECT 1', readsFrom: {db.confirmedRequests, db.projections})
      .watch()
      .asyncMap((_) => _view(owner, id));

  Future<OfflineRequestsSnapshot> _snapshot(UserId owner, RequestQuery query) => db.transaction(() async {
    final confirmed = await (db.select(db.confirmedRequests)..where((r) => r.ownerId.equals(owner.value))).get();
    final projected = {
      for (final row in await (db.select(db.projections)..where((r) => r.ownerId.equals(owner.value))).get())
        row.requestId: row.body,
    };
    final views =
        [for (final row in confirmed) _decode(projected[row.requestId] ?? row.body)]
            .where((request) => matchesStatusFilter(request.status, query.status))
            .toList()
          ..sort((a, b) {
            final byStart = a.slot.start.compareTo(b.slot.start);
            return byStart != 0 ? byStart : a.id.value.compareTo(b.id.value);
          });
    final queued = await (db.select(db.queuedChanges)..where((r) => r.ownerId.equals(owner.value))).get();
    final rejected =
        await (db.select(db.rejectedChanges)
              ..where((r) => r.ownerId.equals(owner.value))
              ..orderBy([(r) => OrderingTerm.asc(r.rejectedAt)]))
            .get();
    final state = await (db.select(db.ownerStates)..where((r) => r.ownerId.equals(owner.value))).getSingleOrNull();
    return (
      page: RequestPage(
        items: views.skip(query.offset).take(query.limit).toList(),
        total: views.length,
        limit: query.limit,
        offset: query.offset,
      ),
      refreshedAt: _instant(state?.refreshedAt),
      pending: {for (final row in queued) WashRequestId(row.requestId)},
      rejected: [
        for (final row in rejected)
          (change: _rejectedChange(row), reason: errorFromDto(ApiError.fromJson(jsonObject(jsonDecode(row.error))))),
      ],
    );
  });

  Future<WashRequest?> _view(UserId owner, WashRequestId id) async {
    final projection = await (db.select(
      db.projections,
    )..where((r) => r.ownerId.equals(owner.value) & r.requestId.equals(id.value))).getSingleOrNull();
    if (projection != null) return _decode(projection.body);
    final confirmed = await _confirmed(owner, id);
    return confirmed;
  }

  Future<WashRequest?> _confirmed(UserId owner, WashRequestId id) async {
    final row = await (db.select(
      db.confirmedRequests,
    )..where((r) => r.ownerId.equals(owner.value) & r.requestId.equals(id.value))).getSingleOrNull();
    return row == null ? null : _decode(row.body);
  }

  // ---------------------------------------------------------------- preuzimanje

  @override
  Future<void> refresh(UserId owner) async {
    final session = activeSession();
    if (session == null || session.owner != owner) {
      throw const NetworkException('Prijava još nije potvrđena na serveru.');
    }
    final items = <WashRequest>[];
    var offset = 0;
    while (true) {
      final page = await remote.list(
        RequestQuery(scope: RequestScope.mine, limit: RequestQuery.maxLimit, offset: offset),
      );
      items.addAll(page.items);
      if (!page.hasNext || page.items.isEmpty) break;
      offset = page.nextOffset;
    }
    await db.transaction(() async {
      // Preuzimanje je počelo pre odjave ili druge prijave: odgovor ne sme da promeni novi prikaz.
      if (activeSession() != session) return;
      // Potvrda iz reda koja je stigla dok je lista putovala je novija od liste: ostaje ona.
      final known = {
        for (final row in await (db.select(db.confirmedRequests)..where((r) => r.ownerId.equals(owner.value))).get())
          row.requestId: _decode(row.body),
      };
      await (db.delete(db.confirmedRequests)..where((r) => r.ownerId.equals(owner.value))).go();
      await db.batch((batch) {
        batch.insertAll(db.confirmedRequests, [
          for (final fetched in items)
            if (known[fetched.id.value] case final local? when local.version > fetched.version)
              ConfirmedRequestsCompanion.insert(ownerId: owner.value, requestId: local.id.value, body: _encode(local))
            else
              ConfirmedRequestsCompanion.insert(
                ownerId: owner.value,
                requestId: fetched.id.value,
                body: _encode(fetched),
              ),
        ]);
      });
      await (db.delete(db.projections)..where((r) => r.ownerId.equals(owner.value))).go();
      final waiting =
          await (db.selectOnly(db.queuedChanges, distinct: true)
                ..addColumns([db.queuedChanges.requestId])
                ..where(db.queuedChanges.ownerId.equals(owner.value)))
              .map((row) => row.read(db.queuedChanges.requestId)!)
              .get();
      for (final id in waiting) {
        await _project(owner, WashRequestId(id));
      }
      await db
          .into(db.ownerStates)
          .insertOnConflictUpdate(
            OwnerStatesCompanion.insert(
              ownerId: owner.value,
              refreshedAt: Value(clock.now().toUtc().millisecondsSinceEpoch),
              stale: const Value(false),
            ),
          );
    });
  }

  Future<bool> needsRefresh(UserId owner) async =>
      (await (db.select(db.ownerStates)..where((r) => r.ownerId.equals(owner.value))).getSingleOrNull())?.stale ??
      false;

  // ---------------------------------------------------------------- lokalni unos

  @override
  Future<Result<WashRequest>> enqueue(WashChange change) => db.transaction(() async {
    final user = await signedInUser();
    if (user == null || user.id != change.ownerId) return const Failure(NotAllowed());
    final view = await _view(change.ownerId, change.requestId);
    if (view == null) return const Failure(NotFound());
    if (view.version != change.expectedVersion) return const Failure(RequestChanged());
    final previous =
        await (db.select(db.queuedChanges)
              ..where((r) => r.ownerId.equals(change.ownerId.value) & r.requestId.equals(change.requestId.value))
              ..orderBy([(r) => OrderingTerm.desc(r.seq)])
              ..limit(1))
            .getSingleOrNull();
    final linked = WashChange(
      key: change.key,
      ownerId: change.ownerId,
      requestId: change.requestId,
      kind: change.kind,
      expectedVersion: view.version,
      reason: change.reason,
      location: change.location,
      previousKey: previous?.changeKey,
    );
    final now = clock.now().toUtc();
    final result = applyWashChange(view, linked, by: user, now: now);
    if (result case Success(:final value)) {
      await db
          .into(db.projections)
          .insertOnConflictUpdate(
            ProjectionsCompanion.insert(ownerId: user.id.value, requestId: value.id.value, body: _encode(value)),
          );
      await db
          .into(db.queuedChanges)
          .insert(
            QueuedChangesCompanion.insert(
              changeKey: linked.key,
              ownerId: linked.ownerId.value,
              requestId: linked.requestId.value,
              kind: linked.kind.name,
              expectedVersion: linked.expectedVersion,
              reason: Value(linked.reason),
              latitude: Value(linked.location?.latitude),
              longitude: Value(linked.location?.longitude),
              previousKey: Value(linked.previousKey),
              recordedAt: now.millisecondsSinceEpoch,
              nextAttemptAt: now.millisecondsSinceEpoch,
            ),
          );
    }
    return result;
  });

  @override
  Future<void> acknowledge(UserId owner, String changeKey) =>
      (db.delete(db.rejectedChanges)..where((r) => r.ownerId.equals(owner.value) & r.changeKey.equals(changeKey))).go();

  // ---------------------------------------------------------------- red

  @override
  Future<QueuedWashChange?> first(UserId owner) async {
    final row =
        await (db.select(db.queuedChanges)
              ..where((r) => r.ownerId.equals(owner.value))
              ..orderBy([(r) => OrderingTerm.asc(r.seq)])
              ..limit(1))
            .getSingleOrNull();
    if (row == null) return null;
    return (change: _queuedChange(row), attempts: row.attempts, nextAttemptAt: _instant(row.nextAttemptAt)!);
  }

  @override
  Future<void> confirm(WashChange change, WashRequest? current) => db.transaction(() async {
    final owner = change.ownerId;
    await _dequeue(change);
    if (current == null) {
      // Zapis više nije dostupan ovom korisniku: nestaje iz keša, zajedno sa privremenim prikazom.
      await (db.delete(
        db.confirmedRequests,
      )..where((r) => r.ownerId.equals(owner.value) & r.requestId.equals(change.requestId.value))).go();
      await (db.delete(
        db.projections,
      )..where((r) => r.ownerId.equals(owner.value) & r.requestId.equals(change.requestId.value))).go();
      return;
    }
    await db
        .into(db.confirmedRequests)
        .insertOnConflictUpdate(
          ConfirmedRequestsCompanion.insert(ownerId: owner.value, requestId: current.id.value, body: _encode(current)),
        );
    await _project(owner, current.id);
  });

  @override
  Future<void> reject(WashChange change, DomainError reason) async {
    await db.transaction(() async {
      final owner = change.ownerId;
      await _dequeue(change);
      await db
          .into(db.rejectedChanges)
          .insertOnConflictUpdate(
            RejectedChangesCompanion.insert(
              changeKey: change.key,
              ownerId: owner.value,
              requestId: change.requestId.value,
              kind: change.kind.name,
              expectedVersion: change.expectedVersion,
              reason: Value(change.reason),
              previousKey: Value(change.previousKey),
              error: jsonEncode(errorToDto(reason).toJson()),
              rejectedAt: clock.now().toUtc().millisecondsSinceEpoch,
            ),
          );
      await _project(owner, change.requestId);
      await db
          .into(db.ownerStates)
          .insert(
            OwnerStatesCompanion.insert(ownerId: owner.value, stale: const Value(true)),
            onConflict: DoUpdate((_) => const OwnerStatesCompanion(stale: Value(true))),
          );
    });
    onRejected?.call(change.ownerId);
  }

  @override
  Future<void> retry(WashChange change, {required int attempts, required DateTime nextAttemptAt}) =>
      (db.update(
        db.queuedChanges,
      )..where((r) => r.ownerId.equals(change.ownerId.value) & r.changeKey.equals(change.key))).write(
        QueuedChangesCompanion(
          attempts: Value(attempts),
          nextAttemptAt: Value(nextAttemptAt.toUtc().millisecondsSinceEpoch),
        ),
      );

  Future<void> _dequeue(WashChange change) => (db.delete(
    db.queuedChanges,
  )..where((r) => r.ownerId.equals(change.ownerId.value) & r.changeKey.equals(change.key))).go();

  /// Izvodi privremeni prikaz iz potvrđenog zapisa i operacija koje još čekaju, redom kojim su unete.
  /// Kada nijedna operacija više ne menja potvrđeni zapis, projekcija se briše.
  Future<void> _project(UserId owner, WashRequestId id) async {
    Future<void> drop() =>
        (db.delete(db.projections)..where((r) => r.ownerId.equals(owner.value) & r.requestId.equals(id.value))).go();
    final confirmed = await _confirmed(owner, id);
    final user = await _userOf(owner);
    final operations =
        await (db.select(db.queuedChanges)
              ..where((r) => r.ownerId.equals(owner.value) & r.requestId.equals(id.value))
              ..orderBy([(r) => OrderingTerm.asc(r.seq)]))
            .get();
    if (confirmed == null || user == null || operations.isEmpty) return drop();
    var view = confirmed;
    for (final operation in operations) {
      final applied = applyWashChange(view, _queuedChange(operation), by: user, now: _instant(operation.recordedAt)!);
      if (applied case Success(:final value)) {
        view = value;
      } else {
        break;
      }
    }
    if (view == confirmed) return drop();
    await db
        .into(db.projections)
        .insertOnConflictUpdate(
          ProjectionsCompanion.insert(ownerId: owner.value, requestId: id.value, body: _encode(view)),
        );
  }

  // ---------------------------------------------------------------- prijava na uređaju

  /// Pamti potvrđenu prijavu; samo ona sme kasnije da se koristi bez mreže, do isteka.
  Future<void> saveAccount(Session session) => db.transaction(() async {
    await db.update(db.accounts).write(const AccountsCompanion(signedIn: Value(false)));
    final user = session.user;
    await db
        .into(db.accounts)
        .insertOnConflictUpdate(
          AccountsCompanion.insert(
            ownerId: user.id.value,
            username: user.username,
            role: user.role.name,
            washerId: Value(user.washerId?.value),
            expiresAt: Value(session.expiresAt.toUtc().millisecondsSinceEpoch),
            signedIn: const Value(true),
          ),
        );
  });

  Future<Session?> signedInAccount() async {
    final row = await (db.select(db.accounts)..where((r) => r.signedIn.equals(true))).getSingleOrNull();
    final expiresAt = _instant(row?.expiresAt);
    if (row == null || expiresAt == null) return null;
    return Session(user: _user(row), expiresAt: expiresAt);
  }

  Future<User?> signedInUser() async => (await signedInAccount())?.user;

  Future<User?> _userOf(UserId owner) async {
    final row = await (db.select(db.accounts)..where((r) => r.ownerId.equals(owner.value))).getSingleOrNull();
    return row == null ? null : _user(row);
  }

  /// Odjava ili istek: brišu se lokalni podaci i prijava; neposlate operacije i odbijanja ostaju za istog vlasnika.
  Future<void> forgetOwner(UserId owner) => db.transaction(() async {
    await (db.delete(db.confirmedRequests)..where((r) => r.ownerId.equals(owner.value))).go();
    await (db.delete(db.projections)..where((r) => r.ownerId.equals(owner.value))).go();
    await (db.delete(db.ownerStates)..where((r) => r.ownerId.equals(owner.value))).go();
    await (db.update(db.accounts)..where((r) => r.ownerId.equals(owner.value))).write(
      const AccountsCompanion(signedIn: Value(false), expiresAt: Value(null)),
    );
  });

  /// Nalozi čije operacije čekaju na uređaju, za objašnjenje na ekranu prijave.
  Stream<List<({String username, int waiting})>> watchWaitingOwners() {
    final count = db.queuedChanges.seq.count();
    final query =
        db.selectOnly(db.queuedChanges).join([
            innerJoin(db.accounts, db.accounts.ownerId.equalsExp(db.queuedChanges.ownerId)),
          ])
          ..addColumns([db.accounts.username, count])
          ..groupBy([db.accounts.username])
          ..orderBy([OrderingTerm.asc(db.accounts.username)]);
    return query.watch().map(
      (rows) => [for (final row in rows) (username: row.read(db.accounts.username)!, waiting: row.read(count)!)],
    );
  }

  // ---------------------------------------------------------------- prevod

  static String _encode(WashRequest request) => jsonEncode(requestToDto(request).toJson());

  static WashRequest _decode(String body) => requestFromDto(WashRequestDto.fromJson(jsonObject(jsonDecode(body))));

  static DateTime? _instant(int? millis) =>
      millis == null ? null : DateTime.fromMillisecondsSinceEpoch(millis, isUtc: true);

  static User _user(Account row) => User(
    id: UserId(row.ownerId),
    username: row.username,
    role: Role.values.byName(row.role),
    washerId: row.washerId == null ? null : WasherId(row.washerId!),
  );

  static WashChange _queuedChange(QueuedChange row) => WashChange(
    key: row.changeKey,
    ownerId: UserId(row.ownerId),
    requestId: WashRequestId(row.requestId),
    kind: WashChangeKind.values.byName(row.kind),
    expectedVersion: row.expectedVersion,
    reason: row.reason,
    location: row.latitude == null || row.longitude == null
        ? null
        : WashLocation(latitude: row.latitude!, longitude: row.longitude!),
    previousKey: row.previousKey,
  );

  static WashChange _rejectedChange(RejectedChange row) => WashChange(
    key: row.changeKey,
    ownerId: UserId(row.ownerId),
    requestId: WashRequestId(row.requestId),
    kind: WashChangeKind.values.byName(row.kind),
    expectedVersion: row.expectedVersion,
    reason: row.reason,
    previousKey: row.previousKey,
  );
}
