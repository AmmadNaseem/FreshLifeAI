// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'assessment.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ImageQuality {

 double? get blurScore; double? get brightness; double? get noise; bool get acceptable; List<String> get issues;
/// Create a copy of ImageQuality
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ImageQualityCopyWith<ImageQuality> get copyWith => _$ImageQualityCopyWithImpl<ImageQuality>(this as ImageQuality, _$identity);

  /// Serializes this ImageQuality to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ImageQuality;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ImageQuality&&(identical(other.blurScore, _this.blurScore) || other.blurScore == _this.blurScore)&&(identical(other.brightness, _this.brightness) || other.brightness == _this.brightness)&&(identical(other.noise, _this.noise) || other.noise == _this.noise)&&(identical(other.acceptable, _this.acceptable) || other.acceptable == _this.acceptable)&&const DeepCollectionEquality().equals(other.issues, _this.issues));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ImageQuality;
  return Object.hash(runtimeType,_this.blurScore,_this.brightness,_this.noise,_this.acceptable,const DeepCollectionEquality().hash(_this.issues));
}

@override
String toString() {
  final _this = this as ImageQuality;
  return 'ImageQuality(blurScore: ${_this.blurScore}, brightness: ${_this.brightness}, noise: ${_this.noise}, acceptable: ${_this.acceptable}, issues: ${_this.issues})';
}


}

/// @nodoc
abstract mixin class $ImageQualityCopyWith<$Res>  {
  factory $ImageQualityCopyWith(ImageQuality value, $Res Function(ImageQuality) _then) = _$ImageQualityCopyWithImpl;
@useResult
$Res call({
 double? blurScore, double? brightness, double? noise, bool acceptable, List<String> issues
});




}
/// @nodoc
class _$ImageQualityCopyWithImpl<$Res>
    implements $ImageQualityCopyWith<$Res> {
  _$ImageQualityCopyWithImpl(this._self, this._then);

  final ImageQuality _self;
  final $Res Function(ImageQuality) _then;

/// Create a copy of ImageQuality
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? blurScore = freezed,Object? brightness = freezed,Object? noise = freezed,Object? acceptable = null,Object? issues = null,}) {
  return _then(ImageQuality(
blurScore: freezed == blurScore ? _self.blurScore : blurScore // ignore: cast_nullable_to_non_nullable
as double?,brightness: freezed == brightness ? _self.brightness : brightness // ignore: cast_nullable_to_non_nullable
as double?,noise: freezed == noise ? _self.noise : noise // ignore: cast_nullable_to_non_nullable
as double?,acceptable: null == acceptable ? _self.acceptable : acceptable // ignore: cast_nullable_to_non_nullable
as bool,issues: null == issues ? _self.issues : issues // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [ImageQuality].
extension ImageQualityPatterns on ImageQuality {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ImageQuality value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ImageQuality() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ImageQuality value)  $default,){
final _that = this;
switch (_that) {
case _ImageQuality():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ImageQuality value)?  $default,){
final _that = this;
switch (_that) {
case _ImageQuality() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double? blurScore,  double? brightness,  double? noise,  bool acceptable,  List<String> issues)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ImageQuality() when $default != null:
return $default(_that.blurScore,_that.brightness,_that.noise,_that.acceptable,_that.issues);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double? blurScore,  double? brightness,  double? noise,  bool acceptable,  List<String> issues)  $default,) {final _that = this;
switch (_that) {
case _ImageQuality():
return $default(_that.blurScore,_that.brightness,_that.noise,_that.acceptable,_that.issues);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double? blurScore,  double? brightness,  double? noise,  bool acceptable,  List<String> issues)?  $default,) {final _that = this;
switch (_that) {
case _ImageQuality() when $default != null:
return $default(_that.blurScore,_that.brightness,_that.noise,_that.acceptable,_that.issues);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ImageQuality implements ImageQuality {
  const _ImageQuality({this.blurScore, this.brightness, this.noise, this.acceptable = false,  List<String> issues = const <String>[]}): _issues = issues;
  factory _ImageQuality.fromJson(Map<String, dynamic> json) => _$ImageQualityFromJson(json);

@override final  double? blurScore;
@override final  double? brightness;
@override final  double? noise;
@override@JsonKey() final  bool acceptable;
 final  List<String> _issues;
@override@JsonKey() List<String> get issues {
  if (_issues is EqualUnmodifiableListView) return _issues;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_issues);
}


/// Create a copy of ImageQuality
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ImageQualityCopyWith<_ImageQuality> get copyWith => __$ImageQualityCopyWithImpl<_ImageQuality>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ImageQualityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ImageQuality&&(identical(other.blurScore, blurScore) || other.blurScore == blurScore)&&(identical(other.brightness, brightness) || other.brightness == brightness)&&(identical(other.noise, noise) || other.noise == noise)&&(identical(other.acceptable, acceptable) || other.acceptable == acceptable)&&const DeepCollectionEquality().equals(other.issues, _issues));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,blurScore,brightness,noise,acceptable,const DeepCollectionEquality().hash(_issues));
}

@override
String toString() {
    return 'ImageQuality(blurScore: $blurScore, brightness: $brightness, noise: $noise, acceptable: $acceptable, issues: $issues)';
}


}

