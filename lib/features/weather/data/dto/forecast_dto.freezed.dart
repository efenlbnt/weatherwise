// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'forecast_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ForecastDto {

 CurrentDto? get current; HourlyDto? get hourly; DailyDto? get daily;
/// Create a copy of ForecastDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ForecastDtoCopyWith<ForecastDto> get copyWith => _$ForecastDtoCopyWithImpl<ForecastDto>(this as ForecastDto, _$identity);

  /// Serializes this ForecastDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ForecastDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ForecastDto&&(identical(other.current, _this.current) || other.current == _this.current)&&(identical(other.hourly, _this.hourly) || other.hourly == _this.hourly)&&(identical(other.daily, _this.daily) || other.daily == _this.daily));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ForecastDto;
  return Object.hash(runtimeType,_this.current,_this.hourly,_this.daily);
}

@override
String toString() {
  final _this = this as ForecastDto;
  return 'ForecastDto(current: ${_this.current}, hourly: ${_this.hourly}, daily: ${_this.daily})';
}


}

/// @nodoc
abstract mixin class $ForecastDtoCopyWith<$Res>  {
  factory $ForecastDtoCopyWith(ForecastDto value, $Res Function(ForecastDto) _then) = _$ForecastDtoCopyWithImpl;
@useResult
$Res call({
 CurrentDto? current, HourlyDto? hourly, DailyDto? daily
});


$CurrentDtoCopyWith<$Res>? get current;$HourlyDtoCopyWith<$Res>? get hourly;$DailyDtoCopyWith<$Res>? get daily;

}
/// @nodoc
class _$ForecastDtoCopyWithImpl<$Res>
    implements $ForecastDtoCopyWith<$Res> {
  _$ForecastDtoCopyWithImpl(this._self, this._then);

  final ForecastDto _self;
  final $Res Function(ForecastDto) _then;

/// Create a copy of ForecastDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? current = freezed,Object? hourly = freezed,Object? daily = freezed,}) {
  return _then(ForecastDto(
current: freezed == current ? _self.current : current // ignore: cast_nullable_to_non_nullable
as CurrentDto?,hourly: freezed == hourly ? _self.hourly : hourly // ignore: cast_nullable_to_non_nullable
as HourlyDto?,daily: freezed == daily ? _self.daily : daily // ignore: cast_nullable_to_non_nullable
as DailyDto?,
  ));
}
/// Create a copy of ForecastDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CurrentDtoCopyWith<$Res>? get current {
    if (_self.current == null) {
    return null;
  }

  return $CurrentDtoCopyWith<$Res>(_self.current!, (value) {
    return _then(_self.copyWith(current: value));
  });
}/// Create a copy of ForecastDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HourlyDtoCopyWith<$Res>? get hourly {
    if (_self.hourly == null) {
    return null;
  }

  return $HourlyDtoCopyWith<$Res>(_self.hourly!, (value) {
    return _then(_self.copyWith(hourly: value));
  });
}/// Create a copy of ForecastDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DailyDtoCopyWith<$Res>? get daily {
    if (_self.daily == null) {
    return null;
  }

  return $DailyDtoCopyWith<$Res>(_self.daily!, (value) {
    return _then(_self.copyWith(daily: value));
  });
}
}


/// Adds pattern-matching-related methods to [ForecastDto].
extension ForecastDtoPatterns on ForecastDto {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ForecastDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ForecastDto() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ForecastDto value)  $default,){
final _that = this;
switch (_that) {
case _ForecastDto():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ForecastDto value)?  $default,){
final _that = this;
switch (_that) {
case _ForecastDto() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( CurrentDto? current,  HourlyDto? hourly,  DailyDto? daily)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ForecastDto() when $default != null:
return $default(_that.current,_that.hourly,_that.daily);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( CurrentDto? current,  HourlyDto? hourly,  DailyDto? daily)  $default,) {final _that = this;
switch (_that) {
case _ForecastDto():
return $default(_that.current,_that.hourly,_that.daily);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( CurrentDto? current,  HourlyDto? hourly,  DailyDto? daily)?  $default,) {final _that = this;
switch (_that) {
case _ForecastDto() when $default != null:
return $default(_that.current,_that.hourly,_that.daily);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ForecastDto implements ForecastDto {
  const _ForecastDto({this.current, this.hourly, this.daily});
  factory _ForecastDto.fromJson(Map<String, dynamic> json) => _$ForecastDtoFromJson(json);

@override final  CurrentDto? current;
@override final  HourlyDto? hourly;
@override final  DailyDto? daily;

/// Create a copy of ForecastDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ForecastDtoCopyWith<_ForecastDto> get copyWith => __$ForecastDtoCopyWithImpl<_ForecastDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ForecastDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ForecastDto&&(identical(other.current, current) || other.current == current)&&(identical(other.hourly, hourly) || other.hourly == hourly)&&(identical(other.daily, daily) || other.daily == daily));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,current,hourly,daily);
}

@override
String toString() {
    return 'ForecastDto(current: $current, hourly: $hourly, daily: $daily)';
}


}

/// @nodoc
abstract mixin class _$ForecastDtoCopyWith<$Res> implements $ForecastDtoCopyWith<$Res> {
  factory _$ForecastDtoCopyWith(_ForecastDto value, $Res Function(_ForecastDto) _then) = __$ForecastDtoCopyWithImpl;
@override @useResult
$Res call({
 CurrentDto? current, HourlyDto? hourly, DailyDto? daily
});


@override $CurrentDtoCopyWith<$Res>? get current;@override $HourlyDtoCopyWith<$Res>? get hourly;@override $DailyDtoCopyWith<$Res>? get daily;

}
/// @nodoc
class __$ForecastDtoCopyWithImpl<$Res>
    implements _$ForecastDtoCopyWith<$Res> {
  __$ForecastDtoCopyWithImpl(this._self, this._then);

  final _ForecastDto _self;
  final $Res Function(_ForecastDto) _then;

/// Create a copy of ForecastDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? current = freezed,Object? hourly = freezed,Object? daily = freezed,}) {
  return _then(_ForecastDto(
current: freezed == current ? _self.current : current // ignore: cast_nullable_to_non_nullable
as CurrentDto?,hourly: freezed == hourly ? _self.hourly : hourly // ignore: cast_nullable_to_non_nullable
as HourlyDto?,daily: freezed == daily ? _self.daily : daily // ignore: cast_nullable_to_non_nullable
as DailyDto?,
  ));
}

/// Create a copy of ForecastDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CurrentDtoCopyWith<$Res>? get current {
    if (_self.current == null) {
    return null;
  }

  return $CurrentDtoCopyWith<$Res>(_self.current!, (value) {
    return _then(_self.copyWith(current: value));
  });
}/// Create a copy of ForecastDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HourlyDtoCopyWith<$Res>? get hourly {
    if (_self.hourly == null) {
    return null;
  }

  return $HourlyDtoCopyWith<$Res>(_self.hourly!, (value) {
    return _then(_self.copyWith(hourly: value));
  });
}/// Create a copy of ForecastDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DailyDtoCopyWith<$Res>? get daily {
    if (_self.daily == null) {
    return null;
  }

  return $DailyDtoCopyWith<$Res>(_self.daily!, (value) {
    return _then(_self.copyWith(daily: value));
  });
}
}


