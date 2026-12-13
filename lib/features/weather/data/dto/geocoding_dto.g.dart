// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'geocoding_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_GeocodingResponseDto _$GeocodingResponseDtoFromJson(
  Map<String, dynamic> json,
) => _GeocodingResponseDto(
  results:
      (json['results'] as List<dynamic>?)
          ?.map((e) => GeocodingResultDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <GeocodingResultDto>[],
);

Map<String, dynamic> _$GeocodingResponseDtoToJson(
  _GeocodingResponseDto instance,
) => <String, dynamic>{'results': instance.results};

_GeocodingResultDto _$GeocodingResultDtoFromJson(Map<String, dynamic> json) =>
    _GeocodingResultDto(
      id: (json['id'] as num?)?.toInt(),
      name: json['name'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      country: json['country'] as String?,
      admin1: json['admin1'] as String?,
      timezone: json['timezone'] as String?,
    );

Map<String, dynamic> _$GeocodingResultDtoToJson(_GeocodingResultDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'country': instance.country,
      'admin1': instance.admin1,
      'timezone': instance.timezone,
    };