/// @nodoc
abstract mixin class _$ImageQualityCopyWith<$Res> implements $ImageQualityCopyWith<$Res> {
  factory _$ImageQualityCopyWith(_ImageQuality value, $Res Function(_ImageQuality) _then) = __$ImageQualityCopyWithImpl;
@override @useResult
$Res call({
 double? blurScore, double? brightness, double? noise, bool acceptable, List<String> issues
});




}
/// @nodoc
class __$ImageQualityCopyWithImpl<$Res>
    implements _$ImageQualityCopyWith<$Res> {
  __$ImageQualityCopyWithImpl(this._self, this._then);

  final _ImageQuality _self;
  final $Res Function(_ImageQuality) _then;

/// Create a copy of ImageQuality
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? blurScore = freezed,Object? brightness = freezed,Object? noise = freezed,Object? acceptable = null,Object? issues = null,}) {
  return _then(_ImageQuality(
blurScore: freezed == blurScore ? _self.blurScore : blurScore // ignore: cast_nullable_to_non_nullable
as double?,brightness: freezed == brightness ? _self.brightness : brightness // ignore: cast_nullable_to_non_nullable
as double?,noise: freezed == noise ? _self.noise : noise // ignore: cast_nullable_to_non_nullable
as double?,acceptable: null == acceptable ? _self.acceptable : acceptable // ignore: cast_nullable_to_non_nullable
as bool,issues: null == issues ? _self._issues : issues // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}


/// @nodoc
mixin _$AnalysisPlan {

 bool get denoise; bool get enhanceContrast; String get reason; String get provider;
/// Create a copy of AnalysisPlan
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AnalysisPlanCopyWith<AnalysisPlan> get copyWith => _$AnalysisPlanCopyWithImpl<AnalysisPlan>(this as AnalysisPlan, _$identity);

  /// Serializes this AnalysisPlan to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AnalysisPlan;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AnalysisPlan&&(identical(other.denoise, _this.denoise) || other.denoise == _this.denoise)&&(identical(other.enhanceContrast, _this.enhanceContrast) || other.enhanceContrast == _this.enhanceContrast)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.provider, _this.provider) || other.provider == _this.provider));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AnalysisPlan;
  return Object.hash(runtimeType,_this.denoise,_this.enhanceContrast,_this.reason,_this.provider);
}

@override
String toString() {
  final _this = this as AnalysisPlan;
  return 'AnalysisPlan(denoise: ${_this.denoise}, enhanceContrast: ${_this.enhanceContrast}, reason: ${_this.reason}, provider: ${_this.provider})';
}


}

/// @nodoc
abstract mixin class $AnalysisPlanCopyWith<$Res>  {
  factory $AnalysisPlanCopyWith(AnalysisPlan value, $Res Function(AnalysisPlan) _then) = _$AnalysisPlanCopyWithImpl;
@useResult
$Res call({
 bool denoise, bool enhanceContrast, String reason, String provider
});




}
/// @nodoc
class _$AnalysisPlanCopyWithImpl<$Res>
    implements $AnalysisPlanCopyWith<$Res> {
  _$AnalysisPlanCopyWithImpl(this._self, this._then);

  final AnalysisPlan _self;
  final $Res Function(AnalysisPlan) _then;

/// Create a copy of AnalysisPlan
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? denoise = null,Object? enhanceContrast = null,Object? reason = null,Object? provider = null,}) {
  return _then(AnalysisPlan(
denoise: null == denoise ? _self.denoise : denoise // ignore: cast_nullable_to_non_nullable
as bool,enhanceContrast: null == enhanceContrast ? _self.enhanceContrast : enhanceContrast // ignore: cast_nullable_to_non_nullable
as bool,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,provider: null == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [AnalysisPlan].
extension AnalysisPlanPatterns on AnalysisPlan {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AnalysisPlan value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AnalysisPlan() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AnalysisPlan value)  $default,){
final _that = this;
switch (_that) {
case _AnalysisPlan():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AnalysisPlan value)?  $default,){
final _that = this;
switch (_that) {
case _AnalysisPlan() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool denoise,  bool enhanceContrast,  String reason,  String provider)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AnalysisPlan() when $default != null:
return $default(_that.denoise,_that.enhanceContrast,_that.reason,_that.provider);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool denoise,  bool enhanceContrast,  String reason,  String provider)  $default,) {final _that = this;
switch (_that) {
case _AnalysisPlan():
return $default(_that.denoise,_that.enhanceContrast,_that.reason,_that.provider);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool denoise,  bool enhanceContrast,  String reason,  String provider)?  $default,) {final _that = this;
switch (_that) {
case _AnalysisPlan() when $default != null:
return $default(_that.denoise,_that.enhanceContrast,_that.reason,_that.provider);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AnalysisPlan implements AnalysisPlan {
  const _AnalysisPlan({this.denoise = false, this.enhanceContrast = false, this.reason = '', this.provider = 'rules'});
  factory _AnalysisPlan.fromJson(Map<String, dynamic> json) => _$AnalysisPlanFromJson(json);

@override@JsonKey() final  bool denoise;
@override@JsonKey() final  bool enhanceContrast;
@override@JsonKey() final  String reason;
@override@JsonKey() final  String provider;

/// Create a copy of AnalysisPlan
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AnalysisPlanCopyWith<_AnalysisPlan> get copyWith => __$AnalysisPlanCopyWithImpl<_AnalysisPlan>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AnalysisPlanToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AnalysisPlan&&(identical(other.denoise, denoise) || other.denoise == denoise)&&(identical(other.enhanceContrast, enhanceContrast) || other.enhanceContrast == enhanceContrast)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.provider, provider) || other.provider == provider));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,denoise,enhanceContrast,reason,provider);
}

@override
String toString() {
    return 'AnalysisPlan(denoise: $denoise, enhanceContrast: $enhanceContrast, reason: $reason, provider: $provider)';
}


}

/// @nodoc
abstract mixin class _$AnalysisPlanCopyWith<$Res> implements $AnalysisPlanCopyWith<$Res> {
  factory _$AnalysisPlanCopyWith(_AnalysisPlan value, $Res Function(_AnalysisPlan) _then) = __$AnalysisPlanCopyWithImpl;
@override @useResult
$Res call({
 bool denoise, bool enhanceContrast, String reason, String provider
});




}
/// @nodoc
class __$AnalysisPlanCopyWithImpl<$Res>
    implements _$AnalysisPlanCopyWith<$Res> {
  __$AnalysisPlanCopyWithImpl(this._self, this._then);

  final _AnalysisPlan _self;
  final $Res Function(_AnalysisPlan) _then;

/// Create a copy of AnalysisPlan
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? denoise = null,Object? enhanceContrast = null,Object? reason = null,Object? provider = null,}) {
  return _then(_AnalysisPlan(
denoise: null == denoise ? _self.denoise : denoise // ignore: cast_nullable_to_non_nullable
as bool,enhanceContrast: null == enhanceContrast ? _self.enhanceContrast : enhanceContrast // ignore: cast_nullable_to_non_nullable
as bool,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,provider: null == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$Prediction {

 String? get produce; String? get freshness; double get confidence; double get margin; Map<String, double> get alternatives; String? get basis;
/// Create a copy of Prediction
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PredictionCopyWith<Prediction> get copyWith => _$PredictionCopyWithImpl<Prediction>(this as Prediction, _$identity);

  /// Serializes this Prediction to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Prediction;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Prediction&&(identical(other.produce, _this.produce) || other.produce == _this.produce)&&(identical(other.freshness, _this.freshness) || other.freshness == _this.freshness)&&(identical(other.confidence, _this.confidence) || other.confidence == _this.confidence)&&(identical(other.margin, _this.margin) || other.margin == _this.margin)&&const DeepCollectionEquality().equals(other.alternatives, _this.alternatives)&&(identical(other.basis, _this.basis) || other.basis == _this.basis));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Prediction;
  return Object.hash(runtimeType,_this.produce,_this.freshness,_this.confidence,_this.margin,const DeepCollectionEquality().hash(_this.alternatives),_this.basis);
}

@override
String toString() {
  final _this = this as Prediction;
  return 'Prediction(produce: ${_this.produce}, freshness: ${_this.freshness}, confidence: ${_this.confidence}, margin: ${_this.margin}, alternatives: ${_this.alternatives}, basis: ${_this.basis})';
}


}

/// @nodoc
abstract mixin class $PredictionCopyWith<$Res>  {
  factory $PredictionCopyWith(Prediction value, $Res Function(Prediction) _then) = _$PredictionCopyWithImpl;
@useResult
$Res call({
 String? produce, String? freshness, double confidence, double margin, Map<String, double> alternatives, String? basis
});




}
/// @nodoc
class _$PredictionCopyWithImpl<$Res>
    implements $PredictionCopyWith<$Res> {
  _$PredictionCopyWithImpl(this._self, this._then);

  final Prediction _self;
  final $Res Function(Prediction) _then;

/// Create a copy of Prediction
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? produce = freezed,Object? freshness = freezed,Object? confidence = null,Object? margin = null,Object? alternatives = null,Object? basis = freezed,}) {
  return _then(Prediction(
produce: freezed == produce ? _self.produce : produce // ignore: cast_nullable_to_non_nullable
as String?,freshness: freezed == freshness ? _self.freshness : freshness // ignore: cast_nullable_to_non_nullable
as String?,confidence: null == confidence ? _self.confidence : confidence // ignore: cast_nullable_to_non_nullable
as double,margin: null == margin ? _self.margin : margin // ignore: cast_nullable_to_non_nullable
as double,alternatives: null == alternatives ? _self.alternatives : alternatives // ignore: cast_nullable_to_non_nullable
as Map<String, double>,basis: freezed == basis ? _self.basis : basis // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Prediction].
extension PredictionPatterns on Prediction {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Prediction value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Prediction() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Prediction value)  $default,){
final _that = this;
switch (_that) {
case _Prediction():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Prediction value)?  $default,){
final _that = this;
switch (_that) {
case _Prediction() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? produce,  String? freshness,  double confidence,  double margin,  Map<String, double> alternatives,  String? basis)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Prediction() when $default != null:
return $default(_that.produce,_that.freshness,_that.confidence,_that.margin,_that.alternatives,_that.basis);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? produce,  String? freshness,  double confidence,  double margin,  Map<String, double> alternatives,  String? basis)  $default,) {final _that = this;
switch (_that) {
case _Prediction():
return $default(_that.produce,_that.freshness,_that.confidence,_that.margin,_that.alternatives,_that.basis);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? produce,  String? freshness,  double confidence,  double margin,  Map<String, double> alternatives,  String? basis)?  $default,) {final _that = this;
switch (_that) {
case _Prediction() when $default != null:
return $default(_that.produce,_that.freshness,_that.confidence,_that.margin,_that.alternatives,_that.basis);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Prediction extends Prediction {
  const _Prediction({this.produce, this.freshness, this.confidence = 0, this.margin = 0,  Map<String, double> alternatives = const <String, double>{}, this.basis}): _alternatives = alternatives,super._();
  factory _Prediction.fromJson(Map<String, dynamic> json) => _$PredictionFromJson(json);

@override final  String? produce;
@override final  String? freshness;
@override@JsonKey() final  double confidence;
@override@JsonKey() final  double margin;
 final  Map<String, double> _alternatives;
@override@JsonKey() Map<String, double> get alternatives {
  if (_alternatives is EqualUnmodifiableMapView) return _alternatives;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_alternatives);
}

@override final  String? basis;

/// Create a copy of Prediction
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PredictionCopyWith<_Prediction> get copyWith => __$PredictionCopyWithImpl<_Prediction>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PredictionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Prediction&&(identical(other.produce, produce) || other.produce == produce)&&(identical(other.freshness, freshness) || other.freshness == freshness)&&(identical(other.confidence, confidence) || other.confidence == confidence)&&(identical(other.margin, margin) || other.margin == margin)&&const DeepCollectionEquality().equals(other.alternatives, _alternatives)&&(identical(other.basis, basis) || other.basis == basis));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,produce,freshness,confidence,margin,const DeepCollectionEquality().hash(_alternatives),basis);
}

@override
String toString() {
    return 'Prediction(produce: $produce, freshness: $freshness, confidence: $confidence, margin: $margin, alternatives: $alternatives, basis: $basis)';
}


}

