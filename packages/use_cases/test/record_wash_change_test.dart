import 'package:domain/domain.dart';
import 'package:test/test.dart';
import 'package:use_cases/testing.dart';
import 'package:use_cases/use_cases.dart';

const client = User(id: UserId('u-client'), username: 'marko', role: Role.client);
const washer = User(id: UserId('u-washer'), username: 'jovan', role: Role.washer, washerId: WasherId('w-1'));
const otherWasher = User(id: UserId('u-washer-2'), username: 'stefan', role: Role.washer, washerId: WasherId('w-2'));
final now = DateTime.utc(2026, 12, 14, 8);

WashRequest assigned({int version = 1}) => WashRequest(
  id: const WashRequestId('wr-1'),
  clientId: client.id,
  vehicle: Vehicle(type: VehicleType.sedan, plate: LicensePlate.existing('BG 123-AB')),
  tier: ServiceTier.economy,
  address: const Address.existing('Knez Mihailova 6, Beograd'),
  slot: WashSlot.existing(now.add(const Duration(hours: 3)), const Duration(minutes: 45)),
  createdAt: now.subtract(const Duration(days: 1)),
  status: Accepted(washerId: const WasherId('w-1'), acceptedBy: const UserId('u-dispatcher'), at: now),
  version: version,
);

final class RecordingRequests implements OfflineRequests {
  final queued = <WashChange>[];
  Result<WashRequest> answer = Success(assigned());

  @override
  Future<Result<WashRequest>> enqueue(WashChange change) async {
    queued.add(change);
    return answer;
  }

  @override
  Future<void> acknowledge(UserId owner, String changeKey) async {}

  @override
  Future<void> refresh(UserId owner) async {}

  @override
  Stream<OfflineRequestsSnapshot> watch(UserId owner, RequestQuery query) => const Stream.empty();

  @override
  Stream<WashRequest?> watchRequest(UserId owner, WashRequestId id) => const Stream.empty();
}

final class FixedLocation implements WashLocationReader {
  FixedLocation(this.result);

  final WashLocationResult result;
  int reads = 0;

  @override
  Future<WashLocationResult> read() async {
    reads++;
    return result;
  }
}

InMemoryWashRequests server({User as = washer}) =>
    InMemoryWashRequests(clock: FixedClock(now), currentUser: () => as, requests: [assigned()]);

