import 'package:domain/domain.dart';

/// Radnje koje korisnik sme sada da zabeleži nad zahtevom, onako kako ga trenutno vidi.
///
/// Odluku donosi isti domen koji primenjuje red ([applyWashChange]); ekran samo crta dugmad.
/// Konačno odlučuje server, po vremenu prijema i verziji zahteva.
Set<WashChangeKind> availableWashChanges(User user, WashRequest request, DateTime now) => {
  for (final kind in WashChangeKind.values)
    if (applyWashChange(
      request,
      WashChange(key: 'probe', ownerId: user.id, requestId: request.id, kind: kind, expectedVersion: request.version),
      by: user,
      now: now,
    ).isSuccess)
      kind,
};