/// @nodoc
abstract mixin class _$PredictionCopyWith<$Res> implements $PredictionCopyWith<$Res> {
  factory _$PredictionCopyWith(_Prediction value, $Res Function(_Prediction) _then) = __$PredictionCopyWithImpl;
@override @useResult
$Res call({
 String? produce, String? freshness, double confidence, double margin, Map<String, double> alternatives, String? basis
});




}
/// @nodoc
class __$PredictionCopyWithImpl<$Res>
    implements _$PredictionCopyWith<$Res> {
  __$PredictionCopyWithImpl(this._self, this._then);

  final _Prediction _self;
  final $Res Function(_Prediction) _then;

/// Create a copy of Prediction
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? produce = freezed,Object? freshness = freezed,Object? confidence = null,Object? margin = null,Object? alternatives = null,Object? basis = freezed,}) {
  return _then(_Prediction(
produce: freezed == produce ? _self.produce : produce // ignore: cast_nullable_to_non_nullable
as String?,freshness: freezed == freshness ? _self.freshness : freshness // ignore: cast_nullable_to_non_nullable
as String?,confidence: null == confidence ? _self.confidence : confidence // ignore: cast_nullable_to_non_nullable
as double,margin: null == margin ? _self.margin : margin // ignore: cast_nullable_to_non_nullable
as double,alternatives: null == alternatives ? _self._alternatives : alternatives // ignore: cast_nullable_to_non_nullable
as Map<String, double>,basis: freezed == basis ? _self.basis : basis // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$DecisionCheck {

 String? get id; String get title; bool get passed; String get detail;
/// Create a copy of DecisionCheck
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DecisionCheckCopyWith<DecisionCheck> get copyWith => _$DecisionCheckCopyWithImpl<DecisionCheck>(this as DecisionCheck, _$identity);

  /// Serializes this DecisionCheck to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DecisionCheck;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DecisionCheck&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.passed, _this.passed) || other.passed == _this.passed)&&(identical(other.detail, _this.detail) || other.detail == _this.detail));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DecisionCheck;
  return Object.hash(runtimeType,_this.id,_this.title,_this.passed,_this.detail);
}

@override
String toString() {
  final _this = this as DecisionCheck;
  return 'DecisionCheck(id: ${_this.id}, title: ${_this.title}, passed: ${_this.passed}, detail: ${_this.detail})';
}


}

/// @nodoc
abstract mixin class $DecisionCheckCopyWith<$Res>  {
  factory $DecisionCheckCopyWith(DecisionCheck value, $Res Function(DecisionCheck) _then) = _$DecisionCheckCopyWithImpl;
@useResult
$Res call({
 String? id, String title, bool passed, String detail
});




}
/// @nodoc
class _$DecisionCheckCopyWithImpl<$Res>
    implements $DecisionCheckCopyWith<$Res> {
  _$DecisionCheckCopyWithImpl(this._self, this._then);

  final DecisionCheck _self;
  final $Res Function(DecisionCheck) _then;

/// Create a copy of DecisionCheck
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? title = null,Object? passed = null,Object? detail = null,}) {
  return _then(DecisionCheck(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,passed: null == passed ? _self.passed : passed // ignore: cast_nullable_to_non_nullable
as bool,detail: null == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [DecisionCheck].
extension DecisionCheckPatterns on DecisionCheck {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DecisionCheck value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DecisionCheck() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DecisionCheck value)  $default,){
final _that = this;
switch (_that) {
case _DecisionCheck():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DecisionCheck value)?  $default,){
final _that = this;
switch (_that) {
case _DecisionCheck() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? id,  String title,  bool passed,  String detail)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DecisionCheck() when $default != null:
return $default(_that.id,_that.title,_that.passed,_that.detail);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? id,  String title,  bool passed,  String detail)  $default,) {final _that = this;
switch (_that) {
case _DecisionCheck():
return $default(_that.id,_that.title,_that.passed,_that.detail);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? id,  String title,  bool passed,  String detail)?  $default,) {final _that = this;
switch (_that) {
case _DecisionCheck() when $default != null:
return $default(_that.id,_that.title,_that.passed,_that.detail);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DecisionCheck implements DecisionCheck {
  const _DecisionCheck({this.id, this.title = 'Verification check', this.passed = false, this.detail = ''});
  factory _DecisionCheck.fromJson(Map<String, dynamic> json) => _$DecisionCheckFromJson(json);

@override final  String? id;
@override@JsonKey() final  String title;
@override@JsonKey() final  bool passed;
@override@JsonKey() final  String detail;

/// Create a copy of DecisionCheck
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DecisionCheckCopyWith<_DecisionCheck> get copyWith => __$DecisionCheckCopyWithImpl<_DecisionCheck>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DecisionCheckToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DecisionCheck&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.passed, passed) || other.passed == passed)&&(identical(other.detail, detail) || other.detail == detail));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,title,passed,detail);
}

