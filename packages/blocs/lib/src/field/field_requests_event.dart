part of 'field_requests_bloc.dart';

sealed class FieldRequestsEvent {
  const FieldRequestsEvent();
}

/// Otvaranje prijavljenog dela: prikaz iz lokalne baze, pa pokušaj osvežavanja sa servera.
final class FieldRequestsStarted extends FieldRequestsEvent {
  const FieldRequestsStarted();
}

final class FieldRequestsPageRequested extends FieldRequestsEvent {
  const FieldRequestsPageRequested(this.offset);

  final int offset;
}

/// Povlačenje nadole ili „Pokušaj ponovo“: šalje red i preuzima svežu listu.
final class FieldRequestsRefreshRequested extends FieldRequestsEvent {
  const FieldRequestsRefreshRequested();
}

/// Korisnik beleži početak, završetak ili otkazivanje nad zahtevom onakvim kakav ga vidi.
final class FieldChangeRequested extends FieldRequestsEvent {
  const FieldChangeRequested(this.request, this.kind, {this.reason = ''});

  final WashRequest request;
  final WashChangeKind kind;
  final String reason;
}

/// Korisnik je pročitao odbijanje; ono tada nestaje iz pregleda.
final class FieldRejectionAcknowledged extends FieldRequestsEvent {
  const FieldRejectionAcknowledged(this.key);

  final String key;
}

final class FieldNoticeAcknowledged extends FieldRequestsEvent {
  const FieldNoticeAcknowledged();
}

final class _FieldSnapshotArrived extends FieldRequestsEvent {
  const _FieldSnapshotArrived(this.snapshot);

  final OfflineRequestsSnapshot snapshot;
}

final class _FieldWatchFailed extends FieldRequestsEvent {
  const _FieldWatchFailed(this.cause);

  final Object cause;
}

final class _FieldConnectionChanged extends FieldRequestsEvent {
  const _FieldConnectionChanged(this.cause);

  final Object? cause;
}
