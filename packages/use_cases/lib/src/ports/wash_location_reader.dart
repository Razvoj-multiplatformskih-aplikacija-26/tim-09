import 'package:domain/domain.dart';

enum WashLocationFailure { unsupported, permissionDenied, unavailable }

typedef WashLocationResult = ({WashLocation? location, WashLocationFailure? failure});

abstract interface class WashLocationReader {
  Future<WashLocationResult> read();
}
