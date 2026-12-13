import 'package:weatherwise/features/weather/domain/location.dart';

/// "admin1, country" line shown under a location name; `null` when the
/// location has neither.
String? locationSubtitle(Location location) {
  final parts = [
    location.admin1,
    location.country,
  ].nonNulls.where((part) => part.isNotEmpty);
  return parts.isEmpty ? null : parts.join(', ');
}