@override
String toString() {
    return 'DecisionCheck(id: $id, title: $title, passed: $passed, detail: $detail)';
}


}

/// @nodoc
abstract mixin class _$DecisionCheckCopyWith<$Res> implements $DecisionCheckCopyWith<$Res> {
  factory _$DecisionCheckCopyWith(_DecisionCheck value, $Res Function(_DecisionCheck) _then) = __$DecisionCheckCopyWithImpl;
@override @useResult
$Res call({
 String? id, String title, bool passed, String detail
});




}
/// @nodoc
class __$DecisionCheckCopyWithImpl<$Res>
    implements _$DecisionCheckCopyWith<$Res> {
  __$DecisionCheckCopyWithImpl(this._self, this._then);

  final _DecisionCheck _self;
  final $Res Function(_DecisionCheck) _then;

/// Create a copy of DecisionCheck
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? title = null,Object? passed = null,Object? detail = null,}) {
  return _then(_DecisionCheck(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,passed: null == passed ? _self.passed : passed // ignore: cast_nullable_to_non_nullable
as bool,detail: null == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$DecisionExplanation {

 String? get summary; String? get nextStep; List<DecisionCheck> get checks; Prediction? get mirroredPrediction;
/// Create a copy of DecisionExplanation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DecisionExplanationCopyWith<DecisionExplanation> get copyWith => _$DecisionExplanationCopyWithImpl<DecisionExplanation>(this as DecisionExplanation, _$identity);

  /// Serializes this DecisionExplanation to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DecisionExplanation;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DecisionExplanation&&(identical(other.summary, _this.summary) || other.summary == _this.summary)&&(identical(other.nextStep, _this.nextStep) || other.nextStep == _this.nextStep)&&const DeepCollectionEquality().equals(other.checks, _this.checks)&&(identical(other.mirroredPrediction, _this.mirroredPrediction) || other.mirroredPrediction == _this.mirroredPrediction));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DecisionExplanation;
  return Object.hash(runtimeType,_this.summary,_this.nextStep,const DeepCollectionEquality().hash(_this.checks),_this.mirroredPrediction);
}

@override
String toString() {
  final _this = this as DecisionExplanation;
  return 'DecisionExplanation(summary: ${_this.summary}, nextStep: ${_this.nextStep}, checks: ${_this.checks}, mirroredPrediction: ${_this.mirroredPrediction})';
}


}

/// @nodoc
abstract mixin class $DecisionExplanationCopyWith<$Res>  {
  factory $DecisionExplanationCopyWith(DecisionExplanation value, $Res Function(DecisionExplanation) _then) = _$DecisionExplanationCopyWithImpl;
@useResult
$Res call({
 String? summary, String? nextStep, List<DecisionCheck> checks, Prediction? mirroredPrediction
});


$PredictionCopyWith<$Res>? get mirroredPrediction;

}
/// @nodoc
class _$DecisionExplanationCopyWithImpl<$Res>
    implements $DecisionExplanationCopyWith<$Res> {
  _$DecisionExplanationCopyWithImpl(this._self, this._then);

  final DecisionExplanation _self;
  final $Res Function(DecisionExplanation) _then;

/// Create a copy of DecisionExplanation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? summary = freezed,Object? nextStep = freezed,Object? checks = null,Object? mirroredPrediction = freezed,}) {
  return _then(DecisionExplanation(
summary: freezed == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String?,nextStep: freezed == nextStep ? _self.nextStep : nextStep // ignore: cast_nullable_to_non_nullable
as String?,checks: null == checks ? _self.checks : checks // ignore: cast_nullable_to_non_nullable
as List<DecisionCheck>,mirroredPrediction: freezed == mirroredPrediction ? _self.mirroredPrediction : mirroredPrediction // ignore: cast_nullable_to_non_nullable
as Prediction?,
  ));
}
/// Create a copy of DecisionExplanation
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PredictionCopyWith<$Res>? get mirroredPrediction {
    if (_self.mirroredPrediction == null) {
    return null;
  }

  return $PredictionCopyWith<$Res>(_self.mirroredPrediction!, (value) {
    return _then(_self.copyWith(mirroredPrediction: value));
  });
}
}


/// Adds pattern-matching-related methods to [DecisionExplanation].
extension DecisionExplanationPatterns on DecisionExplanation {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DecisionExplanation value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DecisionExplanation() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DecisionExplanation value)  $default,){
final _that = this;
switch (_that) {
case _DecisionExplanation():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DecisionExplanation value)?  $default,){
final _that = this;
switch (_that) {
case _DecisionExplanation() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? summary,  String? nextStep,  List<DecisionCheck> checks,  Prediction? mirroredPrediction)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DecisionExplanation() when $default != null:
return $default(_that.summary,_that.nextStep,_that.checks,_that.mirroredPrediction);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? summary,  String? nextStep,  List<DecisionCheck> checks,  Prediction? mirroredPrediction)  $default,) {final _that = this;
switch (_that) {
case _DecisionExplanation():
return $default(_that.summary,_that.nextStep,_that.checks,_that.mirroredPrediction);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? summary,  String? nextStep,  List<DecisionCheck> checks,  Prediction? mirroredPrediction)?  $default,) {final _that = this;
switch (_that) {
case _DecisionExplanation() when $default != null:
return $default(_that.summary,_that.nextStep,_that.checks,_that.mirroredPrediction);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DecisionExplanation implements DecisionExplanation {
  const _DecisionExplanation({this.summary, this.nextStep,  List<DecisionCheck> checks = const <DecisionCheck>[], this.mirroredPrediction}): _checks = checks;
  factory _DecisionExplanation.fromJson(Map<String, dynamic> json) => _$DecisionExplanationFromJson(json);

@override final  String? summary;
@override final  String? nextStep;
 final  List<DecisionCheck> _checks;
@override@JsonKey() List<DecisionCheck> get checks {
  if (_checks is EqualUnmodifiableListView) return _checks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_checks);
}

@override final  Prediction? mirroredPrediction;

/// Create a copy of DecisionExplanation
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DecisionExplanationCopyWith<_DecisionExplanation> get copyWith => __$DecisionExplanationCopyWithImpl<_DecisionExplanation>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DecisionExplanationToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DecisionExplanation&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.nextStep, nextStep) || other.nextStep == nextStep)&&const DeepCollectionEquality().equals(other.checks, _checks)&&(identical(other.mirroredPrediction, mirroredPrediction) || other.mirroredPrediction == mirroredPrediction));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,summary,nextStep,const DeepCollectionEquality().hash(_checks),mirroredPrediction);
}

@override
String toString() {
    return 'DecisionExplanation(summary: $summary, nextStep: $nextStep, checks: $checks, mirroredPrediction: $mirroredPrediction)';
}


}

