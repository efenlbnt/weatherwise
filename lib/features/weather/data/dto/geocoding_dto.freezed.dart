// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'geocoding_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GeocodingResponseDto {

/// Open-Meteo omits `results` entirely when nothing matches.
 List<GeocodingResultDto> get results;
/// Create a copy of GeocodingResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GeocodingResponseDtoCopyWith<GeocodingResponseDto> get copyWith => _$GeocodingResponseDtoCopyWithImpl<GeocodingResponseDto>(this as GeocodingResponseDto, _$identity);

  /// Serializes this GeocodingResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GeocodingResponseDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GeocodingResponseDto&&const DeepCollectionEquality().equals(other.results, _this.results));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GeocodingResponseDto;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.results));
}

@override
String toString() {
  final _this = this as GeocodingResponseDto;
  return 'GeocodingResponseDto(results: ${_this.results})';
}


}

/// @nodoc
abstract mixin class $GeocodingResponseDtoCopyWith<$Res>  {
  factory $GeocodingResponseDtoCopyWith(GeocodingResponseDto value, $Res Function(GeocodingResponseDto) _then) = _$GeocodingResponseDtoCopyWithImpl;
@useResult
$Res call({
 List<GeocodingResultDto> results
});




}
/// @nodoc
class _$GeocodingResponseDtoCopyWithImpl<$Res>
    implements $GeocodingResponseDtoCopyWith<$Res> {
  _$GeocodingResponseDtoCopyWithImpl(this._self, this._then);

  final GeocodingResponseDto _self;
  final $Res Function(GeocodingResponseDto) _then;

/// Create a copy of GeocodingResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? results = null,}) {
  return _then(GeocodingResponseDto(
results: null == results ? _self.results : results // ignore: cast_nullable_to_non_nullable
as List<GeocodingResultDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [GeocodingResponseDto].
extension GeocodingResponseDtoPatterns on GeocodingResponseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GeocodingResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GeocodingResponseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GeocodingResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _GeocodingResponseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GeocodingResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _GeocodingResponseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<GeocodingResultDto> results)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GeocodingResponseDto() when $default != null:
return $default(_that.results);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<GeocodingResultDto> results)  $default,) {final _that = this;
switch (_that) {
case _GeocodingResponseDto():
return $default(_that.results);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<GeocodingResultDto> results)?  $default,) {final _that = this;
switch (_that) {
case _GeocodingResponseDto() when $default != null:
return $default(_that.results);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GeocodingResponseDto implements GeocodingResponseDto {
  const _GeocodingResponseDto({ List<GeocodingResultDto> results = const <GeocodingResultDto>[]}): _results = results;
  factory _GeocodingResponseDto.fromJson(Map<String, dynamic> json) => _$GeocodingResponseDtoFromJson(json);

/// Open-Meteo omits `results` entirely when nothing matches.
 final  List<GeocodingResultDto> _results;
/// Open-Meteo omits `results` entirely when nothing matches.
@override@JsonKey() List<GeocodingResultDto> get results {
  if (_results is EqualUnmodifiableListView) return _results;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_results);
}


/// Create a copy of GeocodingResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GeocodingResponseDtoCopyWith<_GeocodingResponseDto> get copyWith => __$GeocodingResponseDtoCopyWithImpl<_GeocodingResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GeocodingResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GeocodingResponseDto&&const DeepCollectionEquality().equals(other.results, _results));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_results));
}

@override
String toString() {
    return 'GeocodingResponseDto(results: $results)';
}


}

/// @nodoc
abstract mixin class _$GeocodingResponseDtoCopyWith<$Res> implements $GeocodingResponseDtoCopyWith<$Res> {
  factory _$GeocodingResponseDtoCopyWith(_GeocodingResponseDto value, $Res Function(_GeocodingResponseDto) _then) = __$GeocodingResponseDtoCopyWithImpl;
@override @useResult
$Res call({
 List<GeocodingResultDto> results
});




}
/// @nodoc
class __$GeocodingResponseDtoCopyWithImpl<$Res>
    implements _$GeocodingResponseDtoCopyWith<$Res> {
  __$GeocodingResponseDtoCopyWithImpl(this._self, this._then);

  final _GeocodingResponseDto _self;
  final $Res Function(_GeocodingResponseDto) _then;

/// Create a copy of GeocodingResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? results = null,}) {
  return _then(_GeocodingResponseDto(
results: null == results ? _self._results : results // ignore: cast_nullable_to_non_nullable
as List<GeocodingResultDto>,
  ));
}


}


/// @nodoc
mixin _$GeocodingResultDto {

 int? get id; String? get name; double? get latitude; double? get longitude; String? get country; String? get admin1; String? get timezone;
/// Create a copy of GeocodingResultDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GeocodingResultDtoCopyWith<GeocodingResultDto> get copyWith => _$GeocodingResultDtoCopyWithImpl<GeocodingResultDto>(this as GeocodingResultDto, _$identity);

  /// Serializes this GeocodingResultDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GeocodingResultDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GeocodingResultDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.latitude, _this.latitude) || other.latitude == _this.latitude)&&(identical(other.longitude, _this.longitude) || other.longitude == _this.longitude)&&(identical(other.country, _this.country) || other.country == _this.country)&&(identical(other.admin1, _this.admin1) || other.admin1 == _this.admin1)&&(identical(other.timezone, _this.timezone) || other.timezone == _this.timezone));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GeocodingResultDto;
  return Object.hash(runtimeType,_this.id,_this.name,_this.latitude,_this.longitude,_this.country,_this.admin1,_this.timezone);
}

