import 'package:drift/drift.dart';

part 'local_database.g.dart';

/// Nalozi koji su se prijavljivali na ovom uređaju. Red `signedIn` je potvrđena prijava koja sme da radi
/// bez mreže do `expiresAt`; ostali redovi čuvaju samo ime vlasnika neposlatih operacija.
class Accounts extends Table {
  TextColumn get ownerId => text()();
  TextColumn get username => text()();
  TextColumn get role => text()();
  TextColumn get washerId => text().nullable()();
  IntColumn get expiresAt => integer().nullable()();
  BoolColumn get signedIn => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {ownerId};
}

/// Poslednji zapis koji je server potvrdio, za svakog vlasnika posebno (JSON iz HTTP ugovora).
class ConfirmedRequests extends Table {
  TextColumn get ownerId => text()();
  TextColumn get requestId => text()();
  TextColumn get body => text()();

  @override
  Set<Column<Object>> get primaryKey => {ownerId, requestId};
}

/// Privremeni prikaz zahteva dok njegove operacije čekaju potvrdu; potvrđeni zapis ostaje netaknut.
class Projections extends Table {
  TextColumn get ownerId => text()();
  TextColumn get requestId => text()();
  TextColumn get body => text()();

  @override
  Set<Column<Object>> get primaryKey => {ownerId, requestId};
}

/// Aktivni red: operacije koje čekaju slanje, redom unosa (`seq`), svaka sa svojim ključem.
class QueuedChanges extends Table {
  IntColumn get seq => integer().autoIncrement()();
  TextColumn get changeKey => text().unique()();
  TextColumn get ownerId => text()();
  TextColumn get requestId => text()();
  TextColumn get kind => text()();
  IntColumn get expectedVersion => integer()();
  TextColumn get reason => text().withDefault(const Constant(''))();
  RealColumn get latitude => real().nullable()();
  RealColumn get longitude => real().nullable()();
  TextColumn get previousKey => text().nullable()();
  IntColumn get recordedAt => integer()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  IntColumn get nextAttemptAt => integer()();
}

/// Operacije koje je server poslovno odbio; ostaju vidljive i posle restarta, dok ih korisnik ne potvrdi.
class RejectedChanges extends Table {
  TextColumn get changeKey => text()();
  TextColumn get ownerId => text()();
  TextColumn get requestId => text()();
  TextColumn get kind => text()();
  IntColumn get expectedVersion => integer()();
  TextColumn get reason => text().withDefault(const Constant(''))();
  TextColumn get previousKey => text().nullable()();
  TextColumn get error => text()();
  IntColumn get rejectedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {changeKey};
}

/// Stanje lokalnog prikaza po vlasniku: vreme poslednjeg uspešnog preuzimanja i potreba za osvežavanjem.
class OwnerStates extends Table {
  TextColumn get ownerId => text()();
  IntColumn get refreshedAt => integer().nullable()();
  BoolColumn get stale => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {ownerId};
}

@DriftDatabase(tables: [Accounts, ConfirmedRequests, Projections, QueuedChanges, RejectedChanges, OwnerStates])
final class LocalDatabase extends _$LocalDatabase {
  LocalDatabase(super.executor);

  @override
  int get schemaVersion => 1;
}
