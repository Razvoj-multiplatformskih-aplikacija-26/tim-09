import 'package:flutter/services.dart';

/// Jedino mesto gde je opisana komunikacija sa Android delom plugina (`WashLocationPlugin.kt`).
///
/// Kanal [name], metoda [readMethod], bez argumenata. Android po potrebi traži dozvolu za lokaciju,
/// pa jednom čita trenutnu poziciju, sa rokom od [timeout]. Odgovor je mapa:
///
/// - `{status: location, latitude: double, longitude: double}` kada je pozicija pročitana,
/// - `{status: permissionDenied}` kada korisnik odbije dozvolu,
/// - `{status: unavailable}` kada je lokacija isključena ili pozicija ne stigne na vreme.
///
/// Na platformi bez plugina poziv baca [MissingPluginException].
final class WashLocationChannel {
  const WashLocationChannel([this._channel = const MethodChannel(name)]);

  static const name = 'carwash/wash_location';
  static const readMethod = 'read';
  static const timeout = Duration(seconds: 10);

  static const statusKey = 'status';
  static const latitudeKey = 'latitude';
  static const longitudeKey = 'longitude';
  static const located = 'location';
  static const permissionDenied = 'permissionDenied';
  static const unavailable = 'unavailable';

  final MethodChannel _channel;

  Future<Map<String, Object?>?> read() => _channel.invokeMapMethod<String, Object?>(readMethod);
}