/// @nodoc
abstract mixin class _$DecisionExplanationCopyWith<$Res> implements $DecisionExplanationCopyWith<$Res> {
  factory _$DecisionExplanationCopyWith(_DecisionExplanation value, $Res Function(_DecisionExplanation) _then) = __$DecisionExplanationCopyWithImpl;
@override @useResult
$Res call({
 String? summary, String? nextStep, List<DecisionCheck> checks, Prediction? mirroredPrediction
});


@override $PredictionCopyWith<$Res>? get mirroredPrediction;

}
/// @nodoc
class __$DecisionExplanationCopyWithImpl<$Res>
    implements _$DecisionExplanationCopyWith<$Res> {
  __$DecisionExplanationCopyWithImpl(this._self, this._then);

  final _DecisionExplanation _self;
  final $Res Function(_DecisionExplanation) _then;

/// Create a copy of DecisionExplanation
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? summary = freezed,Object? nextStep = freezed,Object? checks = null,Object? mirroredPrediction = freezed,}) {
  return _then(_DecisionExplanation(
summary: freezed == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String?,nextStep: freezed == nextStep ? _self.nextStep : nextStep // ignore: cast_nullable_to_non_nullable
as String?,checks: null == checks ? _self._checks : checks // ignore: cast_nullable_to_non_nullable
as List<DecisionCheck>,mirroredPrediction: freezed == mirroredPrediction ? _self.mirroredPrediction : mirroredPrediction // ignore: cast_nullable_to_non_nullable
as Prediction?,
  ));
}

/// Create a copy of DecisionExplanation
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PredictionCopyWith<$Res>? get mirroredPrediction {
    if (_self.mirroredPrediction == null) {
    return null;
  }

  return $PredictionCopyWith<$Res>(_self.mirroredPrediction!, (value) {
    return _then(_self.copyWith(mirroredPrediction: value));
  });
}
}


/// @nodoc
mixin _$StorageGuidance {

 String get advice; String? get source; String? get sourceUrl;
/// Create a copy of StorageGuidance
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StorageGuidanceCopyWith<StorageGuidance> get copyWith => _$StorageGuidanceCopyWithImpl<StorageGuidance>(this as StorageGuidance, _$identity);

  /// Serializes this StorageGuidance to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as StorageGuidance;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StorageGuidance&&(identical(other.advice, _this.advice) || other.advice == _this.advice)&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.sourceUrl, _this.sourceUrl) || other.sourceUrl == _this.sourceUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StorageGuidance;
  return Object.hash(runtimeType,_this.advice,_this.source,_this.sourceUrl);
}

@override
String toString() {
  final _this = this as StorageGuidance;
  return 'StorageGuidance(advice: ${_this.advice}, source: ${_this.source}, sourceUrl: ${_this.sourceUrl})';
}


}

