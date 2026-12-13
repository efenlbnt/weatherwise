// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'daily_forecast.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DailyForecast {

/// Midnight of the day, wall-clock time at the location (UTC-flagged).
 DateTime get date;@JsonKey(unknownEnumValue: WeatherCondition.unknown) WeatherCondition get condition;/// °C.
 double get temperatureMax;/// °C.
 double get temperatureMin;/// %.
 int get precipitationProbabilityMax;/// Wall-clock time at the location, stored as a UTC-flagged value.
/// Never call `toLocal()` on it or compare it with `DateTime.now()`.
 DateTime get sunrise;/// Wall-clock time at the location, stored as a UTC-flagged value.
/// Never call `toLocal()` on it or compare it with `DateTime.now()`.
 DateTime get sunset; double get uvIndexMax;/// km/h.
 double get windSpeedMax;
/// Create a copy of DailyForecast
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DailyForecastCopyWith<DailyForecast> get copyWith => _$DailyForecastCopyWithImpl<DailyForecast>(this as DailyForecast, _$identity);

  /// Serializes this DailyForecast to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DailyForecast;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DailyForecast&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.condition, _this.condition) || other.condition == _this.condition)&&(identical(other.temperatureMax, _this.temperatureMax) || other.temperatureMax == _this.temperatureMax)&&(identical(other.temperatureMin, _this.temperatureMin) || other.temperatureMin == _this.temperatureMin)&&(identical(other.precipitationProbabilityMax, _this.precipitationProbabilityMax) || other.precipitationProbabilityMax == _this.precipitationProbabilityMax)&&(identical(other.sunrise, _this.sunrise) || other.sunrise == _this.sunrise)&&(identical(other.sunset, _this.sunset) || other.sunset == _this.sunset)&&(identical(other.uvIndexMax, _this.uvIndexMax) || other.uvIndexMax == _this.uvIndexMax)&&(identical(other.windSpeedMax, _this.windSpeedMax) || other.windSpeedMax == _this.windSpeedMax));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DailyForecast;
  return Object.hash(runtimeType,_this.date,_this.condition,_this.temperatureMax,_this.temperatureMin,_this.precipitationProbabilityMax,_this.sunrise,_this.sunset,_this.uvIndexMax,_this.windSpeedMax);
}

@override
String toString() {
  final _this = this as DailyForecast;
  return 'DailyForecast(date: ${_this.date}, condition: ${_this.condition}, temperatureMax: ${_this.temperatureMax}, temperatureMin: ${_this.temperatureMin}, precipitationProbabilityMax: ${_this.precipitationProbabilityMax}, sunrise: ${_this.sunrise}, sunset: ${_this.sunset}, uvIndexMax: ${_this.uvIndexMax}, windSpeedMax: ${_this.windSpeedMax})';
}


}

