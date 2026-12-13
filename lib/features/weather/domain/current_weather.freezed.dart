// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'current_weather.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CurrentWeather {

/// Wall-clock time at the location, stored as a UTC-flagged value.
/// Never call `toLocal()` on it or compare it with `DateTime.now()`.
 DateTime get time;/// °C.
 double get temperature;/// °C.
 double get apparentTemperature;@JsonKey(unknownEnumValue: WeatherCondition.unknown) WeatherCondition get condition; bool get isDay;/// km/h.
 double get windSpeed;/// Degrees, 0 = north.
 int get windDirection;/// Relative humidity, %.
 int get humidity;/// mm.
 double get precipitation; double? get uvIndex;
/// Create a copy of CurrentWeather
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CurrentWeatherCopyWith<CurrentWeather> get copyWith => _$CurrentWeatherCopyWithImpl<CurrentWeather>(this as CurrentWeather, _$identity);

  /// Serializes this CurrentWeather to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CurrentWeather;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CurrentWeather&&(identical(other.time, _this.time) || other.time == _this.time)&&(identical(other.temperature, _this.temperature) || other.temperature == _this.temperature)&&(identical(other.apparentTemperature, _this.apparentTemperature) || other.apparentTemperature == _this.apparentTemperature)&&(identical(other.condition, _this.condition) || other.condition == _this.condition)&&(identical(other.isDay, _this.isDay) || other.isDay == _this.isDay)&&(identical(other.windSpeed, _this.windSpeed) || other.windSpeed == _this.windSpeed)&&(identical(other.windDirection, _this.windDirection) || other.windDirection == _this.windDirection)&&(identical(other.humidity, _this.humidity) || other.humidity == _this.humidity)&&(identical(other.precipitation, _this.precipitation) || other.precipitation == _this.precipitation)&&(identical(other.uvIndex, _this.uvIndex) || other.uvIndex == _this.uvIndex));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CurrentWeather;
  return Object.hash(runtimeType,_this.time,_this.temperature,_this.apparentTemperature,_this.condition,_this.isDay,_this.windSpeed,_this.windDirection,_this.humidity,_this.precipitation,_this.uvIndex);
}

@override
String toString() {
  final _this = this as CurrentWeather;
  return 'CurrentWeather(time: ${_this.time}, temperature: ${_this.temperature}, apparentTemperature: ${_this.apparentTemperature}, condition: ${_this.condition}, isDay: ${_this.isDay}, windSpeed: ${_this.windSpeed}, windDirection: ${_this.windDirection}, humidity: ${_this.humidity}, precipitation: ${_this.precipitation}, uvIndex: ${_this.uvIndex})';
}


}