/// @nodoc
mixin _$CurrentDto {

 String? get time;@JsonKey(name: 'temperature_2m') double? get temperature;@JsonKey(name: 'apparent_temperature') double? get apparentTemperature;@JsonKey(name: 'weather_code') int? get weatherCode;@JsonKey(name: 'is_day') int? get isDay;@JsonKey(name: 'wind_speed_10m') double? get windSpeed;@JsonKey(name: 'wind_direction_10m') int? get windDirection;@JsonKey(name: 'relative_humidity_2m') int? get humidity; double? get precipitation;@JsonKey(name: 'uv_index') double? get uvIndex;
/// Create a copy of CurrentDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CurrentDtoCopyWith<CurrentDto> get copyWith => _$CurrentDtoCopyWithImpl<CurrentDto>(this as CurrentDto, _$identity);

  /// Serializes this CurrentDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CurrentDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CurrentDto&&(identical(other.time, _this.time) || other.time == _this.time)&&(identical(other.temperature, _this.temperature) || other.temperature == _this.temperature)&&(identical(other.apparentTemperature, _this.apparentTemperature) || other.apparentTemperature == _this.apparentTemperature)&&(identical(other.weatherCode, _this.weatherCode) || other.weatherCode == _this.weatherCode)&&(identical(other.isDay, _this.isDay) || other.isDay == _this.isDay)&&(identical(other.windSpeed, _this.windSpeed) || other.windSpeed == _this.windSpeed)&&(identical(other.windDirection, _this.windDirection) || other.windDirection == _this.windDirection)&&(identical(other.humidity, _this.humidity) || other.humidity == _this.humidity)&&(identical(other.precipitation, _this.precipitation) || other.precipitation == _this.precipitation)&&(identical(other.uvIndex, _this.uvIndex) || other.uvIndex == _this.uvIndex));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CurrentDto;
  return Object.hash(runtimeType,_this.time,_this.temperature,_this.apparentTemperature,_this.weatherCode,_this.isDay,_this.windSpeed,_this.windDirection,_this.humidity,_this.precipitation,_this.uvIndex);
}

@override
String toString() {
  final _this = this as CurrentDto;
  return 'CurrentDto(time: ${_this.time}, temperature: ${_this.temperature}, apparentTemperature: ${_this.apparentTemperature}, weatherCode: ${_this.weatherCode}, isDay: ${_this.isDay}, windSpeed: ${_this.windSpeed}, windDirection: ${_this.windDirection}, humidity: ${_this.humidity}, precipitation: ${_this.precipitation}, uvIndex: ${_this.uvIndex})';
}


}

