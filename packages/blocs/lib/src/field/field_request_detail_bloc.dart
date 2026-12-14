import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:domain/domain.dart';
import 'package:equatable/equatable.dart';
import 'package:use_cases/use_cases.dart';

/// Detalj jednog zahteva iz lokalne baze. Radi i bez mreže i za zahtev koji nije na učitanoj stranici liste,
/// i prati privremeni prikaz dok radnja čeka potvrdu servera.
final class FieldRequestDetailBloc extends Bloc<_FieldDetailEvent, FieldRequestDetailState> {
  FieldRequestDetailBloc({required this.requests, required this.owner, required this.id})
    : super(const FieldRequestDetailLoading()) {
    on<_FieldDetailArrived>(
      (event, emit) => emit(
        event.request == null ? const FieldRequestDetailUnavailable() : FieldRequestDetailLoaded(event.request!),
      ),
    );
    on<_FieldDetailFailed>((event, emit) => emit(FieldRequestDetailFailure(event.cause)));
    _subscription = requests
        .watchRequest(owner, id)
        .listen(
          (request) => add(_FieldDetailArrived(request)),
          onError: (Object cause) => add(_FieldDetailFailed(cause)),
        );
  }

  final OfflineRequests requests;
  final UserId owner;
  final WashRequestId id;
  late final StreamSubscription<WashRequest?> _subscription;

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}

sealed class _FieldDetailEvent {
  const _FieldDetailEvent();
}

final class _FieldDetailArrived extends _FieldDetailEvent {
  const _FieldDetailArrived(this.request);

  final WashRequest? request;
}

final class _FieldDetailFailed extends _FieldDetailEvent {
  const _FieldDetailFailed(this.cause);

  final Object cause;
}

sealed class FieldRequestDetailState extends Equatable {
  const FieldRequestDetailState();

  @override
  List<Object?> get props => const [];

  @override
  String toString() => '$runtimeType';
}

final class FieldRequestDetailLoading extends FieldRequestDetailState {
  const FieldRequestDetailLoading();
}

/// Zapis nije u lokalnoj bazi ovog naloga: tuđ, nepostojeći ili više nedostupan.
final class FieldRequestDetailUnavailable extends FieldRequestDetailState {
  const FieldRequestDetailUnavailable();
}

final class FieldRequestDetailFailure extends FieldRequestDetailState {
  const FieldRequestDetailFailure(this.cause);

  final Object cause;

  @override
  List<Object?> get props => [cause];
}

final class FieldRequestDetailLoaded extends FieldRequestDetailState {
  const FieldRequestDetailLoaded(this.request);

  final WashRequest request;

  @override
  List<Object?> get props => [request];

  @override
  String toString() => 'FieldRequestDetailLoaded(${request.id.value}, ${request.status})';
}
