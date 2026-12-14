import 'package:domain/domain.dart';

import 'ports/offline_requests.dart';
import 'ports/wash_location_reader.dart';

/// Beleži nameru korisnika (početak, završetak ili otkazivanje) u lokalni red.
///
/// Ključ operacije nastaje samo ovde, pri dodavanju u red, pa svaki ponovni pokušaj slanja nosi isti ključ.
/// Lokacija se čita samo pri početku; odbijena dozvola ili uređaj bez lokacije ne sprečavaju početak.
final class RecordWashChange {
  const RecordWashChange({required this.requests, this.location, this.afterQueued});

  final OfflineRequests requests;
  final WashLocationReader? location;
  final void Function()? afterQueued;

  Future<Result<WashRequest>> call({
    required User by,
    required WashRequest request,
    required WashChangeKind kind,
    String reason = '',
  }) async {
    final point = kind == WashChangeKind.start ? await _readLocation() : null;
    final result = await requests.enqueue(
      WashChange(
        key: WashChange.newKey(),
        ownerId: by.id,
        requestId: request.id,
        kind: kind,
        expectedVersion: request.version,
        reason: kind == WashChangeKind.cancel ? reason : '',
        location: point,
      ),
    );
    if (result.isSuccess) afterQueued?.call();
    return result;
  }

  Future<WashLocation?> _readLocation() async {
    final reader = location;
    if (reader == null) return null;
    try {
      final point = (await reader.read()).location;
      return point != null && point.isValid ? point : null;
    } on Exception {
      return null;
    }
  }
}