/// @nodoc
abstract mixin class $CurrentDtoCopyWith<$Res>  {
  factory $CurrentDtoCopyWith(CurrentDto value, $Res Function(CurrentDto) _then) = _$CurrentDtoCopyWithImpl;
@useResult
$Res call({
 String? time,@JsonKey(name: 'temperature_2m') double? temperature,@JsonKey(name: 'apparent_temperature') double? apparentTemperature,@JsonKey(name: 'weather_code') int? weatherCode,@JsonKey(name: 'is_day') int? isDay,@JsonKey(name: 'wind_speed_10m') double? windSpeed,@JsonKey(name: 'wind_direction_10m') int? windDirection,@JsonKey(name: 'relative_humidity_2m') int? humidity, double? precipitation,@JsonKey(name: 'uv_index') double? uvIndex
});




}
/// @nodoc
class _$CurrentDtoCopyWithImpl<$Res>
    implements $CurrentDtoCopyWith<$Res> {
  _$CurrentDtoCopyWithImpl(this._self, this._then);

  final CurrentDto _self;
  final $Res Function(CurrentDto) _then;

/// Create a copy of CurrentDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? time = freezed,Object? temperature = freezed,Object? apparentTemperature = freezed,Object? weatherCode = freezed,Object? isDay = freezed,Object? windSpeed = freezed,Object? windDirection = freezed,Object? humidity = freezed,Object? precipitation = freezed,Object? uvIndex = freezed,}) {
  return _then(CurrentDto(
time: freezed == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as String?,temperature: freezed == temperature ? _self.temperature : temperature // ignore: cast_nullable_to_non_nullable
as double?,apparentTemperature: freezed == apparentTemperature ? _self.apparentTemperature : apparentTemperature // ignore: cast_nullable_to_non_nullable
as double?,weatherCode: freezed == weatherCode ? _self.weatherCode : weatherCode // ignore: cast_nullable_to_non_nullable
as int?,isDay: freezed == isDay ? _self.isDay : isDay // ignore: cast_nullable_to_non_nullable
as int?,windSpeed: freezed == windSpeed ? _self.windSpeed : windSpeed // ignore: cast_nullable_to_non_nullable
as double?,windDirection: freezed == windDirection ? _self.windDirection : windDirection // ignore: cast_nullable_to_non_nullable
as int?,humidity: freezed == humidity ? _self.humidity : humidity // ignore: cast_nullable_to_non_nullable
as int?,precipitation: freezed == precipitation ? _self.precipitation : precipitation // ignore: cast_nullable_to_non_nullable
as double?,uvIndex: freezed == uvIndex ? _self.uvIndex : uvIndex // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [CurrentDto].
extension CurrentDtoPatterns on CurrentDto {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CurrentDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CurrentDto() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CurrentDto value)  $default,){
final _that = this;
switch (_that) {
case _CurrentDto():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CurrentDto value)?  $default,){
final _that = this;
switch (_that) {
case _CurrentDto() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? time, @JsonKey(name: 'temperature_2m')  double? temperature, @JsonKey(name: 'apparent_temperature')  double? apparentTemperature, @JsonKey(name: 'weather_code')  int? weatherCode, @JsonKey(name: 'is_day')  int? isDay, @JsonKey(name: 'wind_speed_10m')  double? windSpeed, @JsonKey(name: 'wind_direction_10m')  int? windDirection, @JsonKey(name: 'relative_humidity_2m')  int? humidity,  double? precipitation, @JsonKey(name: 'uv_index')  double? uvIndex)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CurrentDto() when $default != null:
return $default(_that.time,_that.temperature,_that.apparentTemperature,_that.weatherCode,_that.isDay,_that.windSpeed,_that.windDirection,_that.humidity,_that.precipitation,_that.uvIndex);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? time, @JsonKey(name: 'temperature_2m')  double? temperature, @JsonKey(name: 'apparent_temperature')  double? apparentTemperature, @JsonKey(name: 'weather_code')  int? weatherCode, @JsonKey(name: 'is_day')  int? isDay, @JsonKey(name: 'wind_speed_10m')  double? windSpeed, @JsonKey(name: 'wind_direction_10m')  int? windDirection, @JsonKey(name: 'relative_humidity_2m')  int? humidity,  double? precipitation, @JsonKey(name: 'uv_index')  double? uvIndex)  $default,) {final _that = this;
switch (_that) {
case _CurrentDto():
return $default(_that.time,_that.temperature,_that.apparentTemperature,_that.weatherCode,_that.isDay,_that.windSpeed,_that.windDirection,_that.humidity,_that.precipitation,_that.uvIndex);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? time, @JsonKey(name: 'temperature_2m')  double? temperature, @JsonKey(name: 'apparent_temperature')  double? apparentTemperature, @JsonKey(name: 'weather_code')  int? weatherCode, @JsonKey(name: 'is_day')  int? isDay, @JsonKey(name: 'wind_speed_10m')  double? windSpeed, @JsonKey(name: 'wind_direction_10m')  int? windDirection, @JsonKey(name: 'relative_humidity_2m')  int? humidity,  double? precipitation, @JsonKey(name: 'uv_index')  double? uvIndex)?  $default,) {final _that = this;
switch (_that) {
case _CurrentDto() when $default != null:
return $default(_that.time,_that.temperature,_that.apparentTemperature,_that.weatherCode,_that.isDay,_that.windSpeed,_that.windDirection,_that.humidity,_that.precipitation,_that.uvIndex);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CurrentDto implements CurrentDto {
  const _CurrentDto({this.time, @JsonKey(name: 'temperature_2m') this.temperature, @JsonKey(name: 'apparent_temperature') this.apparentTemperature, @JsonKey(name: 'weather_code') this.weatherCode, @JsonKey(name: 'is_day') this.isDay, @JsonKey(name: 'wind_speed_10m') this.windSpeed, @JsonKey(name: 'wind_direction_10m') this.windDirection, @JsonKey(name: 'relative_humidity_2m') this.humidity, this.precipitation, @JsonKey(name: 'uv_index') this.uvIndex});
  factory _CurrentDto.fromJson(Map<String, dynamic> json) => _$CurrentDtoFromJson(json);

@override final  String? time;
@override@JsonKey(name: 'temperature_2m') final  double? temperature;
@override@JsonKey(name: 'apparent_temperature') final  double? apparentTemperature;
@override@JsonKey(name: 'weather_code') final  int? weatherCode;
@override@JsonKey(name: 'is_day') final  int? isDay;
@override@JsonKey(name: 'wind_speed_10m') final  double? windSpeed;
@override@JsonKey(name: 'wind_direction_10m') final  int? windDirection;
@override@JsonKey(name: 'relative_humidity_2m') final  int? humidity;
@override final  double? precipitation;
@override@JsonKey(name: 'uv_index') final  double? uvIndex;

/// Create a copy of CurrentDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CurrentDtoCopyWith<_CurrentDto> get copyWith => __$CurrentDtoCopyWithImpl<_CurrentDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CurrentDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CurrentDto&&(identical(other.time, time) || other.time == time)&&(identical(other.temperature, temperature) || other.temperature == temperature)&&(identical(other.apparentTemperature, apparentTemperature) || other.apparentTemperature == apparentTemperature)&&(identical(other.weatherCode, weatherCode) || other.weatherCode == weatherCode)&&(identical(other.isDay, isDay) || other.isDay == isDay)&&(identical(other.windSpeed, windSpeed) || other.windSpeed == windSpeed)&&(identical(other.windDirection, windDirection) || other.windDirection == windDirection)&&(identical(other.humidity, humidity) || other.humidity == humidity)&&(identical(other.precipitation, precipitation) || other.precipitation == precipitation)&&(identical(other.uvIndex, uvIndex) || other.uvIndex == uvIndex));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,time,temperature,apparentTemperature,weatherCode,isDay,windSpeed,windDirection,humidity,precipitation,uvIndex);
}

@override
String toString() {
    return 'CurrentDto(time: $time, temperature: $temperature, apparentTemperature: $apparentTemperature, weatherCode: $weatherCode, isDay: $isDay, windSpeed: $windSpeed, windDirection: $windDirection, humidity: $humidity, precipitation: $precipitation, uvIndex: $uvIndex)';
}


}

/// @nodoc
abstract mixin class _$CurrentDtoCopyWith<$Res> implements $CurrentDtoCopyWith<$Res> {
  factory _$CurrentDtoCopyWith(_CurrentDto value, $Res Function(_CurrentDto) _then) = __$CurrentDtoCopyWithImpl;
@override @useResult
$Res call({
 String? time,@JsonKey(name: 'temperature_2m') double? temperature,@JsonKey(name: 'apparent_temperature') double? apparentTemperature,@JsonKey(name: 'weather_code') int? weatherCode,@JsonKey(name: 'is_day') int? isDay,@JsonKey(name: 'wind_speed_10m') double? windSpeed,@JsonKey(name: 'wind_direction_10m') int? windDirection,@JsonKey(name: 'relative_humidity_2m') int? humidity, double? precipitation,@JsonKey(name: 'uv_index') double? uvIndex
});




}
/// @nodoc
class __$CurrentDtoCopyWithImpl<$Res>
    implements _$CurrentDtoCopyWith<$Res> {
  __$CurrentDtoCopyWithImpl(this._self, this._then);

  final _CurrentDto _self;
  final $Res Function(_CurrentDto) _then;

/// Create a copy of CurrentDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? time = freezed,Object? temperature = freezed,Object? apparentTemperature = freezed,Object? weatherCode = freezed,Object? isDay = freezed,Object? windSpeed = freezed,Object? windDirection = freezed,Object? humidity = freezed,Object? precipitation = freezed,Object? uvIndex = freezed,}) {
  return _then(_CurrentDto(
time: freezed == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as String?,temperature: freezed == temperature ? _self.temperature : temperature // ignore: cast_nullable_to_non_nullable
as double?,apparentTemperature: freezed == apparentTemperature ? _self.apparentTemperature : apparentTemperature // ignore: cast_nullable_to_non_nullable
as double?,weatherCode: freezed == weatherCode ? _self.weatherCode : weatherCode // ignore: cast_nullable_to_non_nullable
as int?,isDay: freezed == isDay ? _self.isDay : isDay // ignore: cast_nullable_to_non_nullable
as int?,windSpeed: freezed == windSpeed ? _self.windSpeed : windSpeed // ignore: cast_nullable_to_non_nullable
as double?,windDirection: freezed == windDirection ? _self.windDirection : windDirection // ignore: cast_nullable_to_non_nullable
as int?,humidity: freezed == humidity ? _self.humidity : humidity // ignore: cast_nullable_to_non_nullable
as int?,precipitation: freezed == precipitation ? _self.precipitation : precipitation // ignore: cast_nullable_to_non_nullable
as double?,uvIndex: freezed == uvIndex ? _self.uvIndex : uvIndex // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}


/// @nodoc
mixin _$HourlyDto {

 List<String?>? get time;@JsonKey(name: 'temperature_2m') List<double?>? get temperature;@JsonKey(name: 'apparent_temperature') List<double?>? get apparentTemperature;@JsonKey(name: 'precipitation_probability') List<int?>? get precipitationProbability;@JsonKey(name: 'weather_code') List<int?>? get weatherCode;@JsonKey(name: 'wind_speed_10m') List<double?>? get windSpeed;@JsonKey(name: 'uv_index') List<double?>? get uvIndex;@JsonKey(name: 'is_day') List<int?>? get isDay;
/// Create a copy of HourlyDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HourlyDtoCopyWith<HourlyDto> get copyWith => _$HourlyDtoCopyWithImpl<HourlyDto>(this as HourlyDto, _$identity);

  /// Serializes this HourlyDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as HourlyDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HourlyDto&&const DeepCollectionEquality().equals(other.time, _this.time)&&const DeepCollectionEquality().equals(other.temperature, _this.temperature)&&const DeepCollectionEquality().equals(other.apparentTemperature, _this.apparentTemperature)&&const DeepCollectionEquality().equals(other.precipitationProbability, _this.precipitationProbability)&&const DeepCollectionEquality().equals(other.weatherCode, _this.weatherCode)&&const DeepCollectionEquality().equals(other.windSpeed, _this.windSpeed)&&const DeepCollectionEquality().equals(other.uvIndex, _this.uvIndex)&&const DeepCollectionEquality().equals(other.isDay, _this.isDay));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as HourlyDto;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.time),const DeepCollectionEquality().hash(_this.temperature),const DeepCollectionEquality().hash(_this.apparentTemperature),const DeepCollectionEquality().hash(_this.precipitationProbability),const DeepCollectionEquality().hash(_this.weatherCode),const DeepCollectionEquality().hash(_this.windSpeed),const DeepCollectionEquality().hash(_this.uvIndex),const DeepCollectionEquality().hash(_this.isDay));
}

@override
String toString() {
  final _this = this as HourlyDto;
  return 'HourlyDto(time: ${_this.time}, temperature: ${_this.temperature}, apparentTemperature: ${_this.apparentTemperature}, precipitationProbability: ${_this.precipitationProbability}, weatherCode: ${_this.weatherCode}, windSpeed: ${_this.windSpeed}, uvIndex: ${_this.uvIndex}, isDay: ${_this.isDay})';
}


}

/// @nodoc
abstract mixin class $HourlyDtoCopyWith<$Res>  {
  factory $HourlyDtoCopyWith(HourlyDto value, $Res Function(HourlyDto) _then) = _$HourlyDtoCopyWithImpl;
@useResult
$Res call({
 List<String?>? time,@JsonKey(name: 'temperature_2m') List<double?>? temperature,@JsonKey(name: 'apparent_temperature') List<double?>? apparentTemperature,@JsonKey(name: 'precipitation_probability') List<int?>? precipitationProbability,@JsonKey(name: 'weather_code') List<int?>? weatherCode,@JsonKey(name: 'wind_speed_10m') List<double?>? windSpeed,@JsonKey(name: 'uv_index') List<double?>? uvIndex,@JsonKey(name: 'is_day') List<int?>? isDay
});




}
/// @nodoc
class _$HourlyDtoCopyWithImpl<$Res>
    implements $HourlyDtoCopyWith<$Res> {
  _$HourlyDtoCopyWithImpl(this._self, this._then);

  final HourlyDto _self;
  final $Res Function(HourlyDto) _then;

/// Create a copy of HourlyDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? time = freezed,Object? temperature = freezed,Object? apparentTemperature = freezed,Object? precipitationProbability = freezed,Object? weatherCode = freezed,Object? windSpeed = freezed,Object? uvIndex = freezed,Object? isDay = freezed,}) {
  return _then(HourlyDto(
time: freezed == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as List<String?>?,temperature: freezed == temperature ? _self.temperature : temperature // ignore: cast_nullable_to_non_nullable
as List<double?>?,apparentTemperature: freezed == apparentTemperature ? _self.apparentTemperature : apparentTemperature // ignore: cast_nullable_to_non_nullable
as List<double?>?,precipitationProbability: freezed == precipitationProbability ? _self.precipitationProbability : precipitationProbability // ignore: cast_nullable_to_non_nullable
as List<int?>?,weatherCode: freezed == weatherCode ? _self.weatherCode : weatherCode // ignore: cast_nullable_to_non_nullable
as List<int?>?,windSpeed: freezed == windSpeed ? _self.windSpeed : windSpeed // ignore: cast_nullable_to_non_nullable
as List<double?>?,uvIndex: freezed == uvIndex ? _self.uvIndex : uvIndex // ignore: cast_nullable_to_non_nullable
as List<double?>?,isDay: freezed == isDay ? _self.isDay : isDay // ignore: cast_nullable_to_non_nullable
as List<int?>?,
  ));
}

}


/// Adds pattern-matching-related methods to [HourlyDto].
extension HourlyDtoPatterns on HourlyDto {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HourlyDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HourlyDto() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HourlyDto value)  $default,){
final _that = this;
switch (_that) {
case _HourlyDto():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HourlyDto value)?  $default,){
final _that = this;
switch (_that) {
case _HourlyDto() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<String?>? time, @JsonKey(name: 'temperature_2m')  List<double?>? temperature, @JsonKey(name: 'apparent_temperature')  List<double?>? apparentTemperature, @JsonKey(name: 'precipitation_probability')  List<int?>? precipitationProbability, @JsonKey(name: 'weather_code')  List<int?>? weatherCode, @JsonKey(name: 'wind_speed_10m')  List<double?>? windSpeed, @JsonKey(name: 'uv_index')  List<double?>? uvIndex, @JsonKey(name: 'is_day')  List<int?>? isDay)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HourlyDto() when $default != null:
return $default(_that.time,_that.temperature,_that.apparentTemperature,_that.precipitationProbability,_that.weatherCode,_that.windSpeed,_that.uvIndex,_that.isDay);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<String?>? time, @JsonKey(name: 'temperature_2m')  List<double?>? temperature, @JsonKey(name: 'apparent_temperature')  List<double?>? apparentTemperature, @JsonKey(name: 'precipitation_probability')  List<int?>? precipitationProbability, @JsonKey(name: 'weather_code')  List<int?>? weatherCode, @JsonKey(name: 'wind_speed_10m')  List<double?>? windSpeed, @JsonKey(name: 'uv_index')  List<double?>? uvIndex, @JsonKey(name: 'is_day')  List<int?>? isDay)  $default,) {final _that = this;
switch (_that) {
case _HourlyDto():
return $default(_that.time,_that.temperature,_that.apparentTemperature,_that.precipitationProbability,_that.weatherCode,_that.windSpeed,_that.uvIndex,_that.isDay);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<String?>? time, @JsonKey(name: 'temperature_2m')  List<double?>? temperature, @JsonKey(name: 'apparent_temperature')  List<double?>? apparentTemperature, @JsonKey(name: 'precipitation_probability')  List<int?>? precipitationProbability, @JsonKey(name: 'weather_code')  List<int?>? weatherCode, @JsonKey(name: 'wind_speed_10m')  List<double?>? windSpeed, @JsonKey(name: 'uv_index')  List<double?>? uvIndex, @JsonKey(name: 'is_day')  List<int?>? isDay)?  $default,) {final _that = this;
switch (_that) {
case _HourlyDto() when $default != null:
return $default(_that.time,_that.temperature,_that.apparentTemperature,_that.precipitationProbability,_that.weatherCode,_that.windSpeed,_that.uvIndex,_that.isDay);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _HourlyDto implements HourlyDto {
  const _HourlyDto({ List<String?>? time, @JsonKey(name: 'temperature_2m')  List<double?>? temperature, @JsonKey(name: 'apparent_temperature')  List<double?>? apparentTemperature, @JsonKey(name: 'precipitation_probability')  List<int?>? precipitationProbability, @JsonKey(name: 'weather_code')  List<int?>? weatherCode, @JsonKey(name: 'wind_speed_10m')  List<double?>? windSpeed, @JsonKey(name: 'uv_index')  List<double?>? uvIndex, @JsonKey(name: 'is_day')  List<int?>? isDay}): _time = time,_temperature = temperature,_apparentTemperature = apparentTemperature,_precipitationProbability = precipitationProbability,_weatherCode = weatherCode,_windSpeed = windSpeed,_uvIndex = uvIndex,_isDay = isDay;
  factory _HourlyDto.fromJson(Map<String, dynamic> json) => _$HourlyDtoFromJson(json);

 final  List<String?>? _time;
@override List<String?>? get time {
  final value = _time;
  if (value == null) return null;
  if (_time is EqualUnmodifiableListView) return _time;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<double?>? _temperature;
@override@JsonKey(name: 'temperature_2m') List<double?>? get temperature {
  final value = _temperature;
  if (value == null) return null;
  if (_temperature is EqualUnmodifiableListView) return _temperature;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<double?>? _apparentTemperature;
@override@JsonKey(name: 'apparent_temperature') List<double?>? get apparentTemperature {
  final value = _apparentTemperature;
  if (value == null) return null;
  if (_apparentTemperature is EqualUnmodifiableListView) return _apparentTemperature;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<int?>? _precipitationProbability;
@override@JsonKey(name: 'precipitation_probability') List<int?>? get precipitationProbability {
  final value = _precipitationProbability;
  if (value == null) return null;
  if (_precipitationProbability is EqualUnmodifiableListView) return _precipitationProbability;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<int?>? _weatherCode;
@override@JsonKey(name: 'weather_code') List<int?>? get weatherCode {
  final value = _weatherCode;
  if (value == null) return null;
  if (_weatherCode is EqualUnmodifiableListView) return _weatherCode;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<double?>? _windSpeed;
@override@JsonKey(name: 'wind_speed_10m') List<double?>? get windSpeed {
  final value = _windSpeed;
  if (value == null) return null;
  if (_windSpeed is EqualUnmodifiableListView) return _windSpeed;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<double?>? _uvIndex;
@override@JsonKey(name: 'uv_index') List<double?>? get uvIndex {
  final value = _uvIndex;
  if (value == null) return null;
  if (_uvIndex is EqualUnmodifiableListView) return _uvIndex;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<int?>? _isDay;
@override@JsonKey(name: 'is_day') List<int?>? get isDay {
  final value = _isDay;
  if (value == null) return null;
  if (_isDay is EqualUnmodifiableListView) return _isDay;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of HourlyDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HourlyDtoCopyWith<_HourlyDto> get copyWith => __$HourlyDtoCopyWithImpl<_HourlyDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HourlyDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HourlyDto&&const DeepCollectionEquality().equals(other.time, _time)&&const DeepCollectionEquality().equals(other.temperature, _temperature)&&const DeepCollectionEquality().equals(other.apparentTemperature, _apparentTemperature)&&const DeepCollectionEquality().equals(other.precipitationProbability, _precipitationProbability)&&const DeepCollectionEquality().equals(other.weatherCode, _weatherCode)&&const DeepCollectionEquality().equals(other.windSpeed, _windSpeed)&&const DeepCollectionEquality().equals(other.uvIndex, _uvIndex)&&const DeepCollectionEquality().equals(other.isDay, _isDay));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_time),const DeepCollectionEquality().hash(_temperature),const DeepCollectionEquality().hash(_apparentTemperature),const DeepCollectionEquality().hash(_precipitationProbability),const DeepCollectionEquality().hash(_weatherCode),const DeepCollectionEquality().hash(_windSpeed),const DeepCollectionEquality().hash(_uvIndex),const DeepCollectionEquality().hash(_isDay));
}

@override
String toString() {
    return 'HourlyDto(time: $time, temperature: $temperature, apparentTemperature: $apparentTemperature, precipitationProbability: $precipitationProbability, weatherCode: $weatherCode, windSpeed: $windSpeed, uvIndex: $uvIndex, isDay: $isDay)';
}


}

/// @nodoc
abstract mixin class _$HourlyDtoCopyWith<$Res> implements $HourlyDtoCopyWith<$Res> {
  factory _$HourlyDtoCopyWith(_HourlyDto value, $Res Function(_HourlyDto) _then) = __$HourlyDtoCopyWithImpl;
@override @useResult
$Res call({
 List<String?>? time,@JsonKey(name: 'temperature_2m') List<double?>? temperature,@JsonKey(name: 'apparent_temperature') List<double?>? apparentTemperature,@JsonKey(name: 'precipitation_probability') List<int?>? precipitationProbability,@JsonKey(name: 'weather_code') List<int?>? weatherCode,@JsonKey(name: 'wind_speed_10m') List<double?>? windSpeed,@JsonKey(name: 'uv_index') List<double?>? uvIndex,@JsonKey(name: 'is_day') List<int?>? isDay
});




}
/// @nodoc
class __$HourlyDtoCopyWithImpl<$Res>
    implements _$HourlyDtoCopyWith<$Res> {
  __$HourlyDtoCopyWithImpl(this._self, this._then);

  final _HourlyDto _self;
  final $Res Function(_HourlyDto) _then;

/// Create a copy of HourlyDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? time = freezed,Object? temperature = freezed,Object? apparentTemperature = freezed,Object? precipitationProbability = freezed,Object? weatherCode = freezed,Object? windSpeed = freezed,Object? uvIndex = freezed,Object? isDay = freezed,}) {
  return _then(_HourlyDto(
time: freezed == time ? _self._time : time // ignore: cast_nullable_to_non_nullable
as List<String?>?,temperature: freezed == temperature ? _self._temperature : temperature // ignore: cast_nullable_to_non_nullable
as List<double?>?,apparentTemperature: freezed == apparentTemperature ? _self._apparentTemperature : apparentTemperature // ignore: cast_nullable_to_non_nullable
as List<double?>?,precipitationProbability: freezed == precipitationProbability ? _self._precipitationProbability : precipitationProbability // ignore: cast_nullable_to_non_nullable
as List<int?>?,weatherCode: freezed == weatherCode ? _self._weatherCode : weatherCode // ignore: cast_nullable_to_non_nullable
as List<int?>?,windSpeed: freezed == windSpeed ? _self._windSpeed : windSpeed // ignore: cast_nullable_to_non_nullable
as List<double?>?,uvIndex: freezed == uvIndex ? _self._uvIndex : uvIndex // ignore: cast_nullable_to_non_nullable
as List<double?>?,isDay: freezed == isDay ? _self._isDay : isDay // ignore: cast_nullable_to_non_nullable
as List<int?>?,
  ));
}


}


/// @nodoc
mixin _$DailyDto {

 List<String?>? get time;@JsonKey(name: 'weather_code') List<int?>? get weatherCode;@JsonKey(name: 'temperature_2m_max') List<double?>? get temperatureMax;@JsonKey(name: 'temperature_2m_min') List<double?>? get temperatureMin;@JsonKey(name: 'precipitation_probability_max') List<int?>? get precipitationProbabilityMax; List<String?>? get sunrise; List<String?>? get sunset;@JsonKey(name: 'uv_index_max') List<double?>? get uvIndexMax;@JsonKey(name: 'wind_speed_10m_max') List<double?>? get windSpeedMax;
/// Create a copy of DailyDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DailyDtoCopyWith<DailyDto> get copyWith => _$DailyDtoCopyWithImpl<DailyDto>(this as DailyDto, _$identity);

  /// Serializes this DailyDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DailyDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DailyDto&&const DeepCollectionEquality().equals(other.time, _this.time)&&const DeepCollectionEquality().equals(other.weatherCode, _this.weatherCode)&&const DeepCollectionEquality().equals(other.temperatureMax, _this.temperatureMax)&&const DeepCollectionEquality().equals(other.temperatureMin, _this.temperatureMin)&&const DeepCollectionEquality().equals(other.precipitationProbabilityMax, _this.precipitationProbabilityMax)&&const DeepCollectionEquality().equals(other.sunrise, _this.sunrise)&&const DeepCollectionEquality().equals(other.sunset, _this.sunset)&&const DeepCollectionEquality().equals(other.uvIndexMax, _this.uvIndexMax)&&const DeepCollectionEquality().equals(other.windSpeedMax, _this.windSpeedMax));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DailyDto;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.time),const DeepCollectionEquality().hash(_this.weatherCode),const DeepCollectionEquality().hash(_this.temperatureMax),const DeepCollectionEquality().hash(_this.temperatureMin),const DeepCollectionEquality().hash(_this.precipitationProbabilityMax),const DeepCollectionEquality().hash(_this.sunrise),const DeepCollectionEquality().hash(_this.sunset),const DeepCollectionEquality().hash(_this.uvIndexMax),const DeepCollectionEquality().hash(_this.windSpeedMax));
}

@override
String toString() {
  final _this = this as DailyDto;
  return 'DailyDto(time: ${_this.time}, weatherCode: ${_this.weatherCode}, temperatureMax: ${_this.temperatureMax}, temperatureMin: ${_this.temperatureMin}, precipitationProbabilityMax: ${_this.precipitationProbabilityMax}, sunrise: ${_this.sunrise}, sunset: ${_this.sunset}, uvIndexMax: ${_this.uvIndexMax}, windSpeedMax: ${_this.windSpeedMax})';
}


}

/// @nodoc
abstract mixin class $DailyDtoCopyWith<$Res>  {
  factory $DailyDtoCopyWith(DailyDto value, $Res Function(DailyDto) _then) = _$DailyDtoCopyWithImpl;
@useResult
$Res call({
 List<String?>? time,@JsonKey(name: 'weather_code') List<int?>? weatherCode,@JsonKey(name: 'temperature_2m_max') List<double?>? temperatureMax,@JsonKey(name: 'temperature_2m_min') List<double?>? temperatureMin,@JsonKey(name: 'precipitation_probability_max') List<int?>? precipitationProbabilityMax, List<String?>? sunrise, List<String?>? sunset,@JsonKey(name: 'uv_index_max') List<double?>? uvIndexMax,@JsonKey(name: 'wind_speed_10m_max') List<double?>? windSpeedMax
});




}
/// @nodoc
class _$DailyDtoCopyWithImpl<$Res>
    implements $DailyDtoCopyWith<$Res> {
  _$DailyDtoCopyWithImpl(this._self, this._then);

  final DailyDto _self;
  final $Res Function(DailyDto) _then;

/// Create a copy of DailyDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? time = freezed,Object? weatherCode = freezed,Object? temperatureMax = freezed,Object? temperatureMin = freezed,Object? precipitationProbabilityMax = freezed,Object? sunrise = freezed,Object? sunset = freezed,Object? uvIndexMax = freezed,Object? windSpeedMax = freezed,}) {
  return _then(DailyDto(
time: freezed == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as List<String?>?,weatherCode: freezed == weatherCode ? _self.weatherCode : weatherCode // ignore: cast_nullable_to_non_nullable
as List<int?>?,temperatureMax: freezed == temperatureMax ? _self.temperatureMax : temperatureMax // ignore: cast_nullable_to_non_nullable
as List<double?>?,temperatureMin: freezed == temperatureMin ? _self.temperatureMin : temperatureMin // ignore: cast_nullable_to_non_nullable
as List<double?>?,precipitationProbabilityMax: freezed == precipitationProbabilityMax ? _self.precipitationProbabilityMax : precipitationProbabilityMax // ignore: cast_nullable_to_non_nullable
as List<int?>?,sunrise: freezed == sunrise ? _self.sunrise : sunrise // ignore: cast_nullable_to_non_nullable
as List<String?>?,sunset: freezed == sunset ? _self.sunset : sunset // ignore: cast_nullable_to_non_nullable
as List<String?>?,uvIndexMax: freezed == uvIndexMax ? _self.uvIndexMax : uvIndexMax // ignore: cast_nullable_to_non_nullable
as List<double?>?,windSpeedMax: freezed == windSpeedMax ? _self.windSpeedMax : windSpeedMax // ignore: cast_nullable_to_non_nullable
as List<double?>?,
  ));
}

}


/// Adds pattern-matching-related methods to [DailyDto].
extension DailyDtoPatterns on DailyDto {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DailyDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DailyDto() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DailyDto value)  $default,){
final _that = this;
switch (_that) {
case _DailyDto():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DailyDto value)?  $default,){
final _that = this;
switch (_that) {
case _DailyDto() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<String?>? time, @JsonKey(name: 'weather_code')  List<int?>? weatherCode, @JsonKey(name: 'temperature_2m_max')  List<double?>? temperatureMax, @JsonKey(name: 'temperature_2m_min')  List<double?>? temperatureMin, @JsonKey(name: 'precipitation_probability_max')  List<int?>? precipitationProbabilityMax,  List<String?>? sunrise,  List<String?>? sunset, @JsonKey(name: 'uv_index_max')  List<double?>? uvIndexMax, @JsonKey(name: 'wind_speed_10m_max')  List<double?>? windSpeedMax)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DailyDto() when $default != null:
return $default(_that.time,_that.weatherCode,_that.temperatureMax,_that.temperatureMin,_that.precipitationProbabilityMax,_that.sunrise,_that.sunset,_that.uvIndexMax,_that.windSpeedMax);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<String?>? time, @JsonKey(name: 'weather_code')  List<int?>? weatherCode, @JsonKey(name: 'temperature_2m_max')  List<double?>? temperatureMax, @JsonKey(name: 'temperature_2m_min')  List<double?>? temperatureMin, @JsonKey(name: 'precipitation_probability_max')  List<int?>? precipitationProbabilityMax,  List<String?>? sunrise,  List<String?>? sunset, @JsonKey(name: 'uv_index_max')  List<double?>? uvIndexMax, @JsonKey(name: 'wind_speed_10m_max')  List<double?>? windSpeedMax)  $default,) {final _that = this;
switch (_that) {
case _DailyDto():
return $default(_that.time,_that.weatherCode,_that.temperatureMax,_that.temperatureMin,_that.precipitationProbabilityMax,_that.sunrise,_that.sunset,_that.uvIndexMax,_that.windSpeedMax);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<String?>? time, @JsonKey(name: 'weather_code')  List<int?>? weatherCode, @JsonKey(name: 'temperature_2m_max')  List<double?>? temperatureMax, @JsonKey(name: 'temperature_2m_min')  List<double?>? temperatureMin, @JsonKey(name: 'precipitation_probability_max')  List<int?>? precipitationProbabilityMax,  List<String?>? sunrise,  List<String?>? sunset, @JsonKey(name: 'uv_index_max')  List<double?>? uvIndexMax, @JsonKey(name: 'wind_speed_10m_max')  List<double?>? windSpeedMax)?  $default,) {final _that = this;
switch (_that) {
case _DailyDto() when $default != null:
return $default(_that.time,_that.weatherCode,_that.temperatureMax,_that.temperatureMin,_that.precipitationProbabilityMax,_that.sunrise,_that.sunset,_that.uvIndexMax,_that.windSpeedMax);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DailyDto implements DailyDto {
  const _DailyDto({ List<String?>? time, @JsonKey(name: 'weather_code')  List<int?>? weatherCode, @JsonKey(name: 'temperature_2m_max')  List<double?>? temperatureMax, @JsonKey(name: 'temperature_2m_min')  List<double?>? temperatureMin, @JsonKey(name: 'precipitation_probability_max')  List<int?>? precipitationProbabilityMax,  List<String?>? sunrise,  List<String?>? sunset, @JsonKey(name: 'uv_index_max')  List<double?>? uvIndexMax, @JsonKey(name: 'wind_speed_10m_max')  List<double?>? windSpeedMax}): _time = time,_weatherCode = weatherCode,_temperatureMax = temperatureMax,_temperatureMin = temperatureMin,_precipitationProbabilityMax = precipitationProbabilityMax,_sunrise = sunrise,_sunset = sunset,_uvIndexMax = uvIndexMax,_windSpeedMax = windSpeedMax;
  factory _DailyDto.fromJson(Map<String, dynamic> json) => _$DailyDtoFromJson(json);

 final  List<String?>? _time;
@override List<String?>? get time {
  final value = _time;
  if (value == null) return null;
  if (_time is EqualUnmodifiableListView) return _time;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<int?>? _weatherCode;
@override@JsonKey(name: 'weather_code') List<int?>? get weatherCode {
  final value = _weatherCode;
  if (value == null) return null;
  if (_weatherCode is EqualUnmodifiableListView) return _weatherCode;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<double?>? _temperatureMax;
@override@JsonKey(name: 'temperature_2m_max') List<double?>? get temperatureMax {
  final value = _temperatureMax;
  if (value == null) return null;
  if (_temperatureMax is EqualUnmodifiableListView) return _temperatureMax;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<double?>? _temperatureMin;
@override@JsonKey(name: 'temperature_2m_min') List<double?>? get temperatureMin {
  final value = _temperatureMin;
  if (value == null) return null;
  if (_temperatureMin is EqualUnmodifiableListView) return _temperatureMin;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<int?>? _precipitationProbabilityMax;
@override@JsonKey(name: 'precipitation_probability_max') List<int?>? get precipitationProbabilityMax {
  final value = _precipitationProbabilityMax;
  if (value == null) return null;
  if (_precipitationProbabilityMax is EqualUnmodifiableListView) return _precipitationProbabilityMax;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<String?>? _sunrise;
@override List<String?>? get sunrise {
  final value = _sunrise;
  if (value == null) return null;
  if (_sunrise is EqualUnmodifiableListView) return _sunrise;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<String?>? _sunset;
@override List<String?>? get sunset {
  final value = _sunset;
  if (value == null) return null;
  if (_sunset is EqualUnmodifiableListView) return _sunset;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<double?>? _uvIndexMax;
@override@JsonKey(name: 'uv_index_max') List<double?>? get uvIndexMax {
  final value = _uvIndexMax;
  if (value == null) return null;
  if (_uvIndexMax is EqualUnmodifiableListView) return _uvIndexMax;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<double?>? _windSpeedMax;
@override@JsonKey(name: 'wind_speed_10m_max') List<double?>? get windSpeedMax {
  final value = _windSpeedMax;
  if (value == null) return null;
  if (_windSpeedMax is EqualUnmodifiableListView) return _windSpeedMax;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of DailyDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DailyDtoCopyWith<_DailyDto> get copyWith => __$DailyDtoCopyWithImpl<_DailyDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DailyDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DailyDto&&const DeepCollectionEquality().equals(other.time, _time)&&const DeepCollectionEquality().equals(other.weatherCode, _weatherCode)&&const DeepCollectionEquality().equals(other.temperatureMax, _temperatureMax)&&const DeepCollectionEquality().equals(other.temperatureMin, _temperatureMin)&&const DeepCollectionEquality().equals(other.precipitationProbabilityMax, _precipitationProbabilityMax)&&const DeepCollectionEquality().equals(other.sunrise, _sunrise)&&const DeepCollectionEquality().equals(other.sunset, _sunset)&&const DeepCollectionEquality().equals(other.uvIndexMax, _uvIndexMax)&&const DeepCollectionEquality().equals(other.windSpeedMax, _windSpeedMax));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_time),const DeepCollectionEquality().hash(_weatherCode),const DeepCollectionEquality().hash(_temperatureMax),const DeepCollectionEquality().hash(_temperatureMin),const DeepCollectionEquality().hash(_precipitationProbabilityMax),const DeepCollectionEquality().hash(_sunrise),const DeepCollectionEquality().hash(_sunset),const DeepCollectionEquality().hash(_uvIndexMax),const DeepCollectionEquality().hash(_windSpeedMax));
}

@override
String toString() {
    return 'DailyDto(time: $time, weatherCode: $weatherCode, temperatureMax: $temperatureMax, temperatureMin: $temperatureMin, precipitationProbabilityMax: $precipitationProbabilityMax, sunrise: $sunrise, sunset: $sunset, uvIndexMax: $uvIndexMax, windSpeedMax: $windSpeedMax)';
}


}

/// @nodoc
abstract mixin class _$DailyDtoCopyWith<$Res> implements $DailyDtoCopyWith<$Res> {
  factory _$DailyDtoCopyWith(_DailyDto value, $Res Function(_DailyDto) _then) = __$DailyDtoCopyWithImpl;
@override @useResult
$Res call({
 List<String?>? time,@JsonKey(name: 'weather_code') List<int?>? weatherCode,@JsonKey(name: 'temperature_2m_max') List<double?>? temperatureMax,@JsonKey(name: 'temperature_2m_min') List<double?>? temperatureMin,@JsonKey(name: 'precipitation_probability_max') List<int?>? precipitationProbabilityMax, List<String?>? sunrise, List<String?>? sunset,@JsonKey(name: 'uv_index_max') List<double?>? uvIndexMax,@JsonKey(name: 'wind_speed_10m_max') List<double?>? windSpeedMax
});




}
/// @nodoc
class __$DailyDtoCopyWithImpl<$Res>
    implements _$DailyDtoCopyWith<$Res> {
  __$DailyDtoCopyWithImpl(this._self, this._then);

  final _DailyDto _self;
  final $Res Function(_DailyDto) _then;

/// Create a copy of DailyDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? time = freezed,Object? weatherCode = freezed,Object? temperatureMax = freezed,Object? temperatureMin = freezed,Object? precipitationProbabilityMax = freezed,Object? sunrise = freezed,Object? sunset = freezed,Object? uvIndexMax = freezed,Object? windSpeedMax = freezed,}) {
  return _then(_DailyDto(
time: freezed == time ? _self._time : time // ignore: cast_nullable_to_non_nullable
as List<String?>?,weatherCode: freezed == weatherCode ? _self._weatherCode : weatherCode // ignore: cast_nullable_to_non_nullable
as List<int?>?,temperatureMax: freezed == temperatureMax ? _self._temperatureMax : temperatureMax // ignore: cast_nullable_to_non_nullable
as List<double?>?,temperatureMin: freezed == temperatureMin ? _self._temperatureMin : temperatureMin // ignore: cast_nullable_to_non_nullable
as List<double?>?,precipitationProbabilityMax: freezed == precipitationProbabilityMax ? _self._precipitationProbabilityMax : precipitationProbabilityMax // ignore: cast_nullable_to_non_nullable
as List<int?>?,sunrise: freezed == sunrise ? _self._sunrise : sunrise // ignore: cast_nullable_to_non_nullable
as List<String?>?,sunset: freezed == sunset ? _self._sunset : sunset // ignore: cast_nullable_to_non_nullable
as List<String?>?,uvIndexMax: freezed == uvIndexMax ? _self._uvIndexMax : uvIndexMax // ignore: cast_nullable_to_non_nullable
as List<double?>?,windSpeedMax: freezed == windSpeedMax ? _self._windSpeedMax : windSpeedMax // ignore: cast_nullable_to_non_nullable
as List<double?>?,
  ));
}


}

// dart format on
