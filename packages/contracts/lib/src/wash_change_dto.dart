import 'json_values.dart';

const idempotencyKeyHeader = 'Idempotency-Key';
const idempotentReplayedHeader = 'Idempotent-Replayed';

bool validChangeKey(String key) => RegExp(r'^[A-Za-z0-9_-]{1,128}$').hasMatch(key);

final class WashChangeDto {
  const WashChangeDto({
    required this.actorId,
    required this.kind,
    required this.expectedVersion,
    this.reason,
    this.latitude,
    this.longitude,
    this.previousKey,
  });

  factory WashChangeDto.fromJson(Map<String, Object?> json) {
    jsonFields(json, {'actorId', 'kind', 'expectedVersion', 'reason', 'location', 'previousKey'});
    final kind = jsonString(json, 'kind');
    final version = jsonInt(json, 'expectedVersion');
    final reason = jsonOptionalString(json, 'reason');
    final previousKey = jsonOptionalString(json, 'previousKey');
    if (!{'start', 'complete', 'cancel'}.contains(kind) ||
        version < 0 ||
        (reason != null && (kind != 'cancel' || reason.length > 300)) ||
        (previousKey != null && !validChangeKey(previousKey))) {
      throw const FormatException('Invalid wash change.');
    }
    double? latitude;
    double? longitude;
    if (json['location'] != null) {
      final location = jsonObject(json['location']);
      jsonFields(location, {'latitude', 'longitude'});
      final lat = location['latitude'];
      final lon = location['longitude'];
      if (kind != 'start' ||
          lat is! num ||
          lon is! num ||
          !lat.isFinite ||
          !lon.isFinite ||
          lat < -90 ||
          lat > 90 ||
          lon < -180 ||
          lon > 180) {
        throw const FormatException('Invalid wash location.');
      }
      latitude = lat.toDouble();
      longitude = lon.toDouble();
    }
    return WashChangeDto(
      actorId: jsonString(json, 'actorId'),
      kind: kind,
      expectedVersion: version,
      reason: reason,
      latitude: latitude,
      longitude: longitude,
      previousKey: previousKey,
    );
  }

  final String actorId;
  final String kind;
  final int expectedVersion;
  final String? reason;
  final double? latitude;
  final double? longitude;
  final String? previousKey;

  Map<String, Object?> toJson() => {
    'actorId': actorId,
    'kind': kind,
    'expectedVersion': expectedVersion,
    if (reason != null) 'reason': reason,
    if (latitude != null) 'location': {'latitude': latitude, 'longitude': longitude},
    if (previousKey != null) 'previousKey': previousKey,
  };
}
