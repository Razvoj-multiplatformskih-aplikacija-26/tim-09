import 'dart:math';

import '../errors.dart';
import '../identifiers.dart';
import '../permissions.dart';
import '../result.dart';
import '../user.dart';
import 'transitions.dart';
import 'wash_request.dart';
import 'wash_status.dart';

enum WashChangeKind { start, complete, cancel }

final class WashLocation {
  const WashLocation({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;

  bool get isValid =>
      latitude.isFinite &&
      longitude.isFinite &&
      latitude >= -90 &&
      latitude <= 90 &&
      longitude >= -180 &&
      longitude <= 180;
}

final class WashChange {
  const WashChange({
    required this.key,
    required this.ownerId,
    required this.requestId,
    required this.kind,
    required this.expectedVersion,
    this.reason = '',
    this.location,
    this.previousKey,
  });

  final String key;
  final UserId ownerId;
  final WashRequestId requestId;
  final WashChangeKind kind;
  final int expectedVersion;
  final String reason;
  final WashLocation? location;
  final String? previousKey;

  static final _random = Random.secure();

  static String newKey() => List.generate(24, (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
}

Result<WashRequest> applyWashChange(WashRequest request, WashChange change, {required User by, required DateTime now}) {
  if (change.ownerId != by.id || !mayViewRequest(by, request)) return const Failure(NotAllowed());
  if (change.kind == WashChangeKind.cancel) {
    if (by.role != Role.client || request.clientId != by.id) return const Failure(NotAllowed());
  } else if (by.role != Role.washer || by.washerId == null) {
    return const Failure(NotAllowed());
  }

  final status = request.status;
  if (request.version != change.expectedVersion) {
    final sameIntent = switch ((change.kind, status)) {
      (WashChangeKind.start, InProgress(:final washerId)) => washerId == by.washerId,
      (WashChangeKind.complete, Completed(:final washerId)) => washerId == by.washerId,
      (WashChangeKind.cancel, Cancelled(:final reason, :final cancelledBy)) =>
        cancelledBy == by.id && reason == change.reason,
      _ => false,
    };
    return request.version == change.expectedVersion + 1 && sameIntent
        ? Success(request)
        : const Failure(RequestChanged());
  }

  final at = now.toUtc();
  final Result<WashRequest> result;
  switch (change.kind) {
    case WashChangeKind.cancel:
      result = cancelRequest(request, by: by, now: at, reason: change.reason);
    case WashChangeKind.start:
      final next = InProgress(washerId: by.washerId!, arrivedAt: at);
      result = status is Accepted
          ? Success(request.copyWith(status: next))
          : Failure(InvalidTransition(from: status, to: next));
    case WashChangeKind.complete:
      final next = Completed(finishedAt: at, washerId: by.washerId);
      result = status is InProgress
          ? Success(request.copyWith(status: next))
          : Failure(InvalidTransition(from: status, to: next));
  }

  return switch (result) {
    Success(:final value) => Success(value.copyWith(version: request.version + 1)),
    Failure() => result,
  };
}