void main() {
  group('RecordWashChange', () {
    test('početak dobija nov ključ, verziju iz prikaza i lokaciju, pa budi slanje', () async {
      final requests = RecordingRequests();
      var woken = 0;
      final record = RecordWashChange(
        requests: requests,
        location: FixedLocation((location: const WashLocation(latitude: 44.8, longitude: 20.4), failure: null)),
        afterQueued: () => woken++,
      );
      final recorded = await record(by: washer, request: assigned(version: 4), kind: WashChangeKind.start);
      await record(by: washer, request: assigned(version: 4), kind: WashChangeKind.start);
      expect(recorded.locationFailure, isNull);
      final [first, second] = requests.queued;
      expect(first.key, isNot(second.key));
      expect(first.key, matches(RegExp(r'^[0-9a-f]{48}$')));
      expect(first.expectedVersion, 4);
      expect(first.ownerId, washer.id);
      expect(first.location?.latitude, 44.8);
      expect(first.reason, '');
      expect(woken, 2);
    });

    test('odbijena dozvola ili nedostupna lokacija ne sprečavaju početak, a razlog se vraća', () async {
      for (final failure in WashLocationFailure.values) {
        final requests = RecordingRequests();
        final record = RecordWashChange(
          requests: requests,
          location: FixedLocation((location: null, failure: failure)),
        );
        final recorded = await record(by: washer, request: assigned(), kind: WashChangeKind.start);
        expect(recorded.result.isSuccess, isTrue);
        expect(recorded.locationFailure, failure);
        expect(requests.queued.single.location, isNull);
      }
    });

    test('bez čitača lokacije platforma je nepodržana; neispravna tačka nije dostupna', () async {
      final none = await RecordWashChange(requests: RecordingRequests())(
        by: washer,
        request: assigned(),
        kind: WashChangeKind.start,
      );
      expect(none.locationFailure, WashLocationFailure.unsupported);

      final requests = RecordingRequests();
      final invalid = await RecordWashChange(
        requests: requests,
        location: FixedLocation((location: const WashLocation(latitude: 120, longitude: 0), failure: null)),
      )(by: washer, request: assigned(), kind: WashChangeKind.start);
      expect(invalid.locationFailure, WashLocationFailure.unavailable);
      expect(requests.queued.single.location, isNull);
    });

    test('lokacija se čita samo pri početku, a razlog šalje samo otkazivanje', () async {
      final requests = RecordingRequests();
      final reader = FixedLocation((location: const WashLocation(latitude: 1, longitude: 2), failure: null));
      final record = RecordWashChange(requests: requests, location: reader);
      final complete = await record(by: washer, request: assigned(), kind: WashChangeKind.complete, reason: 'x');
      await record(by: client, request: assigned(), kind: WashChangeKind.cancel, reason: 'Otkazao klijent.');
      expect(reader.reads, 0);
      expect(complete.locationFailure, isNull);
      expect(requests.queued.first.reason, '');
      expect(requests.queued.last.reason, 'Otkazao klijent.');
    });

    test('lokalno odbijanje ne budi slanje', () async {
      final requests = RecordingRequests()
        ..answer = const Failure(InvalidTransition(from: Submitted(), to: Submitted()));
      var woken = 0;
      final record = RecordWashChange(requests: requests, afterQueued: () => woken++);
      final recorded = await record(by: washer, request: assigned(), kind: WashChangeKind.complete);
      expect(recorded.result.errorOrNull, isA<InvalidTransition>());
      expect(woken, 0);
    });
  });

  group('InMemoryWashRequests kao /sync server', () {
    WashChange change(String key, WashChangeKind kind, int version, {String? previousKey, UserId? owner}) => WashChange(
      key: key,
      ownerId: owner ?? washer.id,
      requestId: const WashRequestId('wr-1'),
      kind: kind,
      expectedVersion: version,
      previousKey: previousKey,
    );

    test('ponovljen ključ ne menja zapis ponovo i vraća trenutno stanje', () async {
      final memory = server();
      final first = await memory.send(change('k1', WashChangeKind.start, 1));
      final again = await memory.send(change('k1', WashChangeKind.start, 1));
      expect(first.valueOrNull?.version, 2);
      expect(again.valueOrNull?.version, 2);
      expect(memory.appliedChanges, ['k1']);
      expect(memory.writes, 1);
    });

    test('isti ključ sa drugim telom je odbijen', () async {
      final memory = server();
      await memory.send(change('k1', WashChangeKind.start, 1));
      final reused = await memory.send(change('k1', WashChangeKind.complete, 2));
      expect(reused.errorOrNull, isA<RemoteRuleViolation>());
    });

    test('kraj vezan za neprimenjen početak se odbija i kada se verzija poklopi', () async {
      final memory = server();
      final complete = await memory.send(change('k2', WashChangeKind.complete, 2, previousKey: 'k1'));
      expect(complete.errorOrNull, isA<RequestChanged>());
    });

    test('početak pa vezan kraj sa verzije iz privremenog prikaza prolaze redom', () async {
      final memory = server();
      await memory.send(change('k1', WashChangeKind.start, 1));
      final complete = await memory.send(change('k2', WashChangeKind.complete, 2, previousKey: 'k1'));
      expect(complete.valueOrNull?.status, isA<Completed>());
      expect(complete.valueOrNull?.version, 3);
    });

    test('drugi telefon istog perača sa iste verzije dobija postojeći rezultat', () async {
      final memory = server();
      final phoneA = await memory.send(change('a', WashChangeKind.start, 1));
      final phoneB = await memory.send(change('b', WashChangeKind.start, 1));
      expect(phoneB.valueOrNull, phoneA.valueOrNull);
      expect(memory.writes, 1);
    });

    test('perač bez pristupa ne menja tuđ posao', () async {
      final memory = server(as: otherWasher);
      final result = await memory.send(change('k', WashChangeKind.start, 1, owner: otherWasher.id));
      expect(result.errorOrNull, isA<NotAllowed>());
    });

    test('prekid veze ostavlja operaciju neprimenjenom', () async {
      final memory = server()..failingRequests = 1;
      await expectLater(memory.send(change('k1', WashChangeKind.start, 1)), throwsA(isA<NetworkException>()));
      expect(memory.appliedChanges, isEmpty);
      expect((await memory.send(change('k1', WashChangeKind.start, 1))).valueOrNull?.version, 2);
    });
  });
}
