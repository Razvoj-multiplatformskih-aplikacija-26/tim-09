import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/data/channel_wash_location.dart';
import 'package:use_cases/use_cases.dart';
import 'package:wash_location/wash_location.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel(WashLocationChannel.name);
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  void answer(Object? Function(MethodCall call) reply) =>
      messenger.setMockMethodCallHandler(channel, (call) async => reply(call));

  Object? granted(MethodCall call, Object? reading) =>
      call.method == WashLocationChannel.permissionMethod ? {'status': 'granted'} : reading;

  test('prvo dozvola, pa čitanje; pročitana pozicija postaje lokacija', () async {
    final calls = <String>[];
    answer((call) {
      calls.add(call.method);
      return granted(call, {'status': 'location', 'latitude': 44.81, 'longitude': 20.46});
    });
    final result = await const ChannelWashLocationReader().read();
    expect(calls, [WashLocationChannel.permissionMethod, WashLocationChannel.readMethod]);
    expect(result.failure, isNull);
    expect((result.location!.latitude, result.location!.longitude), (44.81, 20.46));
  });

  testWidgets('dugo razmišljanje u dijalogu za dozvolu ne troši rok lokacije', (tester) async {
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == WashLocationChannel.permissionMethod) {
        await Future<void>.delayed(const Duration(seconds: 40));
      }
      return granted(call, {'status': 'location', 'latitude': 44.8125, 'longitude': 20.4612});
    });
    WashLocationResult? result;
    unawaited(const ChannelWashLocationReader().read().then((value) => result = value));
    await tester.pump(const Duration(seconds: 41));
    await tester.pump();
    expect(result?.failure, isNull);
    expect(result?.location?.latitude, 44.8125);
  });

  test('odbijena dozvola ne čita poziciju; nedostupna lokacija ima svoj razlog', () async {
    final calls = <String>[];
    answer((call) {
      calls.add(call.method);
      return {'status': 'permissionDenied'};
    });
    expect((await const ChannelWashLocationReader().read()).failure, WashLocationFailure.permissionDenied);
    expect(calls, [WashLocationChannel.permissionMethod]);
    answer((call) => granted(call, {'status': 'unavailable'}));
    expect((await const ChannelWashLocationReader().read()).failure, WashLocationFailure.unavailable);
  });

  test('platforma bez plugina je unsupported, a greška platforme unavailable', () async {
    expect((await const ChannelWashLocationReader().read()).failure, WashLocationFailure.unsupported);
    answer((_) => throw PlatformException(code: 'boom'));
    expect((await const ChannelWashLocationReader().read()).failure, WashLocationFailure.unavailable);
  });

  test('nepotpun ili neispravan odgovor ne postaje lokacija', () {
    expect(ChannelWashLocationReader.fromChannel(null).failure, WashLocationFailure.unavailable);
    expect(ChannelWashLocationReader.fromChannel({'status': 'location'}).location, isNull);
    expect(
      ChannelWashLocationReader.fromChannel({'status': 'location', 'latitude': 91, 'longitude': 0}).failure,
      WashLocationFailure.unavailable,
    );
    expect(ChannelWashLocationReader.fromChannel({'status': 'nešto'}).failure, WashLocationFailure.unavailable);
  });
}
