import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:domain/domain.dart';
import 'package:equatable/equatable.dart';
import 'package:use_cases/use_cases.dart';

import 'wash_actions.dart';

part 'field_requests_event.dart';
part 'field_requests_state.dart';

/// Lista klijenta ili perača na mobilnom uređaju. Prikaz dolazi isključivo iz lokalne baze ([OfflineRequests.watch]),
/// pa ostaje dostupan bez mreže; osvežavanje samo upisuje serverske podatke u bazu.
/// Radnje (početak, završetak, otkazivanje) idu u lokalni red i šalju se kada veza i prijava to dozvole.
final class FieldRequestsBloc extends Bloc<FieldRequestsEvent, FieldRequestsState> {
  FieldRequestsBloc({
    required this.requests,
    required this.record,
    required this.refresh,
    required this.clock,
    required this.user,
    this.connection,
    this.pageSize = 20,
  }) : super(const FieldRequestsLoading()) {
    on<FieldRequestsStarted>(_onStarted);
    on<FieldRequestsPageRequested>(_onPageRequested);
    on<FieldRequestsRefreshRequested>(_onRefreshRequested);
    on<FieldChangeRequested>(_onChangeRequested);
    on<FieldRejectionAcknowledged>(_onRejectionAcknowledged);
    on<FieldNoticeAcknowledged>(_onNoticeAcknowledged);
    on<_FieldSnapshotArrived>(_onSnapshot);
    on<_FieldWatchFailed>(_onWatchFailed);
    on<_FieldConnectionChanged>(_onConnectionChanged);
    _connectionSubscription = connection?.listen((cause) => add(_FieldConnectionChanged(cause)));
  }

  final OfflineRequests requests;
  final RecordWashChange record;

  /// Šalje red i preuzima svežu listu u lokalnu bazu; baca izuzetak ako server nije dostupan.
  final Future<void> Function() refresh;
  final Clock clock;
  final User user;

  /// Ishod provera servera koje teku u pozadini: `null` kada je veza radila, inače razlog prekida.
  /// Tako se prekid prikaže i skloni bez korisnikove radnje.
  final Stream<Object?>? connection;
  final int pageSize;

  StreamSubscription<OfflineRequestsSnapshot>? _subscription;
  StreamSubscription<Object?>? _connectionSubscription;
  int _offset = 0;
  bool _refreshing = false;
  Object? _offline;
  WashRequestId? _busyId;

  Future<void> _onStarted(FieldRequestsStarted event, Emitter<FieldRequestsState> emit) async {
    _watch();
    await _refresh(emit);
  }

  void _onPageRequested(FieldRequestsPageRequested event, Emitter<FieldRequestsState> emit) {
    if (_busyId != null) return;
    _offset = event.offset < 0 ? 0 : event.offset;
    _watch();
  }

  Future<void> _onRefreshRequested(FieldRequestsRefreshRequested event, Emitter<FieldRequestsState> emit) =>
      _refresh(emit);

  Future<void> _onChangeRequested(FieldChangeRequested event, Emitter<FieldRequestsState> emit) async {
    final current = state;
    if (current is! FieldRequestsReady || _busyId != null) return;
    _busyId = event.request.id;
    emit(current.copyWith(busyId: _busyId, clearBusy: false));
    FieldNotice notice;
    try {
      final recorded = await record(by: user, request: event.request, kind: event.kind, reason: event.reason);
      notice = switch (recorded.result) {
        Success() => FieldChangeQueued(event.kind, locationFailure: recorded.locationFailure),
        Failure(:final error) => FieldChangeRefused(error),
      };
    } on Exception catch (cause) {
      notice = FieldChangeFailed(cause);
    }
    _busyId = null;
    if (state case final FieldRequestsReady ready) emit(ready.copyWith(clearBusy: true, notice: notice));
  }

  Future<void> _onRejectionAcknowledged(FieldRejectionAcknowledged event, Emitter<FieldRequestsState> emit) =>
      requests.acknowledge(user.id, event.key);

  void _onNoticeAcknowledged(FieldNoticeAcknowledged event, Emitter<FieldRequestsState> emit) {
    if (state case final FieldRequestsReady ready when ready.notice != null) emit(ready.copyWith(clearNotice: true));
  }

  void _onSnapshot(_FieldSnapshotArrived event, Emitter<FieldRequestsState> emit) {
    final snapshot = event.snapshot;
    final page = snapshot.page;
    if (page.isPastEnd) {
      _offset = page.lastOffset;
      _watch();
      return;
    }
    final now = clock.now();
    final previous = state;
    emit(
      FieldRequestsReady(
        page: page,
        refreshedAt: snapshot.refreshedAt,
        pending: snapshot.pending,
        rejected: [for (final item in snapshot.rejected) FieldRejection(item.change, item.reason)],
        actions: {
          for (final request in page.items)
            if (availableWashChanges(user, request, now) case final kinds when kinds.isNotEmpty) request.id: kinds,
        },
        washerLate: {
          for (final request in page.items)
            if (isWasherLate(request, now: now)) request.id,
        },
        refreshing: _refreshing,
        offline: _offline,
        busyId: _busyId,
        notice: previous is FieldRequestsReady ? previous.notice : null,
      ),
    );
  }

  void _onConnectionChanged(_FieldConnectionChanged event, Emitter<FieldRequestsState> emit) {
    if (event.cause is SessionExpiredException) return;
    _offline = event.cause;
    _emitStatus(emit);
  }

  void _onWatchFailed(_FieldWatchFailed event, Emitter<FieldRequestsState> emit) =>
      emit(FieldRequestsFailure(event.cause));

  void _watch() {
    unawaited(_subscription?.cancel());
    _subscription = requests
        .watch(user.id, RequestQuery(scope: RequestScope.mine, limit: pageSize, offset: _offset))
        .listen(
          (snapshot) => add(_FieldSnapshotArrived(snapshot)),
          onError: (Object cause) => add(_FieldWatchFailed(cause)),
        );
  }

  Future<void> _refresh(Emitter<FieldRequestsState> emit) async {
    if (_refreshing) return;
    _refreshing = true;
    _emitStatus(emit);
    try {
      await refresh();
      _offline = null;
    } on SessionExpiredException {
      // Prijava je istekla; AuthBloc vraća korisnika na prijavu.
    } on Exception catch (cause) {
      _offline = cause;
    }
    _refreshing = false;
    _emitStatus(emit);
  }

  void _emitStatus(Emitter<FieldRequestsState> emit) {
    if (state case final FieldRequestsReady ready) {
      emit(ready.copyWith(refreshing: _refreshing, offline: _offline, clearOffline: _offline == null));
    }
  }

  @override
  Future<void> close() async {
    await _connectionSubscription?.cancel();
    await _subscription?.cancel();
    return super.close();
  }
}
