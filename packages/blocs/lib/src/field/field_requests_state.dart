part of 'field_requests_bloc.dart';

sealed class FieldRequestsState extends Equatable {
  const FieldRequestsState();

  FieldNotice? get notice => null;

  @override
  List<Object?> get props => const [];

  @override
  String toString() => '$runtimeType';
}

/// Lokalna baza još nije odgovorila.
final class FieldRequestsLoading extends FieldRequestsState {
  const FieldRequestsLoading();
}

/// Lokalna baza nije mogla da se pročita.
final class FieldRequestsFailure extends FieldRequestsState {
  const FieldRequestsFailure(this.cause);

  final Object cause;

  @override
  List<Object?> get props => [cause];
}

/// Odbijena radnja ostaje vidljiva i posle restarta, dok je korisnik ne potvrdi.
final class FieldRejection extends Equatable {
  const FieldRejection(this.change, this.reason);

  final WashChange change;
  final DomainError reason;

  String get key => change.key;

  @override
  List<Object?> get props => [change.key, reason];
}

final class FieldRequestsReady extends FieldRequestsState {
  const FieldRequestsReady({
    required this.page,
    this.refreshedAt,
    this.pending = const {},
    this.rejected = const [],
    this.actions = const {},
    this.washerLate = const {},
    this.refreshing = false,
    this.offline,
    this.busyId,
    this.notice,
  });

  final RequestPage page;

  /// Kada je lista poslednji put uspešno preuzeta sa servera; `null` znači nikada na ovom uređaju.
  final DateTime? refreshedAt;

  /// Zahtevi sa radnjom koja čeka potvrdu servera; prikazani su u privremenom stanju.
  final Set<WashRequestId> pending;
  final List<FieldRejection> rejected;
  final Map<WashRequestId, Set<WashChangeKind>> actions;
  final Set<WashRequestId> washerLate;
  final bool refreshing;

  /// Razlog poslednjeg neuspelog osvežavanja; prikaz tada pokazuje poslednju preuzetu listu.
  final Object? offline;
  final WashRequestId? busyId;
  @override
  final FieldNotice? notice;

  List<WashRequest> get active => page.items.where((r) => r.isActive).toList();

  List<WashRequest> get past => page.items.where((r) => !r.isActive).toList().reversed.toList();

  /// Ništa još nije preuzeto, pa nema ni čega da se prikaže bez mreže.
  bool get neverLoaded => refreshedAt == null && page.isEmpty;

  bool isPending(WashRequest request) => pending.contains(request.id);

  bool isBusy(WashRequest request) => busyId == request.id;

  bool isWasherLate(WashRequest request) => washerLate.contains(request.id);

  bool allows(WashRequest request, WashChangeKind kind) => actions[request.id]?.contains(kind) ?? false;

  FieldRequestsReady copyWith({
    bool? refreshing,
    Object? offline,
    bool clearOffline = false,
    WashRequestId? busyId,
    bool clearBusy = false,
    FieldNotice? notice,
    bool clearNotice = false,
  }) => FieldRequestsReady(
    page: page,
    refreshedAt: refreshedAt,
    pending: pending,
    rejected: rejected,
    actions: actions,
    washerLate: washerLate,
    refreshing: refreshing ?? this.refreshing,
    offline: clearOffline ? null : (offline ?? this.offline),
    busyId: clearBusy ? null : (busyId ?? this.busyId),
    notice: clearNotice ? null : (notice ?? this.notice),
  );

  @override
  List<Object?> get props => [
    page,
    refreshedAt,
    pending,
    rejected,
    actions,
    washerLate,
    refreshing,
    offline,
    busyId,
    notice,
  ];

  @override
  String toString() => [
    'FieldRequestsReady(${page.items.length} of ${page.total} at ${page.offset}',
    if (pending.isNotEmpty) ', ${pending.length} pending',
    if (rejected.isNotEmpty) ', ${rejected.length} rejected',
    if (refreshing) ', refreshing',
    if (offline != null) ', offline',
    if (busyId case final id?) ', busy ${id.value}',
    if (notice case final notice?) ', ${notice.runtimeType}',
    ')',
  ].join();
}

/// Jednokratna poruka posle radnje; ekran je prikaže i pošalje [FieldNoticeAcknowledged].
sealed class FieldNotice extends Equatable {
  const FieldNotice();

  @override
  List<Object?> get props => const [];
}

/// Radnja je upisana u lokalni red i prikazana privremeno; server je potvrđuje kada stigne.
final class FieldChangeQueued extends FieldNotice {
  const FieldChangeQueued(this.kind, {this.locationFailure});

  final WashChangeKind kind;

  /// Zašto početak nije dobio lokaciju; `null` kada je lokacija snimljena ili se ne čita.
  final WashLocationFailure? locationFailure;

  @override
  List<Object?> get props => [kind, locationFailure];
}

/// Domen je lokalno odbio radnju nad onim što korisnik vidi (npr. rok za otkazivanje je prošao).
final class FieldChangeRefused extends FieldNotice {
  const FieldChangeRefused(this.error);

  final DomainError error;

  @override
  List<Object?> get props => [error];
}

/// Lokalna baza nije mogla da upiše radnju.
final class FieldChangeFailed extends FieldNotice {
  const FieldChangeFailed(this.cause);

  final Object cause;

  @override
  List<Object?> get props => [cause];
}