/// @nodoc
abstract mixin class $StorageGuidanceCopyWith<$Res>  {
  factory $StorageGuidanceCopyWith(StorageGuidance value, $Res Function(StorageGuidance) _then) = _$StorageGuidanceCopyWithImpl;
@useResult
$Res call({
 String advice, String? source, String? sourceUrl
});




}
/// @nodoc
class _$StorageGuidanceCopyWithImpl<$Res>
    implements $StorageGuidanceCopyWith<$Res> {
  _$StorageGuidanceCopyWithImpl(this._self, this._then);

  final StorageGuidance _self;
  final $Res Function(StorageGuidance) _then;

/// Create a copy of StorageGuidance
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? advice = null,Object? source = freezed,Object? sourceUrl = freezed,}) {
  return _then(StorageGuidance(
advice: null == advice ? _self.advice : advice // ignore: cast_nullable_to_non_nullable
as String,source: freezed == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String?,sourceUrl: freezed == sourceUrl ? _self.sourceUrl : sourceUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [StorageGuidance].
extension StorageGuidancePatterns on StorageGuidance {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StorageGuidance value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StorageGuidance() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StorageGuidance value)  $default,){
final _that = this;
switch (_that) {
case _StorageGuidance():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StorageGuidance value)?  $default,){
final _that = this;
switch (_that) {
case _StorageGuidance() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String advice,  String? source,  String? sourceUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StorageGuidance() when $default != null:
return $default(_that.advice,_that.source,_that.sourceUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String advice,  String? source,  String? sourceUrl)  $default,) {final _that = this;
switch (_that) {
case _StorageGuidance():
return $default(_that.advice,_that.source,_that.sourceUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String advice,  String? source,  String? sourceUrl)?  $default,) {final _that = this;
switch (_that) {
case _StorageGuidance() when $default != null:
return $default(_that.advice,_that.source,_that.sourceUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StorageGuidance implements StorageGuidance {
  const _StorageGuidance({required this.advice, this.source, this.sourceUrl});
  factory _StorageGuidance.fromJson(Map<String, dynamic> json) => _$StorageGuidanceFromJson(json);

@override final  String advice;
@override final  String? source;
@override final  String? sourceUrl;

/// Create a copy of StorageGuidance
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StorageGuidanceCopyWith<_StorageGuidance> get copyWith => __$StorageGuidanceCopyWithImpl<_StorageGuidance>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StorageGuidanceToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StorageGuidance&&(identical(other.advice, advice) || other.advice == advice)&&(identical(other.source, source) || other.source == source)&&(identical(other.sourceUrl, sourceUrl) || other.sourceUrl == sourceUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,advice,source,sourceUrl);
}

@override
String toString() {
    return 'StorageGuidance(advice: $advice, source: $source, sourceUrl: $sourceUrl)';
}


}

/// @nodoc
abstract mixin class _$StorageGuidanceCopyWith<$Res> implements $StorageGuidanceCopyWith<$Res> {
  factory _$StorageGuidanceCopyWith(_StorageGuidance value, $Res Function(_StorageGuidance) _then) = __$StorageGuidanceCopyWithImpl;
@override @useResult
$Res call({
 String advice, String? source, String? sourceUrl
});




}
/// @nodoc
class __$StorageGuidanceCopyWithImpl<$Res>
    implements _$StorageGuidanceCopyWith<$Res> {
  __$StorageGuidanceCopyWithImpl(this._self, this._then);

  final _StorageGuidance _self;
  final $Res Function(_StorageGuidance) _then;

/// Create a copy of StorageGuidance
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? advice = null,Object? source = freezed,Object? sourceUrl = freezed,}) {
  return _then(_StorageGuidance(
advice: null == advice ? _self.advice : advice // ignore: cast_nullable_to_non_nullable
as String,source: freezed == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String?,sourceUrl: freezed == sourceUrl ? _self.sourceUrl : sourceUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$Assessment {

 String get id; DateTime? get createdAt;@JsonKey(unknownEnumValue: AssessmentStatus.uncertain) AssessmentStatus get status; ImageQuality? get quality; AnalysisPlan? get plan; Prediction? get prediction; Map<String, double> get indicators; StorageGuidance? get storage; List<String> get stages; List<String> get notes; String? get modelMode; DecisionExplanation? get explanation;
/// Create a copy of Assessment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AssessmentCopyWith<Assessment> get copyWith => _$AssessmentCopyWithImpl<Assessment>(this as Assessment, _$identity);

  /// Serializes this Assessment to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Assessment;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Assessment&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.quality, _this.quality) || other.quality == _this.quality)&&(identical(other.plan, _this.plan) || other.plan == _this.plan)&&(identical(other.prediction, _this.prediction) || other.prediction == _this.prediction)&&const DeepCollectionEquality().equals(other.indicators, _this.indicators)&&(identical(other.storage, _this.storage) || other.storage == _this.storage)&&const DeepCollectionEquality().equals(other.stages, _this.stages)&&const DeepCollectionEquality().equals(other.notes, _this.notes)&&(identical(other.modelMode, _this.modelMode) || other.modelMode == _this.modelMode)&&(identical(other.explanation, _this.explanation) || other.explanation == _this.explanation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Assessment;
  return Object.hash(runtimeType,_this.id,_this.createdAt,_this.status,_this.quality,_this.plan,_this.prediction,const DeepCollectionEquality().hash(_this.indicators),_this.storage,const DeepCollectionEquality().hash(_this.stages),const DeepCollectionEquality().hash(_this.notes),_this.modelMode,_this.explanation);
}

@override
String toString() {
  final _this = this as Assessment;
  return 'Assessment(id: ${_this.id}, createdAt: ${_this.createdAt}, status: ${_this.status}, quality: ${_this.quality}, plan: ${_this.plan}, prediction: ${_this.prediction}, indicators: ${_this.indicators}, storage: ${_this.storage}, stages: ${_this.stages}, notes: ${_this.notes}, modelMode: ${_this.modelMode}, explanation: ${_this.explanation})';
}


}

/// @nodoc
abstract mixin class $AssessmentCopyWith<$Res>  {
  factory $AssessmentCopyWith(Assessment value, $Res Function(Assessment) _then) = _$AssessmentCopyWithImpl;
@useResult
$Res call({
 String id, DateTime? createdAt,@JsonKey(unknownEnumValue: AssessmentStatus.uncertain) AssessmentStatus status, ImageQuality? quality, AnalysisPlan? plan, Prediction? prediction, Map<String, double> indicators, StorageGuidance? storage, List<String> stages, List<String> notes, String? modelMode, DecisionExplanation? explanation
});


$ImageQualityCopyWith<$Res>? get quality;$AnalysisPlanCopyWith<$Res>? get plan;$PredictionCopyWith<$Res>? get prediction;$StorageGuidanceCopyWith<$Res>? get storage;$DecisionExplanationCopyWith<$Res>? get explanation;

}
/// @nodoc
class _$AssessmentCopyWithImpl<$Res>
    implements $AssessmentCopyWith<$Res> {
  _$AssessmentCopyWithImpl(this._self, this._then);

  final Assessment _self;
  final $Res Function(Assessment) _then;

/// Create a copy of Assessment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? createdAt = freezed,Object? status = null,Object? quality = freezed,Object? plan = freezed,Object? prediction = freezed,Object? indicators = null,Object? storage = freezed,Object? stages = null,Object? notes = null,Object? modelMode = freezed,Object? explanation = freezed,}) {
  return _then(Assessment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AssessmentStatus,quality: freezed == quality ? _self.quality : quality // ignore: cast_nullable_to_non_nullable
as ImageQuality?,plan: freezed == plan ? _self.plan : plan // ignore: cast_nullable_to_non_nullable
as AnalysisPlan?,prediction: freezed == prediction ? _self.prediction : prediction // ignore: cast_nullable_to_non_nullable
as Prediction?,indicators: null == indicators ? _self.indicators : indicators // ignore: cast_nullable_to_non_nullable
as Map<String, double>,storage: freezed == storage ? _self.storage : storage // ignore: cast_nullable_to_non_nullable
as StorageGuidance?,stages: null == stages ? _self.stages : stages // ignore: cast_nullable_to_non_nullable
as List<String>,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as List<String>,modelMode: freezed == modelMode ? _self.modelMode : modelMode // ignore: cast_nullable_to_non_nullable
as String?,explanation: freezed == explanation ? _self.explanation : explanation // ignore: cast_nullable_to_non_nullable
as DecisionExplanation?,
  ));
}
/// Create a copy of Assessment
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ImageQualityCopyWith<$Res>? get quality {
    if (_self.quality == null) {
    return null;
  }

  return $ImageQualityCopyWith<$Res>(_self.quality!, (value) {
    return _then(_self.copyWith(quality: value));
  });
}/// Create a copy of Assessment
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AnalysisPlanCopyWith<$Res>? get plan {
    if (_self.plan == null) {
    return null;
  }

  return $AnalysisPlanCopyWith<$Res>(_self.plan!, (value) {
    return _then(_self.copyWith(plan: value));
  });
}/// Create a copy of Assessment
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PredictionCopyWith<$Res>? get prediction {
    if (_self.prediction == null) {
    return null;
  }

  return $PredictionCopyWith<$Res>(_self.prediction!, (value) {
    return _then(_self.copyWith(prediction: value));
  });
}/// Create a copy of Assessment
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StorageGuidanceCopyWith<$Res>? get storage {
    if (_self.storage == null) {
    return null;
  }

  return $StorageGuidanceCopyWith<$Res>(_self.storage!, (value) {
    return _then(_self.copyWith(storage: value));
  });
}/// Create a copy of Assessment
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DecisionExplanationCopyWith<$Res>? get explanation {
    if (_self.explanation == null) {
    return null;
  }

  return $DecisionExplanationCopyWith<$Res>(_self.explanation!, (value) {
    return _then(_self.copyWith(explanation: value));
  });
}
}


/// Adds pattern-matching-related methods to [Assessment].
extension AssessmentPatterns on Assessment {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Assessment value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Assessment() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Assessment value)  $default,){
final _that = this;
switch (_that) {
case _Assessment():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Assessment value)?  $default,){
final _that = this;
switch (_that) {
case _Assessment() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  DateTime? createdAt, @JsonKey(unknownEnumValue: AssessmentStatus.uncertain)  AssessmentStatus status,  ImageQuality? quality,  AnalysisPlan? plan,  Prediction? prediction,  Map<String, double> indicators,  StorageGuidance? storage,  List<String> stages,  List<String> notes,  String? modelMode,  DecisionExplanation? explanation)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Assessment() when $default != null:
return $default(_that.id,_that.createdAt,_that.status,_that.quality,_that.plan,_that.prediction,_that.indicators,_that.storage,_that.stages,_that.notes,_that.modelMode,_that.explanation);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  DateTime? createdAt, @JsonKey(unknownEnumValue: AssessmentStatus.uncertain)  AssessmentStatus status,  ImageQuality? quality,  AnalysisPlan? plan,  Prediction? prediction,  Map<String, double> indicators,  StorageGuidance? storage,  List<String> stages,  List<String> notes,  String? modelMode,  DecisionExplanation? explanation)  $default,) {final _that = this;
switch (_that) {
case _Assessment():
return $default(_that.id,_that.createdAt,_that.status,_that.quality,_that.plan,_that.prediction,_that.indicators,_that.storage,_that.stages,_that.notes,_that.modelMode,_that.explanation);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  DateTime? createdAt, @JsonKey(unknownEnumValue: AssessmentStatus.uncertain)  AssessmentStatus status,  ImageQuality? quality,  AnalysisPlan? plan,  Prediction? prediction,  Map<String, double> indicators,  StorageGuidance? storage,  List<String> stages,  List<String> notes,  String? modelMode,  DecisionExplanation? explanation)?  $default,) {final _that = this;
switch (_that) {
case _Assessment() when $default != null:
return $default(_that.id,_that.createdAt,_that.status,_that.quality,_that.plan,_that.prediction,_that.indicators,_that.storage,_that.stages,_that.notes,_that.modelMode,_that.explanation);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Assessment extends Assessment {
  const _Assessment({this.id = '', this.createdAt, @JsonKey(unknownEnumValue: AssessmentStatus.uncertain) this.status = AssessmentStatus.uncertain, this.quality, this.plan, this.prediction,  Map<String, double> indicators = const <String, double>{}, this.storage,  List<String> stages = const <String>[],  List<String> notes = const <String>[], this.modelMode, this.explanation}): _indicators = indicators,_stages = stages,_notes = notes,super._();
  factory _Assessment.fromJson(Map<String, dynamic> json) => _$AssessmentFromJson(json);

@override@JsonKey() final  String id;
@override final  DateTime? createdAt;
@override@JsonKey(unknownEnumValue: AssessmentStatus.uncertain) final  AssessmentStatus status;
@override final  ImageQuality? quality;
@override final  AnalysisPlan? plan;
@override final  Prediction? prediction;
 final  Map<String, double> _indicators;
@override@JsonKey() Map<String, double> get indicators {
  if (_indicators is EqualUnmodifiableMapView) return _indicators;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_indicators);
}

@override final  StorageGuidance? storage;
 final  List<String> _stages;
@override@JsonKey() List<String> get stages {
  if (_stages is EqualUnmodifiableListView) return _stages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_stages);
}

 final  List<String> _notes;
@override@JsonKey() List<String> get notes {
  if (_notes is EqualUnmodifiableListView) return _notes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_notes);
}

@override final  String? modelMode;
@override final  DecisionExplanation? explanation;

/// Create a copy of Assessment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AssessmentCopyWith<_Assessment> get copyWith => __$AssessmentCopyWithImpl<_Assessment>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AssessmentToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Assessment&&(identical(other.id, id) || other.id == id)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.status, status) || other.status == status)&&(identical(other.quality, quality) || other.quality == quality)&&(identical(other.plan, plan) || other.plan == plan)&&(identical(other.prediction, prediction) || other.prediction == prediction)&&const DeepCollectionEquality().equals(other.indicators, _indicators)&&(identical(other.storage, storage) || other.storage == storage)&&const DeepCollectionEquality().equals(other.stages, _stages)&&const DeepCollectionEquality().equals(other.notes, _notes)&&(identical(other.modelMode, modelMode) || other.modelMode == modelMode)&&(identical(other.explanation, explanation) || other.explanation == explanation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,createdAt,status,quality,plan,prediction,const DeepCollectionEquality().hash(_indicators),storage,const DeepCollectionEquality().hash(_stages),const DeepCollectionEquality().hash(_notes),modelMode,explanation);
}

@override
String toString() {
    return 'Assessment(id: $id, createdAt: $createdAt, status: $status, quality: $quality, plan: $plan, prediction: $prediction, indicators: $indicators, storage: $storage, stages: $stages, notes: $notes, modelMode: $modelMode, explanation: $explanation)';
}


}

/// @nodoc
abstract mixin class _$AssessmentCopyWith<$Res> implements $AssessmentCopyWith<$Res> {
  factory _$AssessmentCopyWith(_Assessment value, $Res Function(_Assessment) _then) = __$AssessmentCopyWithImpl;
@override @useResult
$Res call({
 String id, DateTime? createdAt,@JsonKey(unknownEnumValue: AssessmentStatus.uncertain) AssessmentStatus status, ImageQuality? quality, AnalysisPlan? plan, Prediction? prediction, Map<String, double> indicators, StorageGuidance? storage, List<String> stages, List<String> notes, String? modelMode, DecisionExplanation? explanation
});


@override $ImageQualityCopyWith<$Res>? get quality;@override $AnalysisPlanCopyWith<$Res>? get plan;@override $PredictionCopyWith<$Res>? get prediction;@override $StorageGuidanceCopyWith<$Res>? get storage;@override $DecisionExplanationCopyWith<$Res>? get explanation;

}
/// @nodoc
class __$AssessmentCopyWithImpl<$Res>
    implements _$AssessmentCopyWith<$Res> {
  __$AssessmentCopyWithImpl(this._self, this._then);

  final _Assessment _self;
  final $Res Function(_Assessment) _then;

/// Create a copy of Assessment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? createdAt = freezed,Object? status = null,Object? quality = freezed,Object? plan = freezed,Object? prediction = freezed,Object? indicators = null,Object? storage = freezed,Object? stages = null,Object? notes = null,Object? modelMode = freezed,Object? explanation = freezed,}) {
  return _then(_Assessment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AssessmentStatus,quality: freezed == quality ? _self.quality : quality // ignore: cast_nullable_to_non_nullable
as ImageQuality?,plan: freezed == plan ? _self.plan : plan // ignore: cast_nullable_to_non_nullable
as AnalysisPlan?,prediction: freezed == prediction ? _self.prediction : prediction // ignore: cast_nullable_to_non_nullable
as Prediction?,indicators: null == indicators ? _self._indicators : indicators // ignore: cast_nullable_to_non_nullable
as Map<String, double>,storage: freezed == storage ? _self.storage : storage // ignore: cast_nullable_to_non_nullable
as StorageGuidance?,stages: null == stages ? _self._stages : stages // ignore: cast_nullable_to_non_nullable
as List<String>,notes: null == notes ? _self._notes : notes // ignore: cast_nullable_to_non_nullable
as List<String>,modelMode: freezed == modelMode ? _self.modelMode : modelMode // ignore: cast_nullable_to_non_nullable
as String?,explanation: freezed == explanation ? _self.explanation : explanation // ignore: cast_nullable_to_non_nullable
as DecisionExplanation?,
  ));
}

