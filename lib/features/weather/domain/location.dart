import 'package:freezed_annotation/freezed_annotation.dart';

part 'location.freezed.dart';
part 'location.g.dart';

@freezed
abstract class Location with _$Location {
  const factory({
    /// Open-Meteo geocoding id.
    required int id,
    required String name,
    required double latitude,
    required double longitude,
    String? country,
    String? admin1,

    /// IANA timezone name, e.g. `Europe/Istanbul`.
    String? timezone,
  }) = _Location;

  const new _();

  factory fromJson(Map<String, dynamic> json) => _$LocationFromJson(json);

  /// Id of the device's own position, which has no geocoding entry.
  static const currentLocationId = 0;

  bool get isCurrent => id == currentLocationId;
}