/// @nodoc
abstract mixin class $DailyForecastCopyWith<$Res>  {
  factory $DailyForecastCopyWith(DailyForecast value, $Res Function(DailyForecast) _then) = _$DailyForecastCopyWithImpl;
@useResult
$Res call({
 DateTime date,@JsonKey(unknownEnumValue: WeatherCondition.unknown) WeatherCondition condition, double temperatureMax, double temperatureMin, int precipitationProbabilityMax, DateTime sunrise, DateTime sunset, double uvIndexMax, double windSpeedMax
});




}
/// @nodoc
class _$DailyForecastCopyWithImpl<$Res>
    implements $DailyForecastCopyWith<$Res> {
  _$DailyForecastCopyWithImpl(this._self, this._then);

  final DailyForecast _self;
  final $Res Function(DailyForecast) _then;

/// Create a copy of DailyForecast
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = null,Object? condition = null,Object? temperatureMax = null,Object? temperatureMin = null,Object? precipitationProbabilityMax = null,Object? sunrise = null,Object? sunset = null,Object? uvIndexMax = null,Object? windSpeedMax = null,}) {
  return _then(DailyForecast(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,condition: null == condition ? _self.condition : condition // ignore: cast_nullable_to_non_nullable
as WeatherCondition,temperatureMax: null == temperatureMax ? _self.temperatureMax : temperatureMax // ignore: cast_nullable_to_non_nullable
as double,temperatureMin: null == temperatureMin ? _self.temperatureMin : temperatureMin // ignore: cast_nullable_to_non_nullable
as double,precipitationProbabilityMax: null == precipitationProbabilityMax ? _self.precipitationProbabilityMax : precipitationProbabilityMax // ignore: cast_nullable_to_non_nullable
as int,sunrise: null == sunrise ? _self.sunrise : sunrise // ignore: cast_nullable_to_non_nullable
as DateTime,sunset: null == sunset ? _self.sunset : sunset // ignore: cast_nullable_to_non_nullable
as DateTime,uvIndexMax: null == uvIndexMax ? _self.uvIndexMax : uvIndexMax // ignore: cast_nullable_to_non_nullable
as double,windSpeedMax: null == windSpeedMax ? _self.windSpeedMax : windSpeedMax // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [DailyForecast].
extension DailyForecastPatterns on DailyForecast {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DailyForecast value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DailyForecast() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DailyForecast value)  $default,){
final _that = this;
switch (_that) {
case _DailyForecast():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DailyForecast value)?  $default,){
final _that = this;
switch (_that) {
case _DailyForecast() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime date, @JsonKey(unknownEnumValue: WeatherCondition.unknown)  WeatherCondition condition,  double temperatureMax,  double temperatureMin,  int precipitationProbabilityMax,  DateTime sunrise,  DateTime sunset,  double uvIndexMax,  double windSpeedMax)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DailyForecast() when $default != null:
return $default(_that.date,_that.condition,_that.temperatureMax,_that.temperatureMin,_that.precipitationProbabilityMax,_that.sunrise,_that.sunset,_that.uvIndexMax,_that.windSpeedMax);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime date, @JsonKey(unknownEnumValue: WeatherCondition.unknown)  WeatherCondition condition,  double temperatureMax,  double temperatureMin,  int precipitationProbabilityMax,  DateTime sunrise,  DateTime sunset,  double uvIndexMax,  double windSpeedMax)  $default,) {final _that = this;
switch (_that) {
case _DailyForecast():
return $default(_that.date,_that.condition,_that.temperatureMax,_that.temperatureMin,_that.precipitationProbabilityMax,_that.sunrise,_that.sunset,_that.uvIndexMax,_that.windSpeedMax);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime date, @JsonKey(unknownEnumValue: WeatherCondition.unknown)  WeatherCondition condition,  double temperatureMax,  double temperatureMin,  int precipitationProbabilityMax,  DateTime sunrise,  DateTime sunset,  double uvIndexMax,  double windSpeedMax)?  $default,) {final _that = this;
switch (_that) {
case _DailyForecast() when $default != null:
return $default(_that.date,_that.condition,_that.temperatureMax,_that.temperatureMin,_that.precipitationProbabilityMax,_that.sunrise,_that.sunset,_that.uvIndexMax,_that.windSpeedMax);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DailyForecast implements DailyForecast {
  const _DailyForecast({required this.date, @JsonKey(unknownEnumValue: WeatherCondition.unknown) required this.condition, required this.temperatureMax, required this.temperatureMin, required this.precipitationProbabilityMax, required this.sunrise, required this.sunset, required this.uvIndexMax, required this.windSpeedMax});
  factory _DailyForecast.fromJson(Map<String, dynamic> json) => _$DailyForecastFromJson(json);

/// Midnight of the day, wall-clock time at the location (UTC-flagged).
@override final  DateTime date;
@override@JsonKey(unknownEnumValue: WeatherCondition.unknown) final  WeatherCondition condition;
/// °C.
@override final  double temperatureMax;
/// °C.
@override final  double temperatureMin;
/// %.
@override final  int precipitationProbabilityMax;
/// Wall-clock time at the location, stored as a UTC-flagged value.
/// Never call `toLocal()` on it or compare it with `DateTime.now()`.
@override final  DateTime sunrise;
/// Wall-clock time at the location, stored as a UTC-flagged value.
/// Never call `toLocal()` on it or compare it with `DateTime.now()`.
@override final  DateTime sunset;
@override final  double uvIndexMax;
/// km/h.
@override final  double windSpeedMax;

/// Create a copy of DailyForecast
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DailyForecastCopyWith<_DailyForecast> get copyWith => __$DailyForecastCopyWithImpl<_DailyForecast>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DailyForecastToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DailyForecast&&(identical(other.date, date) || other.date == date)&&(identical(other.condition, condition) || other.condition == condition)&&(identical(other.temperatureMax, temperatureMax) || other.temperatureMax == temperatureMax)&&(identical(other.temperatureMin, temperatureMin) || other.temperatureMin == temperatureMin)&&(identical(other.precipitationProbabilityMax, precipitationProbabilityMax) || other.precipitationProbabilityMax == precipitationProbabilityMax)&&(identical(other.sunrise, sunrise) || other.sunrise == sunrise)&&(identical(other.sunset, sunset) || other.sunset == sunset)&&(identical(other.uvIndexMax, uvIndexMax) || other.uvIndexMax == uvIndexMax)&&(identical(other.windSpeedMax, windSpeedMax) || other.windSpeedMax == windSpeedMax));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,date,condition,temperatureMax,temperatureMin,precipitationProbabilityMax,sunrise,sunset,uvIndexMax,windSpeedMax);
}

@override
String toString() {
    return 'DailyForecast(date: $date, condition: $condition, temperatureMax: $temperatureMax, temperatureMin: $temperatureMin, precipitationProbabilityMax: $precipitationProbabilityMax, sunrise: $sunrise, sunset: $sunset, uvIndexMax: $uvIndexMax, windSpeedMax: $windSpeedMax)';
}


}