/// Create a copy of Assessment
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ImageQualityCopyWith<$Res>? get quality {
    if (_self.quality == null) {
    return null;
  }

  return $ImageQualityCopyWith<$Res>(_self.quality!, (value) {
    return _then(_self.copyWith(quality: value));
  });
}/// Create a copy of Assessment
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AnalysisPlanCopyWith<$Res>? get plan {
    if (_self.plan == null) {
    return null;
  }

  return $AnalysisPlanCopyWith<$Res>(_self.plan!, (value) {
    return _then(_self.copyWith(plan: value));
  });
}/// Create a copy of Assessment
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PredictionCopyWith<$Res>? get prediction {
    if (_self.prediction == null) {
    return null;
  }

  return $PredictionCopyWith<$Res>(_self.prediction!, (value) {
    return _then(_self.copyWith(prediction: value));
  });
}/// Create a copy of Assessment
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StorageGuidanceCopyWith<$Res>? get storage {
    if (_self.storage == null) {
    return null;
  }

  return $StorageGuidanceCopyWith<$Res>(_self.storage!, (value) {
    return _then(_self.copyWith(storage: value));
  });
}/// Create a copy of Assessment
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DecisionExplanationCopyWith<$Res>? get explanation {
    if (_self.explanation == null) {
    return null;
  }

  return $DecisionExplanationCopyWith<$Res>(_self.explanation!, (value) {
    return _then(_self.copyWith(explanation: value));
  });
}
}


/// @nodoc
mixin _$Inspection {

 ImageQuality get quality; AnalysisPlan get plan; Map<String, String> get visualizations; Map<String, List<double>> get histogram; String get featureMode;
/// Create a copy of Inspection
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InspectionCopyWith<Inspection> get copyWith => _$InspectionCopyWithImpl<Inspection>(this as Inspection, _$identity);

  /// Serializes this Inspection to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Inspection;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Inspection&&(identical(other.quality, _this.quality) || other.quality == _this.quality)&&(identical(other.plan, _this.plan) || other.plan == _this.plan)&&const DeepCollectionEquality().equals(other.visualizations, _this.visualizations)&&const DeepCollectionEquality().equals(other.histogram, _this.histogram)&&(identical(other.featureMode, _this.featureMode) || other.featureMode == _this.featureMode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Inspection;
  return Object.hash(runtimeType,_this.quality,_this.plan,const DeepCollectionEquality().hash(_this.visualizations),const DeepCollectionEquality().hash(_this.histogram),_this.featureMode);
}

