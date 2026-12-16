import 'package:domain/domain.dart';
import 'package:flutter/services.dart';
import 'package:use_cases/use_cases.dart';
import 'package:wash_location/wash_location.dart';

/// Mobilni adapter porta [WashLocationReader] nad Android pluginom `wash_location`.
///
/// Lokacija je dodatak početku pranja: svaki neuspeh se prevodi u razlog, nikada u izuzetak.
/// Dozvola se traži bez roka, jer korisnik odlučuje koliko dugo; rok važi tek za samo čitanje pozicije.
final class ChannelWashLocationReader implements WashLocationReader {
  const ChannelWashLocationReader([this.channel = const WashLocationChannel()]);

  final WashLocationChannel channel;

  @override
  Future<WashLocationResult> read() async {
    try {
      final permission = await channel.permission();
      if (permission?[WashLocationChannel.statusKey] != WashLocationChannel.granted) return fromChannel(permission);
      return fromChannel(await channel.read().timeout(WashLocationChannel.timeout + const Duration(seconds: 2)));
    } on MissingPluginException {
      return (location: null, failure: WashLocationFailure.unsupported);
    } on PlatformException {
      return (location: null, failure: WashLocationFailure.unavailable);
    } on Exception {
      return (location: null, failure: WashLocationFailure.unavailable);
    }
  }

  /// Prevod odgovora kanala; nepoznat ili nepotpun odgovor znači da lokacija nije dostupna.
  static WashLocationResult fromChannel(Map<String, Object?>? reply) {
    const unavailable = (location: null, failure: WashLocationFailure.unavailable);
    switch (reply?[WashLocationChannel.statusKey]) {
      case WashLocationChannel.located:
        final latitude = reply![WashLocationChannel.latitudeKey];
        final longitude = reply[WashLocationChannel.longitudeKey];
        if (latitude is! num || longitude is! num) return unavailable;
        final location = WashLocation(latitude: latitude.toDouble(), longitude: longitude.toDouble());
        return location.isValid ? (location: location, failure: null) : unavailable;
      case WashLocationChannel.permissionDenied:
        return (location: null, failure: WashLocationFailure.permissionDenied);
      default:
        return unavailable;
    }
  }
}