/// @nodoc
abstract mixin class _$DailyForecastCopyWith<$Res> implements $DailyForecastCopyWith<$Res> {
  factory _$DailyForecastCopyWith(_DailyForecast value, $Res Function(_DailyForecast) _then) = __$DailyForecastCopyWithImpl;
@override @useResult
$Res call({
 DateTime date,@JsonKey(unknownEnumValue: WeatherCondition.unknown) WeatherCondition condition, double temperatureMax, double temperatureMin, int precipitationProbabilityMax, DateTime sunrise, DateTime sunset, double uvIndexMax, double windSpeedMax
});




}
/// @nodoc
class __$DailyForecastCopyWithImpl<$Res>
    implements _$DailyForecastCopyWith<$Res> {
  __$DailyForecastCopyWithImpl(this._self, this._then);

  final _DailyForecast _self;
  final $Res Function(_DailyForecast) _then;

/// Create a copy of DailyForecast
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = null,Object? condition = null,Object? temperatureMax = null,Object? temperatureMin = null,Object? precipitationProbabilityMax = null,Object? sunrise = null,Object? sunset = null,Object? uvIndexMax = null,Object? windSpeedMax = null,}) {
  return _then(_DailyForecast(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,condition: null == condition ? _self.condition : condition // ignore: cast_nullable_to_non_nullable
as WeatherCondition,temperatureMax: null == temperatureMax ? _self.temperatureMax : temperatureMax // ignore: cast_nullable_to_non_nullable
as double,temperatureMin: null == temperatureMin ? _self.temperatureMin : temperatureMin // ignore: cast_nullable_to_non_nullable
as double,precipitationProbabilityMax: null == precipitationProbabilityMax ? _self.precipitationProbabilityMax : precipitationProbabilityMax // ignore: cast_nullable_to_non_nullable
as int,sunrise: null == sunrise ? _self.sunrise : sunrise // ignore: cast_nullable_to_non_nullable
as DateTime,sunset: null == sunset ? _self.sunset : sunset // ignore: cast_nullable_to_non_nullable
as DateTime,uvIndexMax: null == uvIndexMax ? _self.uvIndexMax : uvIndexMax // ignore: cast_nullable_to_non_nullable
as double,windSpeedMax: null == windSpeedMax ? _self.windSpeedMax : windSpeedMax // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
