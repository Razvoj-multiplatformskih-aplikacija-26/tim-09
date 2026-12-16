import 'package:flutter/services.dart';

/// Jedino mesto gde je opisana komunikacija sa Android delom plugina (`WashLocationPlugin.kt`).
///
/// Kanal [name] ima dve metode bez argumenata; obe odgovaraju mapom sa ključem [statusKey]:
///
/// - [permissionMethod] po potrebi pita korisnika za dozvolu i čeka njegovu odluku bez roka.
///   Odgovor je `{status: granted}` ili `{status: permissionDenied}`.
/// - [readMethod] nikad ne pita za dozvolu; jednom čita trenutnu poziciju, sa rokom od [timeout]. Odgovor je
///   `{status: location, latitude: double, longitude: double}` kada je pozicija pročitana,
///   `{status: permissionDenied}` kada dozvola ne postoji, ili
///   `{status: unavailable}` kada je lokacija isključena ili pozicija ne stigne na vreme.
///
/// Rok važi samo za čitanje: vreme koje korisnik provede u dijalogu za dozvolu ne troši rok lokacije.
/// Na platformi bez plugina poziv baca [MissingPluginException].
final class WashLocationChannel {
  const WashLocationChannel([this._channel = const MethodChannel(name)]);

  static const name = 'carwash/wash_location';
  static const permissionMethod = 'permission';
  static const readMethod = 'read';
  static const timeout = Duration(seconds: 10);

  static const statusKey = 'status';
  static const latitudeKey = 'latitude';
  static const longitudeKey = 'longitude';
  static const granted = 'granted';
  static const located = 'location';
  static const permissionDenied = 'permissionDenied';
  static const unavailable = 'unavailable';

  final MethodChannel _channel;

  Future<Map<String, Object?>?> permission() => _channel.invokeMapMethod<String, Object?>(permissionMethod);

  Future<Map<String, Object?>?> read() => _channel.invokeMapMethod<String, Object?>(readMethod);
}
