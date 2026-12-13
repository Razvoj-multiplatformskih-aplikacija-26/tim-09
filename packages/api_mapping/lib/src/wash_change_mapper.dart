import 'package:contracts/contracts.dart';
import 'package:domain/domain.dart';

WashChangeDto washChangeToDto(WashChange change) => WashChangeDto(
  actorId: change.ownerId.value,
  kind: change.kind.name,
  expectedVersion: change.expectedVersion,
  reason: change.kind == WashChangeKind.cancel ? change.reason : null,
  latitude: change.location?.latitude,
  longitude: change.location?.longitude,
  previousKey: change.previousKey,
);

WashChange washChangeFromDto(WashChangeDto dto, {required WashRequestId id, required String key}) => WashChange(
  key: key,
  ownerId: UserId(dto.actorId),
  requestId: id,
  kind: WashChangeKind.values.byName(dto.kind),
  expectedVersion: dto.expectedVersion,
  reason: dto.reason ?? '',
  location: dto.latitude == null ? null : WashLocation(latitude: dto.latitude!, longitude: dto.longitude!),
  previousKey: dto.previousKey,
);