/// @nodoc
abstract mixin class $CurrentWeatherCopyWith<$Res>  {
  factory $CurrentWeatherCopyWith(CurrentWeather value, $Res Function(CurrentWeather) _then) = _$CurrentWeatherCopyWithImpl;
@useResult
$Res call({
 DateTime time, double temperature, double apparentTemperature,@JsonKey(unknownEnumValue: WeatherCondition.unknown) WeatherCondition condition, bool isDay, double windSpeed, int windDirection, int humidity, double precipitation, double? uvIndex
});




}
/// @nodoc
class _$CurrentWeatherCopyWithImpl<$Res>
    implements $CurrentWeatherCopyWith<$Res> {
  _$CurrentWeatherCopyWithImpl(this._self, this._then);

  final CurrentWeather _self;
  final $Res Function(CurrentWeather) _then;

/// Create a copy of CurrentWeather
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? time = null,Object? temperature = null,Object? apparentTemperature = null,Object? condition = null,Object? isDay = null,Object? windSpeed = null,Object? windDirection = null,Object? humidity = null,Object? precipitation = null,Object? uvIndex = freezed,}) {
  return _then(CurrentWeather(
time: null == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as DateTime,temperature: null == temperature ? _self.temperature : temperature // ignore: cast_nullable_to_non_nullable
as double,apparentTemperature: null == apparentTemperature ? _self.apparentTemperature : apparentTemperature // ignore: cast_nullable_to_non_nullable
as double,condition: null == condition ? _self.condition : condition // ignore: cast_nullable_to_non_nullable
as WeatherCondition,isDay: null == isDay ? _self.isDay : isDay // ignore: cast_nullable_to_non_nullable
as bool,windSpeed: null == windSpeed ? _self.windSpeed : windSpeed // ignore: cast_nullable_to_non_nullable
as double,windDirection: null == windDirection ? _self.windDirection : windDirection // ignore: cast_nullable_to_non_nullable
as int,humidity: null == humidity ? _self.humidity : humidity // ignore: cast_nullable_to_non_nullable
as int,precipitation: null == precipitation ? _self.precipitation : precipitation // ignore: cast_nullable_to_non_nullable
as double,uvIndex: freezed == uvIndex ? _self.uvIndex : uvIndex // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [CurrentWeather].
extension CurrentWeatherPatterns on CurrentWeather {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CurrentWeather value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CurrentWeather() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CurrentWeather value)  $default,){
final _that = this;
switch (_that) {
case _CurrentWeather():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CurrentWeather value)?  $default,){
final _that = this;
switch (_that) {
case _CurrentWeather() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime time,  double temperature,  double apparentTemperature, @JsonKey(unknownEnumValue: WeatherCondition.unknown)  WeatherCondition condition,  bool isDay,  double windSpeed,  int windDirection,  int humidity,  double precipitation,  double? uvIndex)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CurrentWeather() when $default != null:
return $default(_that.time,_that.temperature,_that.apparentTemperature,_that.condition,_that.isDay,_that.windSpeed,_that.windDirection,_that.humidity,_that.precipitation,_that.uvIndex);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime time,  double temperature,  double apparentTemperature, @JsonKey(unknownEnumValue: WeatherCondition.unknown)  WeatherCondition condition,  bool isDay,  double windSpeed,  int windDirection,  int humidity,  double precipitation,  double? uvIndex)  $default,) {final _that = this;
switch (_that) {
case _CurrentWeather():
return $default(_that.time,_that.temperature,_that.apparentTemperature,_that.condition,_that.isDay,_that.windSpeed,_that.windDirection,_that.humidity,_that.precipitation,_that.uvIndex);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime time,  double temperature,  double apparentTemperature, @JsonKey(unknownEnumValue: WeatherCondition.unknown)  WeatherCondition condition,  bool isDay,  double windSpeed,  int windDirection,  int humidity,  double precipitation,  double? uvIndex)?  $default,) {final _that = this;
switch (_that) {
case _CurrentWeather() when $default != null:
return $default(_that.time,_that.temperature,_that.apparentTemperature,_that.condition,_that.isDay,_that.windSpeed,_that.windDirection,_that.humidity,_that.precipitation,_that.uvIndex);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CurrentWeather implements CurrentWeather {
  const _CurrentWeather({required this.time, required this.temperature, required this.apparentTemperature, @JsonKey(unknownEnumValue: WeatherCondition.unknown) required this.condition, required this.isDay, required this.windSpeed, required this.windDirection, required this.humidity, required this.precipitation, this.uvIndex});
  factory _CurrentWeather.fromJson(Map<String, dynamic> json) => _$CurrentWeatherFromJson(json);

/// Wall-clock time at the location, stored as a UTC-flagged value.
/// Never call `toLocal()` on it or compare it with `DateTime.now()`.
@override final  DateTime time;
/// °C.
@override final  double temperature;
/// °C.
@override final  double apparentTemperature;
@override@JsonKey(unknownEnumValue: WeatherCondition.unknown) final  WeatherCondition condition;
@override final  bool isDay;
/// km/h.
@override final  double windSpeed;
/// Degrees, 0 = north.
@override final  int windDirection;
/// Relative humidity, %.
@override final  int humidity;
/// mm.
@override final  double precipitation;
@override final  double? uvIndex;

/// Create a copy of CurrentWeather
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CurrentWeatherCopyWith<_CurrentWeather> get copyWith => __$CurrentWeatherCopyWithImpl<_CurrentWeather>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CurrentWeatherToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CurrentWeather&&(identical(other.time, time) || other.time == time)&&(identical(other.temperature, temperature) || other.temperature == temperature)&&(identical(other.apparentTemperature, apparentTemperature) || other.apparentTemperature == apparentTemperature)&&(identical(other.condition, condition) || other.condition == condition)&&(identical(other.isDay, isDay) || other.isDay == isDay)&&(identical(other.windSpeed, windSpeed) || other.windSpeed == windSpeed)&&(identical(other.windDirection, windDirection) || other.windDirection == windDirection)&&(identical(other.humidity, humidity) || other.humidity == humidity)&&(identical(other.precipitation, precipitation) || other.precipitation == precipitation)&&(identical(other.uvIndex, uvIndex) || other.uvIndex == uvIndex));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,time,temperature,apparentTemperature,condition,isDay,windSpeed,windDirection,humidity,precipitation,uvIndex);
}

@override
String toString() {
    return 'CurrentWeather(time: $time, temperature: $temperature, apparentTemperature: $apparentTemperature, condition: $condition, isDay: $isDay, windSpeed: $windSpeed, windDirection: $windDirection, humidity: $humidity, precipitation: $precipitation, uvIndex: $uvIndex)';
}


}

