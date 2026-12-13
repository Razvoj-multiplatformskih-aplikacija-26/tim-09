import 'package:domain/domain.dart';

typedef QueuedWashChange = ({WashChange change, int attempts, DateTime nextAttemptAt});

abstract interface class WashChangeQueue {
  Future<QueuedWashChange?> first(UserId owner);

  Future<void> confirm(WashChange change, WashRequest? current);

  Future<void> reject(WashChange change, DomainError reason);

  Future<void> retry(WashChange change, {required int attempts, required DateTime nextAttemptAt});
}

abstract interface class WashChangeSender {
  Future<Result<WashRequest?>> send(WashChange change);
}
