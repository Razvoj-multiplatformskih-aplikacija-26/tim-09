import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:use_cases/use_cases.dart';

import 'support.dart';

final class _Failing implements WashLocationReader {
  const _Failing(this.failure);

  final WashLocationFailure failure;

  @override
  Future<WashLocationResult> read() async => (location: null, failure: failure);
}

final class _Located implements WashLocationReader {
  int reads = 0;

  @override
  Future<WashLocationResult> read() async {
    reads++;
    return (location: const WashLocation(latitude: 44.81, longitude: 20.46), failure: null);
  }
}

void main() {
  testApp('perač započinje i završava pranje; lokacija ide samo uz početak', (tester) async {
    final location = _Located();
    final dependencies = await pumpApp(tester, signedIn: washerUser, location: location);
    final fake = dependencies.fakeCarWash!;
    expect(find.text('Prihvaćen'), findsOneWidget);

    await tester.tap(find.text('Započni pranje'));
    await tester.pumpAndSettle();
    expect(find.text('Početak pranja je zabeležen.'), findsOneWidget);
    expect(find.text('U toku'), findsOneWidget);
    expect(fake.appliedChanges, hasLength(1));
    expect(location.reads, 1);

    await tester.tap(find.text('Završi pranje'));
    await tester.pumpAndSettle();
    expect(find.text('Završetak pranja je zabeležen.'), findsOneWidget);
    expect(fake.appliedChanges, hasLength(2));
    expect(location.reads, 1);
    expect(fake.all.where((r) => r.status is Completed && r.version > 1), isNotEmpty);
  });

  testApp('bez mreže perač vidi privremeno stanje; obe radnje idu u red, povezane', (tester) async {
    final clock = TestClock(testNow);
    final dependencies = await pumpApp(tester, signedIn: washerUser, clock: clock);
    final fake = dependencies.fakeCarWash!;
    fake.failingRequests = 1000;
    await tester.tap(find.text('Započni pranje'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Završi pranje'));
    await tester.pumpAndSettle();
    expect(find.text('Čeka slanje'), findsOneWidget);
    expect(find.text('Izmena jednog zahteva čeka slanje na server.'), findsOneWidget);
    expect(fake.appliedChanges, isEmpty);
    final first = await dependencies.store.first(washerUser.id);
    expect(first!.change.kind, WashChangeKind.start);

    fake.failingRequests = 0;
    clock.advance(const Duration(minutes: 1));
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(fake.appliedChanges, hasLength(2));
    expect(find.text('Čeka slanje'), findsNothing);
  });

  testApp('server odbije početak: prikaz se vraća, a odbijanje ostaje dok ga korisnik ne potvrdi', (tester) async {
    final clock = TestClock(testNow);
    final dependencies = await pumpApp(tester, signedIn: washerUser, clock: clock);
    final fake = dependencies.fakeCarWash!;
    fake.failingRequests = 1000;
    await tester.tap(find.text('Započni pranje'));
    await tester.pumpAndSettle();
    expect(find.text('U toku'), findsOneWidget);

    // U međuvremenu je klijent otkazao zahtev na serveru.
    final accepted = fake.all.firstWhere((r) => r.status is Accepted);
    fake.replace(
      accepted.copyWith(
        status: Cancelled(
          reason: 'Otkazao klijent.',
          cancelledBy: const UserId('u-client'),
          at: testNow,
          washerId: const WasherId('w-1'),
        ),
        version: accepted.version + 1,
      ),
    );
    fake.failingRequests = 0;
    clock.advance(const Duration(minutes: 1));
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.textContaining('Početak pranja nije prihvaćen na serveru.'), findsOneWidget);
    expect(find.text('U toku'), findsNothing);
    expect(find.text('Čeka slanje'), findsNothing);
    expect(await dependencies.store.first(washerUser.id), isNull);

    await tester.tap(find.text('U redu'));
    await tester.pumpAndSettle();
    expect(find.textContaining('nije prihvaćen'), findsNothing);
  });

  testApp('odbijena dozvola: pranje počinje bez lokacije, uz razlog na ekranu', (tester) async {
    final dependencies = await pumpApp(
      tester,
      signedIn: washerUser,
      location: const _Failing(WashLocationFailure.permissionDenied),
    );
    await tester.tap(find.text('Započni pranje'));
    await tester.pumpAndSettle();
    expect(find.text('Početak pranja je zabeležen bez lokacije. Dozvola za lokaciju nije data.'), findsOneWidget);
    expect(find.text('U toku'), findsOneWidget);
    expect(dependencies.fakeCarWash!.appliedChanges, hasLength(1));
  });

  testApp('platforma bez podrške za lokaciju ima svoju poruku', (tester) async {
    await pumpApp(tester, signedIn: washerUser, location: const _Failing(WashLocationFailure.unsupported));
    await tester.tap(find.text('Započni pranje'));
    await tester.pumpAndSettle();
    expect(
      find.text('Početak pranja je zabeležen bez lokacije. Ovaj uređaj ne podržava očitavanje lokacije.'),
      findsOneWidget,
    );
  });

  testApp('dok je lista otvorena, prekid servera se prikaže sam i sam nestane posle uspešne provere', (tester) async {
    final dependencies = await pumpApp(tester, signedIn: washerUser);
    final fake = dependencies.fakeCarWash!;
    expect(find.textContaining('Povezano · osveženo'), findsOneWidget);
    expect(find.textContaining('Bez veze'), findsNothing);

    // Server se ugasi; korisnik ništa ne dira.
    fake.failingRequests = 1000;
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.textContaining('Bez veze sa serverom. Prikaz od'), findsOneWidget);
    expect(find.text('Prihvaćen'), findsOneWidget, reason: 'poslednje učitani podaci ostaju');

    // Server se vrati; sledeća provera sklanja poruku.
    fake.failingRequests = 0;
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.textContaining('Bez veze'), findsNothing);
    expect(find.textContaining('Povezano · osveženo'), findsOneWidget);
  });

  testApp('otvoren detalj sam prikaže prekid uz vreme osvežavanja i sam ga skloni', (tester) async {
    final dependencies = await pumpApp(tester, signedIn: washerUser);
    final fake = dependencies.fakeCarWash!;
    await tester.tap(find.text('Prihvaćen'));
    await tester.pumpAndSettle();
    expect(find.text('Zahtev za pranje'), findsOneWidget);
    expect(find.textContaining('Povezano · osveženo'), findsOneWidget);

    fake.failingRequests = 1000;
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.textContaining('Bez veze sa serverom. Prikaz od'), findsOneWidget);
    expect(find.text('Prihvaćen'), findsOneWidget, reason: 'podaci zahteva ostaju vidljivi');
    expect(find.text('Započni pranje'), findsOneWidget);

    fake.failingRequests = 0;
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.textContaining('Bez veze'), findsNothing);
    expect(find.textContaining('Povezano · osveženo'), findsOneWidget);
  });
}