/// @nodoc
abstract mixin class _$CurrentWeatherCopyWith<$Res> implements $CurrentWeatherCopyWith<$Res> {
  factory _$CurrentWeatherCopyWith(_CurrentWeather value, $Res Function(_CurrentWeather) _then) = __$CurrentWeatherCopyWithImpl;
@override @useResult
$Res call({
 DateTime time, double temperature, double apparentTemperature,@JsonKey(unknownEnumValue: WeatherCondition.unknown) WeatherCondition condition, bool isDay, double windSpeed, int windDirection, int humidity, double precipitation, double? uvIndex
});




}
/// @nodoc
class __$CurrentWeatherCopyWithImpl<$Res>
    implements _$CurrentWeatherCopyWith<$Res> {
  __$CurrentWeatherCopyWithImpl(this._self, this._then);

  final _CurrentWeather _self;
  final $Res Function(_CurrentWeather) _then;

/// Create a copy of CurrentWeather
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? time = null,Object? temperature = null,Object? apparentTemperature = null,Object? condition = null,Object? isDay = null,Object? windSpeed = null,Object? windDirection = null,Object? humidity = null,Object? precipitation = null,Object? uvIndex = freezed,}) {
  return _then(_CurrentWeather(
time: null == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as DateTime,temperature: null == temperature ? _self.temperature : temperature // ignore: cast_nullable_to_non_nullable
as double,apparentTemperature: null == apparentTemperature ? _self.apparentTemperature : apparentTemperature // ignore: cast_nullable_to_non_nullable
as double,condition: null == condition ? _self.condition : condition // ignore: cast_nullable_to_non_nullable
as WeatherCondition,isDay: null == isDay ? _self.isDay : isDay // ignore: cast_nullable_to_non_nullable
as bool,windSpeed: null == windSpeed ? _self.windSpeed : windSpeed // ignore: cast_nullable_to_non_nullable
as double,windDirection: null == windDirection ? _self.windDirection : windDirection // ignore: cast_nullable_to_non_nullable
as int,humidity: null == humidity ? _self.humidity : humidity // ignore: cast_nullable_to_non_nullable
as int,precipitation: null == precipitation ? _self.precipitation : precipitation // ignore: cast_nullable_to_non_nullable
as double,uvIndex: freezed == uvIndex ? _self.uvIndex : uvIndex // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

// dart format on
