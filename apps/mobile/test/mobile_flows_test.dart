import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui/ui.dart';

import 'support.dart';

void main() {
  Future<void> goBack(WidgetTester tester) async {
    final context = tester.element(find.byType(AppBar));
    final tooltip = MaterialLocalizations.of(context).backButtonTooltip;
    await tester.tap(find.byTooltip(tooltip));
  }

  testApp('učitavanje je vidljivo dok odgovor ne stigne', (tester) async {
    await pumpApp(tester, latency: const Duration(seconds: 1), settle: false);
    expect(find.byType(ListSkeleton), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Aktivni'), findsOneWidget);
    expect(find.byType(ListSkeleton), findsNothing);
  });

  testApp('odustajanje od potvrde ne otkazuje zahtev', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Otkaži').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Odustani'));
    await tester.pumpAndSettle();
    expect(find.text('Prijavljen'), findsOneWidget);
    expect(find.text('Otkazan'), findsNWidgets(4));
    expect(find.text('Zahtev je otkazan.'), findsNothing);
  });

  testApp('otkazivanje bez mreže se prikazuje odmah i šalje kada veza dođe', (tester) async {
    final clock = TestClock(testNow);
    final dependencies = await pumpApp(tester, clock: clock);
    final fake = dependencies.fakeCarWash!;
    fake.failingRequests = 1;
    await tester.tap(find.text('Otkaži').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Otkaži zahtev'));
    await tester.pumpAndSettle();
    expect(find.text('Otkazivanje je zabeleženo.'), findsOneWidget);
    expect(find.text('Čeka slanje'), findsOneWidget);
    expect(find.text('Otkazan'), findsNWidgets(5));
    expect(find.text('Izmena jednog zahteva čeka slanje na server.'), findsOneWidget);
    expect(fake.appliedChanges, isEmpty);

    // Prvi ponovni pokušaj je posle 5 s.
    clock.advance(const Duration(seconds: 6));
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(fake.appliedChanges, hasLength(1));
    expect(find.text('Čeka slanje'), findsNothing);
    expect(find.text('Otkazan'), findsNWidgets(5));
  });

  testApp('pranje u toku nema klijentsko otkazivanje na detalju', (tester) async {
    await pumpApp(tester);
    await tester.ensureVisible(find.text('U toku'));
    await tester.tap(find.text('U toku'));
    await tester.pumpAndSettle();
    expect(find.text('Zahtev za pranje'), findsOneWidget);
    expect(find.text('Otkaži zahtev'), findsNothing);
  });

  testApp('navigacija cenovnik, lista i detalj vraća isti tok', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Cenovnik'));
    await tester.pumpAndSettle();
    expect(find.text('Cena zavisi od vozila i usluge. Perač dolazi na vašu adresu.'), findsOneWidget);
    await tester.tap(find.text('Moji zahtevi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Prijavljen'));
    await tester.pumpAndSettle();
    expect(find.text('Zahtev za pranje'), findsOneWidget);
    await goBack(tester);
    await tester.pumpAndSettle();
    expect(find.text('Vaša pranja'), findsOneWidget);
  });

  for (final width in [320.0, 360.0, 390.0, 430.0, 768.0]) {
    testApp('lista, forma i cenovnik bez prelivanja na širini $width', (tester) async {
      await pumpApp(tester, size: Size(width, 800));
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Novi zahtev'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.text('Pošalji zahtev'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await goBack(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cenovnik'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