@override
String toString() {
  final _this = this as Inspection;
  return 'Inspection(quality: ${_this.quality}, plan: ${_this.plan}, visualizations: ${_this.visualizations}, histogram: ${_this.histogram}, featureMode: ${_this.featureMode})';
}


}

/// @nodoc
abstract mixin class $InspectionCopyWith<$Res>  {
  factory $InspectionCopyWith(Inspection value, $Res Function(Inspection) _then) = _$InspectionCopyWithImpl;
@useResult
$Res call({
 ImageQuality quality, AnalysisPlan plan, Map<String, String> visualizations, Map<String, List<double>> histogram, String featureMode
});


$ImageQualityCopyWith<$Res> get quality;$AnalysisPlanCopyWith<$Res> get plan;

}
/// @nodoc
class _$InspectionCopyWithImpl<$Res>
    implements $InspectionCopyWith<$Res> {
  _$InspectionCopyWithImpl(this._self, this._then);

  final Inspection _self;
  final $Res Function(Inspection) _then;

/// Create a copy of Inspection
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? quality = null,Object? plan = null,Object? visualizations = null,Object? histogram = null,Object? featureMode = null,}) {
  return _then(Inspection(
quality: null == quality ? _self.quality : quality // ignore: cast_nullable_to_non_nullable
as ImageQuality,plan: null == plan ? _self.plan : plan // ignore: cast_nullable_to_non_nullable
as AnalysisPlan,visualizations: null == visualizations ? _self.visualizations : visualizations // ignore: cast_nullable_to_non_nullable
as Map<String, String>,histogram: null == histogram ? _self.histogram : histogram // ignore: cast_nullable_to_non_nullable
as Map<String, List<double>>,featureMode: null == featureMode ? _self.featureMode : featureMode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}
/// Create a copy of Inspection
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ImageQualityCopyWith<$Res> get quality {
  
  return $ImageQualityCopyWith<$Res>(_self.quality, (value) {
    return _then(_self.copyWith(quality: value));
  });
}/// Create a copy of Inspection
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AnalysisPlanCopyWith<$Res> get plan {
  
  return $AnalysisPlanCopyWith<$Res>(_self.plan, (value) {
    return _then(_self.copyWith(plan: value));
  });
}
}


/// Adds pattern-matching-related methods to [Inspection].
extension InspectionPatterns on Inspection {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Inspection value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Inspection() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Inspection value)  $default,){
final _that = this;
switch (_that) {
case _Inspection():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Inspection value)?  $default,){
final _that = this;
switch (_that) {
case _Inspection() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ImageQuality quality,  AnalysisPlan plan,  Map<String, String> visualizations,  Map<String, List<double>> histogram,  String featureMode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Inspection() when $default != null:
return $default(_that.quality,_that.plan,_that.visualizations,_that.histogram,_that.featureMode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ImageQuality quality,  AnalysisPlan plan,  Map<String, String> visualizations,  Map<String, List<double>> histogram,  String featureMode)  $default,) {final _that = this;
switch (_that) {
case _Inspection():
return $default(_that.quality,_that.plan,_that.visualizations,_that.histogram,_that.featureMode);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ImageQuality quality,  AnalysisPlan plan,  Map<String, String> visualizations,  Map<String, List<double>> histogram,  String featureMode)?  $default,) {final _that = this;
switch (_that) {
case _Inspection() when $default != null:
return $default(_that.quality,_that.plan,_that.visualizations,_that.histogram,_that.featureMode);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Inspection implements Inspection {
  const _Inspection({required this.quality, required this.plan,  Map<String, String> visualizations = const <String, String>{},  Map<String, List<double>> histogram = const <String, List<double>>{}, this.featureMode = ''}): _visualizations = visualizations,_histogram = histogram;
  factory _Inspection.fromJson(Map<String, dynamic> json) => _$InspectionFromJson(json);

@override final  ImageQuality quality;
@override final  AnalysisPlan plan;
 final  Map<String, String> _visualizations;
@override@JsonKey() Map<String, String> get visualizations {
  if (_visualizations is EqualUnmodifiableMapView) return _visualizations;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_visualizations);
}

 final  Map<String, List<double>> _histogram;
@override@JsonKey() Map<String, List<double>> get histogram {
  if (_histogram is EqualUnmodifiableMapView) return _histogram;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_histogram);
}

@override@JsonKey() final  String featureMode;

/// Create a copy of Inspection
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InspectionCopyWith<_Inspection> get copyWith => __$InspectionCopyWithImpl<_Inspection>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$InspectionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Inspection&&(identical(other.quality, quality) || other.quality == quality)&&(identical(other.plan, plan) || other.plan == plan)&&const DeepCollectionEquality().equals(other.visualizations, _visualizations)&&const DeepCollectionEquality().equals(other.histogram, _histogram)&&(identical(other.featureMode, featureMode) || other.featureMode == featureMode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,quality,plan,const DeepCollectionEquality().hash(_visualizations),const DeepCollectionEquality().hash(_histogram),featureMode);
}

@override
String toString() {
    return 'Inspection(quality: $quality, plan: $plan, visualizations: $visualizations, histogram: $histogram, featureMode: $featureMode)';
}


}

/// @nodoc
abstract mixin class _$InspectionCopyWith<$Res> implements $InspectionCopyWith<$Res> {
  factory _$InspectionCopyWith(_Inspection value, $Res Function(_Inspection) _then) = __$InspectionCopyWithImpl;
@override @useResult
$Res call({
 ImageQuality quality, AnalysisPlan plan, Map<String, String> visualizations, Map<String, List<double>> histogram, String featureMode
});


@override $ImageQualityCopyWith<$Res> get quality;@override $AnalysisPlanCopyWith<$Res> get plan;

}
/// @nodoc
class __$InspectionCopyWithImpl<$Res>
    implements _$InspectionCopyWith<$Res> {
  __$InspectionCopyWithImpl(this._self, this._then);

  final _Inspection _self;
  final $Res Function(_Inspection) _then;

/// Create a copy of Inspection
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? quality = null,Object? plan = null,Object? visualizations = null,Object? histogram = null,Object? featureMode = null,}) {
  return _then(_Inspection(
quality: null == quality ? _self.quality : quality // ignore: cast_nullable_to_non_nullable
as ImageQuality,plan: null == plan ? _self.plan : plan // ignore: cast_nullable_to_non_nullable
as AnalysisPlan,visualizations: null == visualizations ? _self._visualizations : visualizations // ignore: cast_nullable_to_non_nullable
as Map<String, String>,histogram: null == histogram ? _self._histogram : histogram // ignore: cast_nullable_to_non_nullable
as Map<String, List<double>>,featureMode: null == featureMode ? _self.featureMode : featureMode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

/// Create a copy of Inspection
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ImageQualityCopyWith<$Res> get quality {
  
  return $ImageQualityCopyWith<$Res>(_self.quality, (value) {
    return _then(_self.copyWith(quality: value));
  });
}/// Create a copy of Inspection
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AnalysisPlanCopyWith<$Res> get plan {
  
  return $AnalysisPlanCopyWith<$Res>(_self.plan, (value) {
    return _then(_self.copyWith(plan: value));
  });
}
}

// dart format on
