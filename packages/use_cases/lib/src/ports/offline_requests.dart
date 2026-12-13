import 'package:domain/domain.dart';

import '../request_query.dart';

typedef OfflineRequestsSnapshot = ({
  RequestPage page,
  DateTime? refreshedAt,
  Set<WashRequestId> pending,
  List<({WashChange change, DomainError reason})> rejected,
});

abstract interface class OfflineRequests {
  Stream<OfflineRequestsSnapshot> watch(UserId owner, RequestQuery query);

  Stream<WashRequest?> watchRequest(UserId owner, WashRequestId id);

  Future<void> refresh(UserId owner);

  Future<Result<WashRequest>> enqueue(WashChange change);

  Future<void> acknowledge(UserId owner, String changeKey);
}