@override
String toString() {
  final _this = this as GeocodingResultDto;
  return 'GeocodingResultDto(id: ${_this.id}, name: ${_this.name}, latitude: ${_this.latitude}, longitude: ${_this.longitude}, country: ${_this.country}, admin1: ${_this.admin1}, timezone: ${_this.timezone})';
}


}

/// @nodoc
abstract mixin class $GeocodingResultDtoCopyWith<$Res>  {
  factory $GeocodingResultDtoCopyWith(GeocodingResultDto value, $Res Function(GeocodingResultDto) _then) = _$GeocodingResultDtoCopyWithImpl;
@useResult
$Res call({
 int? id, String? name, double? latitude, double? longitude, String? country, String? admin1, String? timezone
});




}
/// @nodoc
class _$GeocodingResultDtoCopyWithImpl<$Res>
    implements $GeocodingResultDtoCopyWith<$Res> {
  _$GeocodingResultDtoCopyWithImpl(this._self, this._then);

  final GeocodingResultDto _self;
  final $Res Function(GeocodingResultDto) _then;

/// Create a copy of GeocodingResultDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? name = freezed,Object? latitude = freezed,Object? longitude = freezed,Object? country = freezed,Object? admin1 = freezed,Object? timezone = freezed,}) {
  return _then(GeocodingResultDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,country: freezed == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String?,admin1: freezed == admin1 ? _self.admin1 : admin1 // ignore: cast_nullable_to_non_nullable
as String?,timezone: freezed == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [GeocodingResultDto].
extension GeocodingResultDtoPatterns on GeocodingResultDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GeocodingResultDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GeocodingResultDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GeocodingResultDto value)  $default,){
final _that = this;
switch (_that) {
case _GeocodingResultDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GeocodingResultDto value)?  $default,){
final _that = this;
switch (_that) {
case _GeocodingResultDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? id,  String? name,  double? latitude,  double? longitude,  String? country,  String? admin1,  String? timezone)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GeocodingResultDto() when $default != null:
return $default(_that.id,_that.name,_that.latitude,_that.longitude,_that.country,_that.admin1,_that.timezone);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? id,  String? name,  double? latitude,  double? longitude,  String? country,  String? admin1,  String? timezone)  $default,) {final _that = this;
switch (_that) {
case _GeocodingResultDto():
return $default(_that.id,_that.name,_that.latitude,_that.longitude,_that.country,_that.admin1,_that.timezone);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? id,  String? name,  double? latitude,  double? longitude,  String? country,  String? admin1,  String? timezone)?  $default,) {final _that = this;
switch (_that) {
case _GeocodingResultDto() when $default != null:
return $default(_that.id,_that.name,_that.latitude,_that.longitude,_that.country,_that.admin1,_that.timezone);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GeocodingResultDto implements GeocodingResultDto {
  const _GeocodingResultDto({this.id, this.name, this.latitude, this.longitude, this.country, this.admin1, this.timezone});
  factory _GeocodingResultDto.fromJson(Map<String, dynamic> json) => _$GeocodingResultDtoFromJson(json);

@override final  int? id;
@override final  String? name;
@override final  double? latitude;
@override final  double? longitude;
@override final  String? country;
@override final  String? admin1;
@override final  String? timezone;

/// Create a copy of GeocodingResultDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GeocodingResultDtoCopyWith<_GeocodingResultDto> get copyWith => __$GeocodingResultDtoCopyWithImpl<_GeocodingResultDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GeocodingResultDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GeocodingResultDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.country, country) || other.country == country)&&(identical(other.admin1, admin1) || other.admin1 == admin1)&&(identical(other.timezone, timezone) || other.timezone == timezone));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,latitude,longitude,country,admin1,timezone);
}

@override
String toString() {
    return 'GeocodingResultDto(id: $id, name: $name, latitude: $latitude, longitude: $longitude, country: $country, admin1: $admin1, timezone: $timezone)';
}


}

/// @nodoc
abstract mixin class _$GeocodingResultDtoCopyWith<$Res> implements $GeocodingResultDtoCopyWith<$Res> {
  factory _$GeocodingResultDtoCopyWith(_GeocodingResultDto value, $Res Function(_GeocodingResultDto) _then) = __$GeocodingResultDtoCopyWithImpl;
@override @useResult
$Res call({
 int? id, String? name, double? latitude, double? longitude, String? country, String? admin1, String? timezone
});




}
/// @nodoc
class __$GeocodingResultDtoCopyWithImpl<$Res>
    implements _$GeocodingResultDtoCopyWith<$Res> {
  __$GeocodingResultDtoCopyWithImpl(this._self, this._then);

  final _GeocodingResultDto _self;
  final $Res Function(_GeocodingResultDto) _then;

/// Create a copy of GeocodingResultDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? name = freezed,Object? latitude = freezed,Object? longitude = freezed,Object? country = freezed,Object? admin1 = freezed,Object? timezone = freezed,}) {
  return _then(_GeocodingResultDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,country: freezed == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String?,admin1: freezed == admin1 ? _self.admin1 : admin1 // ignore: cast_nullable_to_non_nullable
as String?,timezone: freezed == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
