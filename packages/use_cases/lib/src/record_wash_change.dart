import 'package:domain/domain.dart';

import 'ports/offline_requests.dart';
import 'ports/wash_location_reader.dart';

/// Ishod beleženja: rezultat lokalnog upisa i, za početak bez lokacije, razlog zašto lokacija nije snimljena.
typedef RecordedWashChange = ({Result<WashRequest> result, WashLocationFailure? locationFailure});

/// Beleži nameru korisnika (početak, završetak ili otkazivanje) u lokalni red.
///
/// Ključ operacije nastaje samo ovde, pri dodavanju u red, pa svaki ponovni pokušaj slanja nosi isti ključ.
/// Lokacija se čita samo pri početku; odbijena dozvola ili uređaj bez lokacije ne sprečavaju početak,
/// ali se razlog vraća da ga ekran prikaže. Bez čitača lokacije platforma se smatra nepodržanom.
final class RecordWashChange {
  const RecordWashChange({required this.requests, this.location, this.afterQueued});

  final OfflineRequests requests;
  final WashLocationReader? location;
  final void Function()? afterQueued;

  Future<RecordedWashChange> call({
    required User by,
    required WashRequest request,
    required WashChangeKind kind,
    String reason = '',
  }) async {
    final reading = kind == WashChangeKind.start ? await _readLocation() : null;
    final point = reading?.location;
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
    return (result: result, locationFailure: point == null ? reading?.failure : null);
  }

  Future<WashLocationResult> _readLocation() async {
    final reader = location;
    if (reader == null) return (location: null, failure: WashLocationFailure.unsupported);
    try {
      final reading = await reader.read();
      final point = reading.location;
      if (point != null && point.isValid) return (location: point, failure: null);
      return (location: null, failure: reading.failure ?? WashLocationFailure.unavailable);
    } on Exception {
      return (location: null, failure: WashLocationFailure.unavailable);
    }
  }
}
