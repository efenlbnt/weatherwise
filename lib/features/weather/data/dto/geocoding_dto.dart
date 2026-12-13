import 'package:freezed_annotation/freezed_annotation.dart';

part 'geocoding_dto.freezed.dart';
part 'geocoding_dto.g.dart';

/// Open-Meteo `/v1/search` response.
@freezed
abstract class GeocodingResponseDto with _$GeocodingResponseDto {
  const factory({
    /// Open-Meteo omits `results` entirely when nothing matches.
    @Default(<GeocodingResultDto>[]) List<GeocodingResultDto> results,
  }) = _GeocodingResponseDto;

  factory fromJson(Map<String, dynamic> json) =>
      _$GeocodingResponseDtoFromJson(json);
}

@freezed
abstract class GeocodingResultDto with _$GeocodingResultDto {
  const factory({
    int? id,
    String? name,
    double? latitude,
    double? longitude,
    String? country,
    String? admin1,
    String? timezone,
  }) = _GeocodingResultDto;

  factory fromJson(Map<String, dynamic> json) =>
      _$GeocodingResultDtoFromJson(json);
}
