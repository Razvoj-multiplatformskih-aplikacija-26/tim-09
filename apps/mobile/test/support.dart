import 'dart:async';

import 'package:domain/domain.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mobile/app.dart';
import 'package:mobile/dependencies.dart';
import 'package:ui/ui.dart';
import 'package:use_cases/use_cases.dart';

/// Ponedeljak u 9:00, da seed i pravila uvek daju iste rezultate.
final testNow = DateTime(2026, 10, 26, 9);

/// Sat koji test pomera ručno, npr. da prođe rok za ponovni pokušaj slanja.
final class TestClock implements Clock {
  TestClock(this.instant);

  DateTime instant;

  void advance(Duration by) => instant = instant.add(by);

  @override
  DateTime now() => instant;
}

const washerUser = User(id: UserId('u-washer-1'), username: 'nikola', role: Role.washer, washerId: WasherId('w-1'));

Future<AppDependencies> pumpApp(
  WidgetTester tester, {
  Size size = const Size(1080, 2400),
  Duration latency = Duration.zero,
  bool settle = true,
  User? signedIn = AppDependencies.currentClient,
  Clock? clock,
  QueryExecutor? database,
  WashLocationReader? location,
}) async {
  await initializeDateFormatting(serbianLatin);
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final dependencies = AppDependencies.fake(
    clock: clock ?? TestClock(testNow),
    latency: latency,
    signedIn: signedIn,
    database: database,
    location: location,
  );
  _opened.add(dependencies);
  await tester.pumpWidget(CarWashApp(dependencies: dependencies));
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
  return dependencies;
}

Future<void> signIn(WidgetTester tester, String username, {String password = 'DemoPass123!'}) async {
  await tester.enterText(find.widgetWithText(TextFormField, 'Korisničko ime'), username);
  await tester.enterText(find.widgetWithText(TextFormField, 'Lozinka'), password);
  await tester.tap(find.widgetWithText(FilledButton, 'Prijavi se'));
  await tester.pumpAndSettle();
}

final _opened = <AppDependencies>[];

/// [testWidgets] koji na kraju skida aplikaciju i pušta da Drift zatvori svoje tokove,
/// pa nijedan tajmer ne ostaje posle testa.
void testApp(String description, Future<void> Function(WidgetTester tester) body) {
  testWidgets(description, (tester) async {
    try {
      await body(tester);
    } finally {
      await tester.pumpWidget(const SizedBox());
      for (final dependencies in _opened) {
        var closed = false;
        unawaited(dependencies.close().whenComplete(() => closed = true));
        for (var i = 0; i < 20 && !closed; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      }
      _opened.clear();
      await tester.pump(const Duration(seconds: 1));
    }
  });
}
