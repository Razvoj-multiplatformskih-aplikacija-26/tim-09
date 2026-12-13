import 'package:api_mapping/api_mapping.dart';
import 'package:contracts/contracts.dart';
import 'package:domain/domain.dart';
import 'package:use_cases/use_cases.dart';

import 'car_wash_api.dart';

final class HttpWashChangeSender implements WashChangeSender {
  const HttpWashChangeSender({required this.api, required this.requests});

  final CarWashApi api;
  final WashRequestRepository requests;

  @override
  Future<Result<WashRequest?>> send(WashChange change) async {
    if (!api.session.isActive) throw const SessionExpiredException();
    final answer = await api.post(
      '/requests/${Uri.encodeComponent(change.requestId.value)}/sync',
      idempotencyKey: change.key,
      body: washChangeToDto(change).toJson(),
    );
    return switch (answer) {
      ApiOk(replayed: true) => Success(await requests.find(change.requestId)),
      ApiOk(:final json) => Success(
        readContract(json, (data) => requestFromDto(RequestResponse.fromJson(data).request)),
      ),
      ApiRejected(:final error) => Failure(errorFromDto(error)),
    };
  }
}
