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

 double? get blurScore; double? get brightness; double? get noise; bool get acceptable; List<String> get issues; double? get blurEffect; double? get sceneBrightness; bool get blurred; bool get underexposed; bool get overexposed; List<String> get corrections; String? get measuredOn;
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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ImageQuality&&(identical(other.blurScore, _this.blurScore) || other.blurScore == _this.blurScore)&&(identical(other.brightness, _this.brightness) || other.brightness == _this.brightness)&&(identical(other.noise, _this.noise) || other.noise == _this.noise)&&(identical(other.acceptable, _this.acceptable) || other.acceptable == _this.acceptable)&&const DeepCollectionEquality().equals(other.issues, _this.issues)&&(identical(other.blurEffect, _this.blurEffect) || other.blurEffect == _this.blurEffect)&&(identical(other.sceneBrightness, _this.sceneBrightness) || other.sceneBrightness == _this.sceneBrightness)&&(identical(other.blurred, _this.blurred) || other.blurred == _this.blurred)&&(identical(other.underexposed, _this.underexposed) || other.underexposed == _this.underexposed)&&(identical(other.overexposed, _this.overexposed) || other.overexposed == _this.overexposed)&&const DeepCollectionEquality().equals(other.corrections, _this.corrections)&&(identical(other.measuredOn, _this.measuredOn) || other.measuredOn == _this.measuredOn));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ImageQuality;
  return Object.hash(runtimeType,_this.blurScore,_this.brightness,_this.noise,_this.acceptable,const DeepCollectionEquality().hash(_this.issues),_this.blurEffect,_this.sceneBrightness,_this.blurred,_this.underexposed,_this.overexposed,const DeepCollectionEquality().hash(_this.corrections),_this.measuredOn);
}

@override
String toString() {
  final _this = this as ImageQuality;
  return 'ImageQuality(blurScore: ${_this.blurScore}, brightness: ${_this.brightness}, noise: ${_this.noise}, acceptable: ${_this.acceptable}, issues: ${_this.issues}, blurEffect: ${_this.blurEffect}, sceneBrightness: ${_this.sceneBrightness}, blurred: ${_this.blurred}, underexposed: ${_this.underexposed}, overexposed: ${_this.overexposed}, corrections: ${_this.corrections}, measuredOn: ${_this.measuredOn})';
}


}

/// @nodoc
abstract mixin class $ImageQualityCopyWith<$Res>  {
  factory $ImageQualityCopyWith(ImageQuality value, $Res Function(ImageQuality) _then) = _$ImageQualityCopyWithImpl;
@useResult
$Res call({
 double? blurScore, double? brightness, double? noise, bool acceptable, List<String> issues, double? blurEffect, double? sceneBrightness, bool blurred, bool underexposed, bool overexposed, List<String> corrections, String? measuredOn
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
@pragma('vm:prefer-inline') @override $Res call({Object? blurScore = freezed,Object? brightness = freezed,Object? noise = freezed,Object? acceptable = null,Object? issues = null,Object? blurEffect = freezed,Object? sceneBrightness = freezed,Object? blurred = null,Object? underexposed = null,Object? overexposed = null,Object? corrections = null,Object? measuredOn = freezed,}) {
  return _then(ImageQuality(
blurScore: freezed == blurScore ? _self.blurScore : blurScore // ignore: cast_nullable_to_non_nullable
as double?,brightness: freezed == brightness ? _self.brightness : brightness // ignore: cast_nullable_to_non_nullable
as double?,noise: freezed == noise ? _self.noise : noise // ignore: cast_nullable_to_non_nullable
as double?,acceptable: null == acceptable ? _self.acceptable : acceptable // ignore: cast_nullable_to_non_nullable
as bool,issues: null == issues ? _self.issues : issues // ignore: cast_nullable_to_non_nullable
as List<String>,blurEffect: freezed == blurEffect ? _self.blurEffect : blurEffect // ignore: cast_nullable_to_non_nullable
as double?,sceneBrightness: freezed == sceneBrightness ? _self.sceneBrightness : sceneBrightness // ignore: cast_nullable_to_non_nullable
as double?,blurred: null == blurred ? _self.blurred : blurred // ignore: cast_nullable_to_non_nullable
as bool,underexposed: null == underexposed ? _self.underexposed : underexposed // ignore: cast_nullable_to_non_nullable
as bool,overexposed: null == overexposed ? _self.overexposed : overexposed // ignore: cast_nullable_to_non_nullable
as bool,corrections: null == corrections ? _self.corrections : corrections // ignore: cast_nullable_to_non_nullable
as List<String>,measuredOn: freezed == measuredOn ? _self.measuredOn : measuredOn // ignore: cast_nullable_to_non_nullable
as String?,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double? blurScore,  double? brightness,  double? noise,  bool acceptable,  List<String> issues,  double? blurEffect,  double? sceneBrightness,  bool blurred,  bool underexposed,  bool overexposed,  List<String> corrections,  String? measuredOn)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ImageQuality() when $default != null:
return $default(_that.blurScore,_that.brightness,_that.noise,_that.acceptable,_that.issues,_that.blurEffect,_that.sceneBrightness,_that.blurred,_that.underexposed,_that.overexposed,_that.corrections,_that.measuredOn);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double? blurScore,  double? brightness,  double? noise,  bool acceptable,  List<String> issues,  double? blurEffect,  double? sceneBrightness,  bool blurred,  bool underexposed,  bool overexposed,  List<String> corrections,  String? measuredOn)  $default,) {final _that = this;
switch (_that) {
case _ImageQuality():
return $default(_that.blurScore,_that.brightness,_that.noise,_that.acceptable,_that.issues,_that.blurEffect,_that.sceneBrightness,_that.blurred,_that.underexposed,_that.overexposed,_that.corrections,_that.measuredOn);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double? blurScore,  double? brightness,  double? noise,  bool acceptable,  List<String> issues,  double? blurEffect,  double? sceneBrightness,  bool blurred,  bool underexposed,  bool overexposed,  List<String> corrections,  String? measuredOn)?  $default,) {final _that = this;
switch (_that) {
case _ImageQuality() when $default != null:
return $default(_that.blurScore,_that.brightness,_that.noise,_that.acceptable,_that.issues,_that.blurEffect,_that.sceneBrightness,_that.blurred,_that.underexposed,_that.overexposed,_that.corrections,_that.measuredOn);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ImageQuality implements ImageQuality {
  const _ImageQuality({this.blurScore, this.brightness, this.noise, this.acceptable = false,  List<String> issues = const <String>[], this.blurEffect, this.sceneBrightness, this.blurred = false, this.underexposed = false, this.overexposed = false,  List<String> corrections = const <String>[], this.measuredOn}): _issues = issues,_corrections = corrections;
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

@override final  double? blurEffect;
@override final  double? sceneBrightness;
@override@JsonKey() final  bool blurred;
@override@JsonKey() final  bool underexposed;
@override@JsonKey() final  bool overexposed;
 final  List<String> _corrections;
@override@JsonKey() List<String> get corrections {
  if (_corrections is EqualUnmodifiableListView) return _corrections;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_corrections);
}

@override final  String? measuredOn;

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
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ImageQuality&&(identical(other.blurScore, blurScore) || other.blurScore == blurScore)&&(identical(other.brightness, brightness) || other.brightness == brightness)&&(identical(other.noise, noise) || other.noise == noise)&&(identical(other.acceptable, acceptable) || other.acceptable == acceptable)&&const DeepCollectionEquality().equals(other.issues, _issues)&&(identical(other.blurEffect, blurEffect) || other.blurEffect == blurEffect)&&(identical(other.sceneBrightness, sceneBrightness) || other.sceneBrightness == sceneBrightness)&&(identical(other.blurred, blurred) || other.blurred == blurred)&&(identical(other.underexposed, underexposed) || other.underexposed == underexposed)&&(identical(other.overexposed, overexposed) || other.overexposed == overexposed)&&const DeepCollectionEquality().equals(other.corrections, _corrections)&&(identical(other.measuredOn, measuredOn) || other.measuredOn == measuredOn));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,blurScore,brightness,noise,acceptable,const DeepCollectionEquality().hash(_issues),blurEffect,sceneBrightness,blurred,underexposed,overexposed,const DeepCollectionEquality().hash(_corrections),measuredOn);
}

@override
String toString() {
    return 'ImageQuality(blurScore: $blurScore, brightness: $brightness, noise: $noise, acceptable: $acceptable, issues: $issues, blurEffect: $blurEffect, sceneBrightness: $sceneBrightness, blurred: $blurred, underexposed: $underexposed, overexposed: $overexposed, corrections: $corrections, measuredOn: $measuredOn)';
}


}

/// @nodoc
abstract mixin class _$ImageQualityCopyWith<$Res> implements $ImageQualityCopyWith<$Res> {
  factory _$ImageQualityCopyWith(_ImageQuality value, $Res Function(_ImageQuality) _then) = __$ImageQualityCopyWithImpl;
@override @useResult
$Res call({
 double? blurScore, double? brightness, double? noise, bool acceptable, List<String> issues, double? blurEffect, double? sceneBrightness, bool blurred, bool underexposed, bool overexposed, List<String> corrections, String? measuredOn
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
@override @pragma('vm:prefer-inline') $Res call({Object? blurScore = freezed,Object? brightness = freezed,Object? noise = freezed,Object? acceptable = null,Object? issues = null,Object? blurEffect = freezed,Object? sceneBrightness = freezed,Object? blurred = null,Object? underexposed = null,Object? overexposed = null,Object? corrections = null,Object? measuredOn = freezed,}) {
  return _then(_ImageQuality(
blurScore: freezed == blurScore ? _self.blurScore : blurScore // ignore: cast_nullable_to_non_nullable
as double?,brightness: freezed == brightness ? _self.brightness : brightness // ignore: cast_nullable_to_non_nullable
as double?,noise: freezed == noise ? _self.noise : noise // ignore: cast_nullable_to_non_nullable
as double?,acceptable: null == acceptable ? _self.acceptable : acceptable // ignore: cast_nullable_to_non_nullable
as bool,issues: null == issues ? _self._issues : issues // ignore: cast_nullable_to_non_nullable
as List<String>,blurEffect: freezed == blurEffect ? _self.blurEffect : blurEffect // ignore: cast_nullable_to_non_nullable
as double?,sceneBrightness: freezed == sceneBrightness ? _self.sceneBrightness : sceneBrightness // ignore: cast_nullable_to_non_nullable
as double?,blurred: null == blurred ? _self.blurred : blurred // ignore: cast_nullable_to_non_nullable
as bool,underexposed: null == underexposed ? _self.underexposed : underexposed // ignore: cast_nullable_to_non_nullable
as bool,overexposed: null == overexposed ? _self.overexposed : overexposed // ignore: cast_nullable_to_non_nullable
as bool,corrections: null == corrections ? _self._corrections : corrections // ignore: cast_nullable_to_non_nullable
as List<String>,measuredOn: freezed == measuredOn ? _self.measuredOn : measuredOn // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$AnalysisPlan {

 bool get denoise; bool get enhanceContrast; String get sharpen; String get exposure; String get reason; String get provider;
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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AnalysisPlan&&(identical(other.denoise, _this.denoise) || other.denoise == _this.denoise)&&(identical(other.enhanceContrast, _this.enhanceContrast) || other.enhanceContrast == _this.enhanceContrast)&&(identical(other.sharpen, _this.sharpen) || other.sharpen == _this.sharpen)&&(identical(other.exposure, _this.exposure) || other.exposure == _this.exposure)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.provider, _this.provider) || other.provider == _this.provider));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AnalysisPlan;
  return Object.hash(runtimeType,_this.denoise,_this.enhanceContrast,_this.sharpen,_this.exposure,_this.reason,_this.provider);
}

@override
String toString() {
  final _this = this as AnalysisPlan;
  return 'AnalysisPlan(denoise: ${_this.denoise}, enhanceContrast: ${_this.enhanceContrast}, sharpen: ${_this.sharpen}, exposure: ${_this.exposure}, reason: ${_this.reason}, provider: ${_this.provider})';
}


}

/// @nodoc
abstract mixin class $AnalysisPlanCopyWith<$Res>  {
  factory $AnalysisPlanCopyWith(AnalysisPlan value, $Res Function(AnalysisPlan) _then) = _$AnalysisPlanCopyWithImpl;
@useResult
$Res call({
 bool denoise, bool enhanceContrast, String sharpen, String exposure, String reason, String provider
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
@pragma('vm:prefer-inline') @override $Res call({Object? denoise = null,Object? enhanceContrast = null,Object? sharpen = null,Object? exposure = null,Object? reason = null,Object? provider = null,}) {
  return _then(AnalysisPlan(
denoise: null == denoise ? _self.denoise : denoise // ignore: cast_nullable_to_non_nullable
as bool,enhanceContrast: null == enhanceContrast ? _self.enhanceContrast : enhanceContrast // ignore: cast_nullable_to_non_nullable
as bool,sharpen: null == sharpen ? _self.sharpen : sharpen // ignore: cast_nullable_to_non_nullable
as String,exposure: null == exposure ? _self.exposure : exposure // ignore: cast_nullable_to_non_nullable
as String,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool denoise,  bool enhanceContrast,  String sharpen,  String exposure,  String reason,  String provider)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AnalysisPlan() when $default != null:
return $default(_that.denoise,_that.enhanceContrast,_that.sharpen,_that.exposure,_that.reason,_that.provider);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool denoise,  bool enhanceContrast,  String sharpen,  String exposure,  String reason,  String provider)  $default,) {final _that = this;
switch (_that) {
case _AnalysisPlan():
return $default(_that.denoise,_that.enhanceContrast,_that.sharpen,_that.exposure,_that.reason,_that.provider);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool denoise,  bool enhanceContrast,  String sharpen,  String exposure,  String reason,  String provider)?  $default,) {final _that = this;
switch (_that) {
case _AnalysisPlan() when $default != null:
return $default(_that.denoise,_that.enhanceContrast,_that.sharpen,_that.exposure,_that.reason,_that.provider);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AnalysisPlan implements AnalysisPlan {
  const _AnalysisPlan({this.denoise = false, this.enhanceContrast = false, this.sharpen = 'none', this.exposure = 'none', this.reason = '', this.provider = 'rules'});
  factory _AnalysisPlan.fromJson(Map<String, dynamic> json) => _$AnalysisPlanFromJson(json);

@override@JsonKey() final  bool denoise;
@override@JsonKey() final  bool enhanceContrast;
@override@JsonKey() final  String sharpen;
@override@JsonKey() final  String exposure;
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
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AnalysisPlan&&(identical(other.denoise, denoise) || other.denoise == denoise)&&(identical(other.enhanceContrast, enhanceContrast) || other.enhanceContrast == enhanceContrast)&&(identical(other.sharpen, sharpen) || other.sharpen == sharpen)&&(identical(other.exposure, exposure) || other.exposure == exposure)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.provider, provider) || other.provider == provider));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,denoise,enhanceContrast,sharpen,exposure,reason,provider);
}

@override
String toString() {
    return 'AnalysisPlan(denoise: $denoise, enhanceContrast: $enhanceContrast, sharpen: $sharpen, exposure: $exposure, reason: $reason, provider: $provider)';
}


}

/// @nodoc
abstract mixin class _$AnalysisPlanCopyWith<$Res> implements $AnalysisPlanCopyWith<$Res> {
  factory _$AnalysisPlanCopyWith(_AnalysisPlan value, $Res Function(_AnalysisPlan) _then) = __$AnalysisPlanCopyWithImpl;
@override @useResult
$Res call({
 bool denoise, bool enhanceContrast, String sharpen, String exposure, String reason, String provider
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
@override @pragma('vm:prefer-inline') $Res call({Object? denoise = null,Object? enhanceContrast = null,Object? sharpen = null,Object? exposure = null,Object? reason = null,Object? provider = null,}) {
  return _then(_AnalysisPlan(
denoise: null == denoise ? _self.denoise : denoise // ignore: cast_nullable_to_non_nullable
as bool,enhanceContrast: null == enhanceContrast ? _self.enhanceContrast : enhanceContrast // ignore: cast_nullable_to_non_nullable
as bool,sharpen: null == sharpen ? _self.sharpen : sharpen // ignore: cast_nullable_to_non_nullable
as String,exposure: null == exposure ? _self.exposure : exposure // ignore: cast_nullable_to_non_nullable
as String,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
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
mixin _$Citation {

 String get id; String get title; String get url;
/// Create a copy of Citation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CitationCopyWith<Citation> get copyWith => _$CitationCopyWithImpl<Citation>(this as Citation, _$identity);

  /// Serializes this Citation to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Citation;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Citation&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.url, _this.url) || other.url == _this.url));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Citation;
  return Object.hash(runtimeType,_this.id,_this.title,_this.url);
}

@override
String toString() {
  final _this = this as Citation;
  return 'Citation(id: ${_this.id}, title: ${_this.title}, url: ${_this.url})';
}


}

/// @nodoc
abstract mixin class $CitationCopyWith<$Res>  {
  factory $CitationCopyWith(Citation value, $Res Function(Citation) _then) = _$CitationCopyWithImpl;
@useResult
$Res call({
 String id, String title, String url
});




}
/// @nodoc
class _$CitationCopyWithImpl<$Res>
    implements $CitationCopyWith<$Res> {
  _$CitationCopyWithImpl(this._self, this._then);

  final Citation _self;
  final $Res Function(Citation) _then;

/// Create a copy of Citation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? url = null,}) {
  return _then(Citation(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [Citation].
extension CitationPatterns on Citation {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Citation value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Citation() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Citation value)  $default,){
final _that = this;
switch (_that) {
case _Citation():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Citation value)?  $default,){
final _that = this;
switch (_that) {
case _Citation() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String url)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Citation() when $default != null:
return $default(_that.id,_that.title,_that.url);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String url)  $default,) {final _that = this;
switch (_that) {
case _Citation():
return $default(_that.id,_that.title,_that.url);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String url)?  $default,) {final _that = this;
switch (_that) {
case _Citation() when $default != null:
return $default(_that.id,_that.title,_that.url);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Citation implements Citation {
  const _Citation({this.id = '', this.title = '', this.url = ''});
  factory _Citation.fromJson(Map<String, dynamic> json) => _$CitationFromJson(json);

@override@JsonKey() final  String id;
@override@JsonKey() final  String title;
@override@JsonKey() final  String url;

/// Create a copy of Citation
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CitationCopyWith<_Citation> get copyWith => __$CitationCopyWithImpl<_Citation>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CitationToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Citation&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.url, url) || other.url == url));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,title,url);
}

@override
String toString() {
    return 'Citation(id: $id, title: $title, url: $url)';
}


}

/// @nodoc
abstract mixin class _$CitationCopyWith<$Res> implements $CitationCopyWith<$Res> {
  factory _$CitationCopyWith(_Citation value, $Res Function(_Citation) _then) = __$CitationCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String url
});




}
/// @nodoc
class __$CitationCopyWithImpl<$Res>
    implements _$CitationCopyWith<$Res> {
  __$CitationCopyWithImpl(this._self, this._then);

  final _Citation _self;
  final $Res Function(_Citation) _then;

/// Create a copy of Citation
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? url = null,}) {
  return _then(_Citation(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ShelfLife {

 String get place; String get duration; String? get note; String get source;
/// Create a copy of ShelfLife
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShelfLifeCopyWith<ShelfLife> get copyWith => _$ShelfLifeCopyWithImpl<ShelfLife>(this as ShelfLife, _$identity);

  /// Serializes this ShelfLife to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ShelfLife;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShelfLife&&(identical(other.place, _this.place) || other.place == _this.place)&&(identical(other.duration, _this.duration) || other.duration == _this.duration)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.source, _this.source) || other.source == _this.source));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ShelfLife;
  return Object.hash(runtimeType,_this.place,_this.duration,_this.note,_this.source);
}

@override
String toString() {
  final _this = this as ShelfLife;
  return 'ShelfLife(place: ${_this.place}, duration: ${_this.duration}, note: ${_this.note}, source: ${_this.source})';
}


}

/// @nodoc
abstract mixin class $ShelfLifeCopyWith<$Res>  {
  factory $ShelfLifeCopyWith(ShelfLife value, $Res Function(ShelfLife) _then) = _$ShelfLifeCopyWithImpl;
@useResult
$Res call({
 String place, String duration, String? note, String source
});




}
/// @nodoc
class _$ShelfLifeCopyWithImpl<$Res>
    implements $ShelfLifeCopyWith<$Res> {
  _$ShelfLifeCopyWithImpl(this._self, this._then);

  final ShelfLife _self;
  final $Res Function(ShelfLife) _then;

/// Create a copy of ShelfLife
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? place = null,Object? duration = null,Object? note = freezed,Object? source = null,}) {
  return _then(ShelfLife(
place: null == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as String,duration: null == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as String,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ShelfLife].
extension ShelfLifePatterns on ShelfLife {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShelfLife value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShelfLife() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShelfLife value)  $default,){
final _that = this;
switch (_that) {
case _ShelfLife():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShelfLife value)?  $default,){
final _that = this;
switch (_that) {
case _ShelfLife() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String place,  String duration,  String? note,  String source)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShelfLife() when $default != null:
return $default(_that.place,_that.duration,_that.note,_that.source);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String place,  String duration,  String? note,  String source)  $default,) {final _that = this;
switch (_that) {
case _ShelfLife():
return $default(_that.place,_that.duration,_that.note,_that.source);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String place,  String duration,  String? note,  String source)?  $default,) {final _that = this;
switch (_that) {
case _ShelfLife() when $default != null:
return $default(_that.place,_that.duration,_that.note,_that.source);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ShelfLife implements ShelfLife {
  const _ShelfLife({this.place = '', this.duration = '', this.note, this.source = ''});
  factory _ShelfLife.fromJson(Map<String, dynamic> json) => _$ShelfLifeFromJson(json);

@override@JsonKey() final  String place;
@override@JsonKey() final  String duration;
@override final  String? note;
@override@JsonKey() final  String source;

/// Create a copy of ShelfLife
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShelfLifeCopyWith<_ShelfLife> get copyWith => __$ShelfLifeCopyWithImpl<_ShelfLife>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ShelfLifeToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShelfLife&&(identical(other.place, place) || other.place == place)&&(identical(other.duration, duration) || other.duration == duration)&&(identical(other.note, note) || other.note == note)&&(identical(other.source, source) || other.source == source));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,place,duration,note,source);
}

@override
String toString() {
    return 'ShelfLife(place: $place, duration: $duration, note: $note, source: $source)';
}


}

/// @nodoc
abstract mixin class _$ShelfLifeCopyWith<$Res> implements $ShelfLifeCopyWith<$Res> {
  factory _$ShelfLifeCopyWith(_ShelfLife value, $Res Function(_ShelfLife) _then) = __$ShelfLifeCopyWithImpl;
@override @useResult
$Res call({
 String place, String duration, String? note, String source
});




}
/// @nodoc
class __$ShelfLifeCopyWithImpl<$Res>
    implements _$ShelfLifeCopyWith<$Res> {
  __$ShelfLifeCopyWithImpl(this._self, this._then);

  final _ShelfLife _self;
  final $Res Function(_ShelfLife) _then;

/// Create a copy of ShelfLife
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? place = null,Object? duration = null,Object? note = freezed,Object? source = null,}) {
  return _then(_ShelfLife(
place: null == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as String,duration: null == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as String,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$StorageGuidance {

 String get advice; String? get source; String? get sourceUrl; String? get produce; String? get freshness;@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) AdviceAction? get action; String? get freshnessGuidance; String? get location; List<ShelfLife> get shelfLife; String? get idealTemperature; String? get ethylene; String? get keepApart; List<String> get safety; List<Citation> get citations; String get phrasedBy; String? get knowledgeVersion;@JsonKey(unknownEnumValue: AdviceGrounding.direct) AdviceGrounding get grounding; List<String> get matched;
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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StorageGuidance&&(identical(other.advice, _this.advice) || other.advice == _this.advice)&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.sourceUrl, _this.sourceUrl) || other.sourceUrl == _this.sourceUrl)&&(identical(other.produce, _this.produce) || other.produce == _this.produce)&&(identical(other.freshness, _this.freshness) || other.freshness == _this.freshness)&&(identical(other.action, _this.action) || other.action == _this.action)&&(identical(other.freshnessGuidance, _this.freshnessGuidance) || other.freshnessGuidance == _this.freshnessGuidance)&&(identical(other.location, _this.location) || other.location == _this.location)&&const DeepCollectionEquality().equals(other.shelfLife, _this.shelfLife)&&(identical(other.idealTemperature, _this.idealTemperature) || other.idealTemperature == _this.idealTemperature)&&(identical(other.ethylene, _this.ethylene) || other.ethylene == _this.ethylene)&&(identical(other.keepApart, _this.keepApart) || other.keepApart == _this.keepApart)&&const DeepCollectionEquality().equals(other.safety, _this.safety)&&const DeepCollectionEquality().equals(other.citations, _this.citations)&&(identical(other.phrasedBy, _this.phrasedBy) || other.phrasedBy == _this.phrasedBy)&&(identical(other.knowledgeVersion, _this.knowledgeVersion) || other.knowledgeVersion == _this.knowledgeVersion)&&(identical(other.grounding, _this.grounding) || other.grounding == _this.grounding)&&const DeepCollectionEquality().equals(other.matched, _this.matched));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StorageGuidance;
  return Object.hash(runtimeType,_this.advice,_this.source,_this.sourceUrl,_this.produce,_this.freshness,_this.action,_this.freshnessGuidance,_this.location,const DeepCollectionEquality().hash(_this.shelfLife),_this.idealTemperature,_this.ethylene,_this.keepApart,const DeepCollectionEquality().hash(_this.safety),const DeepCollectionEquality().hash(_this.citations),_this.phrasedBy,_this.knowledgeVersion,_this.grounding,const DeepCollectionEquality().hash(_this.matched));
}

@override
String toString() {
  final _this = this as StorageGuidance;
  return 'StorageGuidance(advice: ${_this.advice}, source: ${_this.source}, sourceUrl: ${_this.sourceUrl}, produce: ${_this.produce}, freshness: ${_this.freshness}, action: ${_this.action}, freshnessGuidance: ${_this.freshnessGuidance}, location: ${_this.location}, shelfLife: ${_this.shelfLife}, idealTemperature: ${_this.idealTemperature}, ethylene: ${_this.ethylene}, keepApart: ${_this.keepApart}, safety: ${_this.safety}, citations: ${_this.citations}, phrasedBy: ${_this.phrasedBy}, knowledgeVersion: ${_this.knowledgeVersion}, grounding: ${_this.grounding}, matched: ${_this.matched})';
}


}

/// @nodoc
abstract mixin class $StorageGuidanceCopyWith<$Res>  {
  factory $StorageGuidanceCopyWith(StorageGuidance value, $Res Function(StorageGuidance) _then) = _$StorageGuidanceCopyWithImpl;
@useResult
$Res call({
 String advice, String? source, String? sourceUrl, String? produce, String? freshness,@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) AdviceAction? action, String? freshnessGuidance, String? location, List<ShelfLife> shelfLife, String? idealTemperature, String? ethylene, String? keepApart, List<String> safety, List<Citation> citations, String phrasedBy, String? knowledgeVersion,@JsonKey(unknownEnumValue: AdviceGrounding.direct) AdviceGrounding grounding, List<String> matched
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
@pragma('vm:prefer-inline') @override $Res call({Object? advice = null,Object? source = freezed,Object? sourceUrl = freezed,Object? produce = freezed,Object? freshness = freezed,Object? action = freezed,Object? freshnessGuidance = freezed,Object? location = freezed,Object? shelfLife = null,Object? idealTemperature = freezed,Object? ethylene = freezed,Object? keepApart = freezed,Object? safety = null,Object? citations = null,Object? phrasedBy = null,Object? knowledgeVersion = freezed,Object? grounding = null,Object? matched = null,}) {
  return _then(StorageGuidance(
advice: null == advice ? _self.advice : advice // ignore: cast_nullable_to_non_nullable
as String,source: freezed == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String?,sourceUrl: freezed == sourceUrl ? _self.sourceUrl : sourceUrl // ignore: cast_nullable_to_non_nullable
as String?,produce: freezed == produce ? _self.produce : produce // ignore: cast_nullable_to_non_nullable
as String?,freshness: freezed == freshness ? _self.freshness : freshness // ignore: cast_nullable_to_non_nullable
as String?,action: freezed == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as AdviceAction?,freshnessGuidance: freezed == freshnessGuidance ? _self.freshnessGuidance : freshnessGuidance // ignore: cast_nullable_to_non_nullable
as String?,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String?,shelfLife: null == shelfLife ? _self.shelfLife : shelfLife // ignore: cast_nullable_to_non_nullable
as List<ShelfLife>,idealTemperature: freezed == idealTemperature ? _self.idealTemperature : idealTemperature // ignore: cast_nullable_to_non_nullable
as String?,ethylene: freezed == ethylene ? _self.ethylene : ethylene // ignore: cast_nullable_to_non_nullable
as String?,keepApart: freezed == keepApart ? _self.keepApart : keepApart // ignore: cast_nullable_to_non_nullable
as String?,safety: null == safety ? _self.safety : safety // ignore: cast_nullable_to_non_nullable
as List<String>,citations: null == citations ? _self.citations : citations // ignore: cast_nullable_to_non_nullable
as List<Citation>,phrasedBy: null == phrasedBy ? _self.phrasedBy : phrasedBy // ignore: cast_nullable_to_non_nullable
as String,knowledgeVersion: freezed == knowledgeVersion ? _self.knowledgeVersion : knowledgeVersion // ignore: cast_nullable_to_non_nullable
as String?,grounding: null == grounding ? _self.grounding : grounding // ignore: cast_nullable_to_non_nullable
as AdviceGrounding,matched: null == matched ? _self.matched : matched // ignore: cast_nullable_to_non_nullable
as List<String>,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String advice,  String? source,  String? sourceUrl,  String? produce,  String? freshness, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  AdviceAction? action,  String? freshnessGuidance,  String? location,  List<ShelfLife> shelfLife,  String? idealTemperature,  String? ethylene,  String? keepApart,  List<String> safety,  List<Citation> citations,  String phrasedBy,  String? knowledgeVersion, @JsonKey(unknownEnumValue: AdviceGrounding.direct)  AdviceGrounding grounding,  List<String> matched)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StorageGuidance() when $default != null:
return $default(_that.advice,_that.source,_that.sourceUrl,_that.produce,_that.freshness,_that.action,_that.freshnessGuidance,_that.location,_that.shelfLife,_that.idealTemperature,_that.ethylene,_that.keepApart,_that.safety,_that.citations,_that.phrasedBy,_that.knowledgeVersion,_that.grounding,_that.matched);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String advice,  String? source,  String? sourceUrl,  String? produce,  String? freshness, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  AdviceAction? action,  String? freshnessGuidance,  String? location,  List<ShelfLife> shelfLife,  String? idealTemperature,  String? ethylene,  String? keepApart,  List<String> safety,  List<Citation> citations,  String phrasedBy,  String? knowledgeVersion, @JsonKey(unknownEnumValue: AdviceGrounding.direct)  AdviceGrounding grounding,  List<String> matched)  $default,) {final _that = this;
switch (_that) {
case _StorageGuidance():
return $default(_that.advice,_that.source,_that.sourceUrl,_that.produce,_that.freshness,_that.action,_that.freshnessGuidance,_that.location,_that.shelfLife,_that.idealTemperature,_that.ethylene,_that.keepApart,_that.safety,_that.citations,_that.phrasedBy,_that.knowledgeVersion,_that.grounding,_that.matched);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String advice,  String? source,  String? sourceUrl,  String? produce,  String? freshness, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  AdviceAction? action,  String? freshnessGuidance,  String? location,  List<ShelfLife> shelfLife,  String? idealTemperature,  String? ethylene,  String? keepApart,  List<String> safety,  List<Citation> citations,  String phrasedBy,  String? knowledgeVersion, @JsonKey(unknownEnumValue: AdviceGrounding.direct)  AdviceGrounding grounding,  List<String> matched)?  $default,) {final _that = this;
switch (_that) {
case _StorageGuidance() when $default != null:
return $default(_that.advice,_that.source,_that.sourceUrl,_that.produce,_that.freshness,_that.action,_that.freshnessGuidance,_that.location,_that.shelfLife,_that.idealTemperature,_that.ethylene,_that.keepApart,_that.safety,_that.citations,_that.phrasedBy,_that.knowledgeVersion,_that.grounding,_that.matched);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StorageGuidance extends StorageGuidance {
  const _StorageGuidance({required this.advice, this.source, this.sourceUrl, this.produce, this.freshness, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) this.action, this.freshnessGuidance, this.location,  List<ShelfLife> shelfLife = const <ShelfLife>[], this.idealTemperature, this.ethylene, this.keepApart,  List<String> safety = const <String>[],  List<Citation> citations = const <Citation>[], this.phrasedBy = 'template', this.knowledgeVersion, @JsonKey(unknownEnumValue: AdviceGrounding.direct) this.grounding = AdviceGrounding.direct,  List<String> matched = const <String>[]}): _shelfLife = shelfLife,_safety = safety,_citations = citations,_matched = matched,super._();
  factory _StorageGuidance.fromJson(Map<String, dynamic> json) => _$StorageGuidanceFromJson(json);

@override final  String advice;
@override final  String? source;
@override final  String? sourceUrl;
@override final  String? produce;
@override final  String? freshness;
@override@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) final  AdviceAction? action;
@override final  String? freshnessGuidance;
@override final  String? location;
 final  List<ShelfLife> _shelfLife;
@override@JsonKey() List<ShelfLife> get shelfLife {
  if (_shelfLife is EqualUnmodifiableListView) return _shelfLife;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_shelfLife);
}

@override final  String? idealTemperature;
@override final  String? ethylene;
@override final  String? keepApart;
 final  List<String> _safety;
@override@JsonKey() List<String> get safety {
  if (_safety is EqualUnmodifiableListView) return _safety;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_safety);
}

 final  List<Citation> _citations;
@override@JsonKey() List<Citation> get citations {
  if (_citations is EqualUnmodifiableListView) return _citations;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_citations);
}

@override@JsonKey() final  String phrasedBy;
@override final  String? knowledgeVersion;
@override@JsonKey(unknownEnumValue: AdviceGrounding.direct) final  AdviceGrounding grounding;
 final  List<String> _matched;
@override@JsonKey() List<String> get matched {
  if (_matched is EqualUnmodifiableListView) return _matched;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_matched);
}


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
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StorageGuidance&&(identical(other.advice, advice) || other.advice == advice)&&(identical(other.source, source) || other.source == source)&&(identical(other.sourceUrl, sourceUrl) || other.sourceUrl == sourceUrl)&&(identical(other.produce, produce) || other.produce == produce)&&(identical(other.freshness, freshness) || other.freshness == freshness)&&(identical(other.action, action) || other.action == action)&&(identical(other.freshnessGuidance, freshnessGuidance) || other.freshnessGuidance == freshnessGuidance)&&(identical(other.location, location) || other.location == location)&&const DeepCollectionEquality().equals(other.shelfLife, _shelfLife)&&(identical(other.idealTemperature, idealTemperature) || other.idealTemperature == idealTemperature)&&(identical(other.ethylene, ethylene) || other.ethylene == ethylene)&&(identical(other.keepApart, keepApart) || other.keepApart == keepApart)&&const DeepCollectionEquality().equals(other.safety, _safety)&&const DeepCollectionEquality().equals(other.citations, _citations)&&(identical(other.phrasedBy, phrasedBy) || other.phrasedBy == phrasedBy)&&(identical(other.knowledgeVersion, knowledgeVersion) || other.knowledgeVersion == knowledgeVersion)&&(identical(other.grounding, grounding) || other.grounding == grounding)&&const DeepCollectionEquality().equals(other.matched, _matched));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,advice,source,sourceUrl,produce,freshness,action,freshnessGuidance,location,const DeepCollectionEquality().hash(_shelfLife),idealTemperature,ethylene,keepApart,const DeepCollectionEquality().hash(_safety),const DeepCollectionEquality().hash(_citations),phrasedBy,knowledgeVersion,grounding,const DeepCollectionEquality().hash(_matched));
}

@override
String toString() {
    return 'StorageGuidance(advice: $advice, source: $source, sourceUrl: $sourceUrl, produce: $produce, freshness: $freshness, action: $action, freshnessGuidance: $freshnessGuidance, location: $location, shelfLife: $shelfLife, idealTemperature: $idealTemperature, ethylene: $ethylene, keepApart: $keepApart, safety: $safety, citations: $citations, phrasedBy: $phrasedBy, knowledgeVersion: $knowledgeVersion, grounding: $grounding, matched: $matched)';
}


}

/// @nodoc
abstract mixin class _$StorageGuidanceCopyWith<$Res> implements $StorageGuidanceCopyWith<$Res> {
  factory _$StorageGuidanceCopyWith(_StorageGuidance value, $Res Function(_StorageGuidance) _then) = __$StorageGuidanceCopyWithImpl;
@override @useResult
$Res call({
 String advice, String? source, String? sourceUrl, String? produce, String? freshness,@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) AdviceAction? action, String? freshnessGuidance, String? location, List<ShelfLife> shelfLife, String? idealTemperature, String? ethylene, String? keepApart, List<String> safety, List<Citation> citations, String phrasedBy, String? knowledgeVersion,@JsonKey(unknownEnumValue: AdviceGrounding.direct) AdviceGrounding grounding, List<String> matched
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
@override @pragma('vm:prefer-inline') $Res call({Object? advice = null,Object? source = freezed,Object? sourceUrl = freezed,Object? produce = freezed,Object? freshness = freezed,Object? action = freezed,Object? freshnessGuidance = freezed,Object? location = freezed,Object? shelfLife = null,Object? idealTemperature = freezed,Object? ethylene = freezed,Object? keepApart = freezed,Object? safety = null,Object? citations = null,Object? phrasedBy = null,Object? knowledgeVersion = freezed,Object? grounding = null,Object? matched = null,}) {
  return _then(_StorageGuidance(
advice: null == advice ? _self.advice : advice // ignore: cast_nullable_to_non_nullable
as String,source: freezed == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String?,sourceUrl: freezed == sourceUrl ? _self.sourceUrl : sourceUrl // ignore: cast_nullable_to_non_nullable
as String?,produce: freezed == produce ? _self.produce : produce // ignore: cast_nullable_to_non_nullable
as String?,freshness: freezed == freshness ? _self.freshness : freshness // ignore: cast_nullable_to_non_nullable
as String?,action: freezed == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as AdviceAction?,freshnessGuidance: freezed == freshnessGuidance ? _self.freshnessGuidance : freshnessGuidance // ignore: cast_nullable_to_non_nullable
as String?,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String?,shelfLife: null == shelfLife ? _self._shelfLife : shelfLife // ignore: cast_nullable_to_non_nullable
as List<ShelfLife>,idealTemperature: freezed == idealTemperature ? _self.idealTemperature : idealTemperature // ignore: cast_nullable_to_non_nullable
as String?,ethylene: freezed == ethylene ? _self.ethylene : ethylene // ignore: cast_nullable_to_non_nullable
as String?,keepApart: freezed == keepApart ? _self.keepApart : keepApart // ignore: cast_nullable_to_non_nullable
as String?,safety: null == safety ? _self._safety : safety // ignore: cast_nullable_to_non_nullable
as List<String>,citations: null == citations ? _self._citations : citations // ignore: cast_nullable_to_non_nullable
as List<Citation>,phrasedBy: null == phrasedBy ? _self.phrasedBy : phrasedBy // ignore: cast_nullable_to_non_nullable
as String,knowledgeVersion: freezed == knowledgeVersion ? _self.knowledgeVersion : knowledgeVersion // ignore: cast_nullable_to_non_nullable
as String?,grounding: null == grounding ? _self.grounding : grounding // ignore: cast_nullable_to_non_nullable
as AdviceGrounding,matched: null == matched ? _self._matched : matched // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}


/// @nodoc
mixin _$SpoilageRegion {

 double get x; double get y; double get width; double get height; double get areaPercent; double get modelEvidence;
/// Create a copy of SpoilageRegion
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SpoilageRegionCopyWith<SpoilageRegion> get copyWith => _$SpoilageRegionCopyWithImpl<SpoilageRegion>(this as SpoilageRegion, _$identity);

  /// Serializes this SpoilageRegion to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SpoilageRegion;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SpoilageRegion&&(identical(other.x, _this.x) || other.x == _this.x)&&(identical(other.y, _this.y) || other.y == _this.y)&&(identical(other.width, _this.width) || other.width == _this.width)&&(identical(other.height, _this.height) || other.height == _this.height)&&(identical(other.areaPercent, _this.areaPercent) || other.areaPercent == _this.areaPercent)&&(identical(other.modelEvidence, _this.modelEvidence) || other.modelEvidence == _this.modelEvidence));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SpoilageRegion;
  return Object.hash(runtimeType,_this.x,_this.y,_this.width,_this.height,_this.areaPercent,_this.modelEvidence);
}

@override
String toString() {
  final _this = this as SpoilageRegion;
  return 'SpoilageRegion(x: ${_this.x}, y: ${_this.y}, width: ${_this.width}, height: ${_this.height}, areaPercent: ${_this.areaPercent}, modelEvidence: ${_this.modelEvidence})';
}


}

/// @nodoc
abstract mixin class $SpoilageRegionCopyWith<$Res>  {
  factory $SpoilageRegionCopyWith(SpoilageRegion value, $Res Function(SpoilageRegion) _then) = _$SpoilageRegionCopyWithImpl;
@useResult
$Res call({
 double x, double y, double width, double height, double areaPercent, double modelEvidence
});




}
/// @nodoc
class _$SpoilageRegionCopyWithImpl<$Res>
    implements $SpoilageRegionCopyWith<$Res> {
  _$SpoilageRegionCopyWithImpl(this._self, this._then);

  final SpoilageRegion _self;
  final $Res Function(SpoilageRegion) _then;

/// Create a copy of SpoilageRegion
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? x = null,Object? y = null,Object? width = null,Object? height = null,Object? areaPercent = null,Object? modelEvidence = null,}) {
  return _then(SpoilageRegion(
x: null == x ? _self.x : x // ignore: cast_nullable_to_non_nullable
as double,y: null == y ? _self.y : y // ignore: cast_nullable_to_non_nullable
as double,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as double,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as double,areaPercent: null == areaPercent ? _self.areaPercent : areaPercent // ignore: cast_nullable_to_non_nullable
as double,modelEvidence: null == modelEvidence ? _self.modelEvidence : modelEvidence // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [SpoilageRegion].
extension SpoilageRegionPatterns on SpoilageRegion {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SpoilageRegion value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SpoilageRegion() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SpoilageRegion value)  $default,){
final _that = this;
switch (_that) {
case _SpoilageRegion():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SpoilageRegion value)?  $default,){
final _that = this;
switch (_that) {
case _SpoilageRegion() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double x,  double y,  double width,  double height,  double areaPercent,  double modelEvidence)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SpoilageRegion() when $default != null:
return $default(_that.x,_that.y,_that.width,_that.height,_that.areaPercent,_that.modelEvidence);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double x,  double y,  double width,  double height,  double areaPercent,  double modelEvidence)  $default,) {final _that = this;
switch (_that) {
case _SpoilageRegion():
return $default(_that.x,_that.y,_that.width,_that.height,_that.areaPercent,_that.modelEvidence);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double x,  double y,  double width,  double height,  double areaPercent,  double modelEvidence)?  $default,) {final _that = this;
switch (_that) {
case _SpoilageRegion() when $default != null:
return $default(_that.x,_that.y,_that.width,_that.height,_that.areaPercent,_that.modelEvidence);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SpoilageRegion implements SpoilageRegion {
  const _SpoilageRegion({this.x = 0, this.y = 0, this.width = 0, this.height = 0, this.areaPercent = 0, this.modelEvidence = 0});
  factory _SpoilageRegion.fromJson(Map<String, dynamic> json) => _$SpoilageRegionFromJson(json);

@override@JsonKey() final  double x;
@override@JsonKey() final  double y;
@override@JsonKey() final  double width;
@override@JsonKey() final  double height;
@override@JsonKey() final  double areaPercent;
@override@JsonKey() final  double modelEvidence;

/// Create a copy of SpoilageRegion
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SpoilageRegionCopyWith<_SpoilageRegion> get copyWith => __$SpoilageRegionCopyWithImpl<_SpoilageRegion>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SpoilageRegionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SpoilageRegion&&(identical(other.x, x) || other.x == x)&&(identical(other.y, y) || other.y == y)&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height)&&(identical(other.areaPercent, areaPercent) || other.areaPercent == areaPercent)&&(identical(other.modelEvidence, modelEvidence) || other.modelEvidence == modelEvidence));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,x,y,width,height,areaPercent,modelEvidence);
}

@override
String toString() {
    return 'SpoilageRegion(x: $x, y: $y, width: $width, height: $height, areaPercent: $areaPercent, modelEvidence: $modelEvidence)';
}


}

/// @nodoc
abstract mixin class _$SpoilageRegionCopyWith<$Res> implements $SpoilageRegionCopyWith<$Res> {
  factory _$SpoilageRegionCopyWith(_SpoilageRegion value, $Res Function(_SpoilageRegion) _then) = __$SpoilageRegionCopyWithImpl;
@override @useResult
$Res call({
 double x, double y, double width, double height, double areaPercent, double modelEvidence
});




}
/// @nodoc
class __$SpoilageRegionCopyWithImpl<$Res>
    implements _$SpoilageRegionCopyWith<$Res> {
  __$SpoilageRegionCopyWithImpl(this._self, this._then);

  final _SpoilageRegion _self;
  final $Res Function(_SpoilageRegion) _then;

/// Create a copy of SpoilageRegion
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? x = null,Object? y = null,Object? width = null,Object? height = null,Object? areaPercent = null,Object? modelEvidence = null,}) {
  return _then(_SpoilageRegion(
x: null == x ? _self.x : x // ignore: cast_nullable_to_non_nullable
as double,y: null == y ? _self.y : y // ignore: cast_nullable_to_non_nullable
as double,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as double,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as double,areaPercent: null == areaPercent ? _self.areaPercent : areaPercent // ignore: cast_nullable_to_non_nullable
as double,modelEvidence: null == modelEvidence ? _self.modelEvidence : modelEvidence // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}


/// @nodoc
mixin _$SpoilageMap {

 String get method; String get target; String get overlay; int get width; int get height; double get baselineScore; double get peakEvidence;/// Null when the produce could not be separated from the background.
 double? get affectedAreaPercent; List<SpoilageRegion> get regions; String get legend; List<String> get notes;
/// Create a copy of SpoilageMap
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SpoilageMapCopyWith<SpoilageMap> get copyWith => _$SpoilageMapCopyWithImpl<SpoilageMap>(this as SpoilageMap, _$identity);

  /// Serializes this SpoilageMap to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SpoilageMap;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SpoilageMap&&(identical(other.method, _this.method) || other.method == _this.method)&&(identical(other.target, _this.target) || other.target == _this.target)&&(identical(other.overlay, _this.overlay) || other.overlay == _this.overlay)&&(identical(other.width, _this.width) || other.width == _this.width)&&(identical(other.height, _this.height) || other.height == _this.height)&&(identical(other.baselineScore, _this.baselineScore) || other.baselineScore == _this.baselineScore)&&(identical(other.peakEvidence, _this.peakEvidence) || other.peakEvidence == _this.peakEvidence)&&(identical(other.affectedAreaPercent, _this.affectedAreaPercent) || other.affectedAreaPercent == _this.affectedAreaPercent)&&const DeepCollectionEquality().equals(other.regions, _this.regions)&&(identical(other.legend, _this.legend) || other.legend == _this.legend)&&const DeepCollectionEquality().equals(other.notes, _this.notes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SpoilageMap;
  return Object.hash(runtimeType,_this.method,_this.target,_this.overlay,_this.width,_this.height,_this.baselineScore,_this.peakEvidence,_this.affectedAreaPercent,const DeepCollectionEquality().hash(_this.regions),_this.legend,const DeepCollectionEquality().hash(_this.notes));
}

@override
String toString() {
  final _this = this as SpoilageMap;
  return 'SpoilageMap(method: ${_this.method}, target: ${_this.target}, overlay: ${_this.overlay}, width: ${_this.width}, height: ${_this.height}, baselineScore: ${_this.baselineScore}, peakEvidence: ${_this.peakEvidence}, affectedAreaPercent: ${_this.affectedAreaPercent}, regions: ${_this.regions}, legend: ${_this.legend}, notes: ${_this.notes})';
}


}

/// @nodoc
abstract mixin class $SpoilageMapCopyWith<$Res>  {
  factory $SpoilageMapCopyWith(SpoilageMap value, $Res Function(SpoilageMap) _then) = _$SpoilageMapCopyWithImpl;
@useResult
$Res call({
 String method, String target, String overlay, int width, int height, double baselineScore, double peakEvidence, double? affectedAreaPercent, List<SpoilageRegion> regions, String legend, List<String> notes
});




}
/// @nodoc
class _$SpoilageMapCopyWithImpl<$Res>
    implements $SpoilageMapCopyWith<$Res> {
  _$SpoilageMapCopyWithImpl(this._self, this._then);

  final SpoilageMap _self;
  final $Res Function(SpoilageMap) _then;

/// Create a copy of SpoilageMap
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? method = null,Object? target = null,Object? overlay = null,Object? width = null,Object? height = null,Object? baselineScore = null,Object? peakEvidence = null,Object? affectedAreaPercent = freezed,Object? regions = null,Object? legend = null,Object? notes = null,}) {
  return _then(SpoilageMap(
method: null == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as String,target: null == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as String,overlay: null == overlay ? _self.overlay : overlay // ignore: cast_nullable_to_non_nullable
as String,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,baselineScore: null == baselineScore ? _self.baselineScore : baselineScore // ignore: cast_nullable_to_non_nullable
as double,peakEvidence: null == peakEvidence ? _self.peakEvidence : peakEvidence // ignore: cast_nullable_to_non_nullable
as double,affectedAreaPercent: freezed == affectedAreaPercent ? _self.affectedAreaPercent : affectedAreaPercent // ignore: cast_nullable_to_non_nullable
as double?,regions: null == regions ? _self.regions : regions // ignore: cast_nullable_to_non_nullable
as List<SpoilageRegion>,legend: null == legend ? _self.legend : legend // ignore: cast_nullable_to_non_nullable
as String,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [SpoilageMap].
extension SpoilageMapPatterns on SpoilageMap {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SpoilageMap value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SpoilageMap() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SpoilageMap value)  $default,){
final _that = this;
switch (_that) {
case _SpoilageMap():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SpoilageMap value)?  $default,){
final _that = this;
switch (_that) {
case _SpoilageMap() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String method,  String target,  String overlay,  int width,  int height,  double baselineScore,  double peakEvidence,  double? affectedAreaPercent,  List<SpoilageRegion> regions,  String legend,  List<String> notes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SpoilageMap() when $default != null:
return $default(_that.method,_that.target,_that.overlay,_that.width,_that.height,_that.baselineScore,_that.peakEvidence,_that.affectedAreaPercent,_that.regions,_that.legend,_that.notes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String method,  String target,  String overlay,  int width,  int height,  double baselineScore,  double peakEvidence,  double? affectedAreaPercent,  List<SpoilageRegion> regions,  String legend,  List<String> notes)  $default,) {final _that = this;
switch (_that) {
case _SpoilageMap():
return $default(_that.method,_that.target,_that.overlay,_that.width,_that.height,_that.baselineScore,_that.peakEvidence,_that.affectedAreaPercent,_that.regions,_that.legend,_that.notes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String method,  String target,  String overlay,  int width,  int height,  double baselineScore,  double peakEvidence,  double? affectedAreaPercent,  List<SpoilageRegion> regions,  String legend,  List<String> notes)?  $default,) {final _that = this;
switch (_that) {
case _SpoilageMap() when $default != null:
return $default(_that.method,_that.target,_that.overlay,_that.width,_that.height,_that.baselineScore,_that.peakEvidence,_that.affectedAreaPercent,_that.regions,_that.legend,_that.notes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SpoilageMap extends SpoilageMap {
  const _SpoilageMap({this.method = '', this.target = 'Semi-fresh or Rotten', required this.overlay, this.width = 0, this.height = 0, this.baselineScore = 0, this.peakEvidence = 0, this.affectedAreaPercent,  List<SpoilageRegion> regions = const <SpoilageRegion>[], this.legend = '',  List<String> notes = const <String>[]}): _regions = regions,_notes = notes,super._();
  factory _SpoilageMap.fromJson(Map<String, dynamic> json) => _$SpoilageMapFromJson(json);

@override@JsonKey() final  String method;
@override@JsonKey() final  String target;
@override final  String overlay;
@override@JsonKey() final  int width;
@override@JsonKey() final  int height;
@override@JsonKey() final  double baselineScore;
@override@JsonKey() final  double peakEvidence;
/// Null when the produce could not be separated from the background.
@override final  double? affectedAreaPercent;
 final  List<SpoilageRegion> _regions;
@override@JsonKey() List<SpoilageRegion> get regions {
  if (_regions is EqualUnmodifiableListView) return _regions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_regions);
}

@override@JsonKey() final  String legend;
 final  List<String> _notes;
@override@JsonKey() List<String> get notes {
  if (_notes is EqualUnmodifiableListView) return _notes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_notes);
}


/// Create a copy of SpoilageMap
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SpoilageMapCopyWith<_SpoilageMap> get copyWith => __$SpoilageMapCopyWithImpl<_SpoilageMap>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SpoilageMapToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SpoilageMap&&(identical(other.method, method) || other.method == method)&&(identical(other.target, target) || other.target == target)&&(identical(other.overlay, overlay) || other.overlay == overlay)&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height)&&(identical(other.baselineScore, baselineScore) || other.baselineScore == baselineScore)&&(identical(other.peakEvidence, peakEvidence) || other.peakEvidence == peakEvidence)&&(identical(other.affectedAreaPercent, affectedAreaPercent) || other.affectedAreaPercent == affectedAreaPercent)&&const DeepCollectionEquality().equals(other.regions, _regions)&&(identical(other.legend, legend) || other.legend == legend)&&const DeepCollectionEquality().equals(other.notes, _notes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,method,target,overlay,width,height,baselineScore,peakEvidence,affectedAreaPercent,const DeepCollectionEquality().hash(_regions),legend,const DeepCollectionEquality().hash(_notes));
}

@override
String toString() {
    return 'SpoilageMap(method: $method, target: $target, overlay: $overlay, width: $width, height: $height, baselineScore: $baselineScore, peakEvidence: $peakEvidence, affectedAreaPercent: $affectedAreaPercent, regions: $regions, legend: $legend, notes: $notes)';
}


}

/// @nodoc
abstract mixin class _$SpoilageMapCopyWith<$Res> implements $SpoilageMapCopyWith<$Res> {
  factory _$SpoilageMapCopyWith(_SpoilageMap value, $Res Function(_SpoilageMap) _then) = __$SpoilageMapCopyWithImpl;
@override @useResult
$Res call({
 String method, String target, String overlay, int width, int height, double baselineScore, double peakEvidence, double? affectedAreaPercent, List<SpoilageRegion> regions, String legend, List<String> notes
});




}
/// @nodoc
class __$SpoilageMapCopyWithImpl<$Res>
    implements _$SpoilageMapCopyWith<$Res> {
  __$SpoilageMapCopyWithImpl(this._self, this._then);

  final _SpoilageMap _self;
  final $Res Function(_SpoilageMap) _then;

/// Create a copy of SpoilageMap
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? method = null,Object? target = null,Object? overlay = null,Object? width = null,Object? height = null,Object? baselineScore = null,Object? peakEvidence = null,Object? affectedAreaPercent = freezed,Object? regions = null,Object? legend = null,Object? notes = null,}) {
  return _then(_SpoilageMap(
method: null == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as String,target: null == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as String,overlay: null == overlay ? _self.overlay : overlay // ignore: cast_nullable_to_non_nullable
as String,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,baselineScore: null == baselineScore ? _self.baselineScore : baselineScore // ignore: cast_nullable_to_non_nullable
as double,peakEvidence: null == peakEvidence ? _self.peakEvidence : peakEvidence // ignore: cast_nullable_to_non_nullable
as double,affectedAreaPercent: freezed == affectedAreaPercent ? _self.affectedAreaPercent : affectedAreaPercent // ignore: cast_nullable_to_non_nullable
as double?,regions: null == regions ? _self._regions : regions // ignore: cast_nullable_to_non_nullable
as List<SpoilageRegion>,legend: null == legend ? _self.legend : legend // ignore: cast_nullable_to_non_nullable
as String,notes: null == notes ? _self._notes : notes // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}


/// @nodoc
mixin _$AgentStep {

 int get attempt; AnalysisPlan get plan; Prediction? get prediction;@JsonKey(unknownEnumValue: AgentOutcome.uncertain) AgentOutcome get outcome; List<String> get failedChecks; bool get selected; ImageQuality? get qualityAfter;
/// Create a copy of AgentStep
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgentStepCopyWith<AgentStep> get copyWith => _$AgentStepCopyWithImpl<AgentStep>(this as AgentStep, _$identity);

  /// Serializes this AgentStep to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AgentStep;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AgentStep&&(identical(other.attempt, _this.attempt) || other.attempt == _this.attempt)&&(identical(other.plan, _this.plan) || other.plan == _this.plan)&&(identical(other.prediction, _this.prediction) || other.prediction == _this.prediction)&&(identical(other.outcome, _this.outcome) || other.outcome == _this.outcome)&&const DeepCollectionEquality().equals(other.failedChecks, _this.failedChecks)&&(identical(other.selected, _this.selected) || other.selected == _this.selected)&&(identical(other.qualityAfter, _this.qualityAfter) || other.qualityAfter == _this.qualityAfter));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AgentStep;
  return Object.hash(runtimeType,_this.attempt,_this.plan,_this.prediction,_this.outcome,const DeepCollectionEquality().hash(_this.failedChecks),_this.selected,_this.qualityAfter);
}

@override
String toString() {
  final _this = this as AgentStep;
  return 'AgentStep(attempt: ${_this.attempt}, plan: ${_this.plan}, prediction: ${_this.prediction}, outcome: ${_this.outcome}, failedChecks: ${_this.failedChecks}, selected: ${_this.selected}, qualityAfter: ${_this.qualityAfter})';
}


}

/// @nodoc
abstract mixin class $AgentStepCopyWith<$Res>  {
  factory $AgentStepCopyWith(AgentStep value, $Res Function(AgentStep) _then) = _$AgentStepCopyWithImpl;
@useResult
$Res call({
 int attempt, AnalysisPlan plan, Prediction? prediction,@JsonKey(unknownEnumValue: AgentOutcome.uncertain) AgentOutcome outcome, List<String> failedChecks, bool selected, ImageQuality? qualityAfter
});


$AnalysisPlanCopyWith<$Res> get plan;$PredictionCopyWith<$Res>? get prediction;$ImageQualityCopyWith<$Res>? get qualityAfter;

}
/// @nodoc
class _$AgentStepCopyWithImpl<$Res>
    implements $AgentStepCopyWith<$Res> {
  _$AgentStepCopyWithImpl(this._self, this._then);

  final AgentStep _self;
  final $Res Function(AgentStep) _then;

/// Create a copy of AgentStep
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? attempt = null,Object? plan = null,Object? prediction = freezed,Object? outcome = null,Object? failedChecks = null,Object? selected = null,Object? qualityAfter = freezed,}) {
  return _then(AgentStep(
attempt: null == attempt ? _self.attempt : attempt // ignore: cast_nullable_to_non_nullable
as int,plan: null == plan ? _self.plan : plan // ignore: cast_nullable_to_non_nullable
as AnalysisPlan,prediction: freezed == prediction ? _self.prediction : prediction // ignore: cast_nullable_to_non_nullable
as Prediction?,outcome: null == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
as AgentOutcome,failedChecks: null == failedChecks ? _self.failedChecks : failedChecks // ignore: cast_nullable_to_non_nullable
as List<String>,selected: null == selected ? _self.selected : selected // ignore: cast_nullable_to_non_nullable
as bool,qualityAfter: freezed == qualityAfter ? _self.qualityAfter : qualityAfter // ignore: cast_nullable_to_non_nullable
as ImageQuality?,
  ));
}
/// Create a copy of AgentStep
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AnalysisPlanCopyWith<$Res> get plan {
  
  return $AnalysisPlanCopyWith<$Res>(_self.plan, (value) {
    return _then(_self.copyWith(plan: value));
  });
}/// Create a copy of AgentStep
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
}/// Create a copy of AgentStep
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ImageQualityCopyWith<$Res>? get qualityAfter {
    if (_self.qualityAfter == null) {
    return null;
  }

  return $ImageQualityCopyWith<$Res>(_self.qualityAfter!, (value) {
    return _then(_self.copyWith(qualityAfter: value));
  });
}
}


/// Adds pattern-matching-related methods to [AgentStep].
extension AgentStepPatterns on AgentStep {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AgentStep value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AgentStep() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AgentStep value)  $default,){
final _that = this;
switch (_that) {
case _AgentStep():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AgentStep value)?  $default,){
final _that = this;
switch (_that) {
case _AgentStep() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int attempt,  AnalysisPlan plan,  Prediction? prediction, @JsonKey(unknownEnumValue: AgentOutcome.uncertain)  AgentOutcome outcome,  List<String> failedChecks,  bool selected,  ImageQuality? qualityAfter)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AgentStep() when $default != null:
return $default(_that.attempt,_that.plan,_that.prediction,_that.outcome,_that.failedChecks,_that.selected,_that.qualityAfter);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int attempt,  AnalysisPlan plan,  Prediction? prediction, @JsonKey(unknownEnumValue: AgentOutcome.uncertain)  AgentOutcome outcome,  List<String> failedChecks,  bool selected,  ImageQuality? qualityAfter)  $default,) {final _that = this;
switch (_that) {
case _AgentStep():
return $default(_that.attempt,_that.plan,_that.prediction,_that.outcome,_that.failedChecks,_that.selected,_that.qualityAfter);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int attempt,  AnalysisPlan plan,  Prediction? prediction, @JsonKey(unknownEnumValue: AgentOutcome.uncertain)  AgentOutcome outcome,  List<String> failedChecks,  bool selected,  ImageQuality? qualityAfter)?  $default,) {final _that = this;
switch (_that) {
case _AgentStep() when $default != null:
return $default(_that.attempt,_that.plan,_that.prediction,_that.outcome,_that.failedChecks,_that.selected,_that.qualityAfter);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AgentStep extends AgentStep {
  const _AgentStep({this.attempt = 1, this.plan = const AnalysisPlan(), this.prediction, @JsonKey(unknownEnumValue: AgentOutcome.uncertain) this.outcome = AgentOutcome.uncertain,  List<String> failedChecks = const <String>[], this.selected = false, this.qualityAfter}): _failedChecks = failedChecks,super._();
  factory _AgentStep.fromJson(Map<String, dynamic> json) => _$AgentStepFromJson(json);

@override@JsonKey() final  int attempt;
@override@JsonKey() final  AnalysisPlan plan;
@override final  Prediction? prediction;
@override@JsonKey(unknownEnumValue: AgentOutcome.uncertain) final  AgentOutcome outcome;
 final  List<String> _failedChecks;
@override@JsonKey() List<String> get failedChecks {
  if (_failedChecks is EqualUnmodifiableListView) return _failedChecks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_failedChecks);
}

@override@JsonKey() final  bool selected;
@override final  ImageQuality? qualityAfter;

/// Create a copy of AgentStep
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AgentStepCopyWith<_AgentStep> get copyWith => __$AgentStepCopyWithImpl<_AgentStep>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AgentStepToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AgentStep&&(identical(other.attempt, attempt) || other.attempt == attempt)&&(identical(other.plan, plan) || other.plan == plan)&&(identical(other.prediction, prediction) || other.prediction == prediction)&&(identical(other.outcome, outcome) || other.outcome == outcome)&&const DeepCollectionEquality().equals(other.failedChecks, _failedChecks)&&(identical(other.selected, selected) || other.selected == selected)&&(identical(other.qualityAfter, qualityAfter) || other.qualityAfter == qualityAfter));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,attempt,plan,prediction,outcome,const DeepCollectionEquality().hash(_failedChecks),selected,qualityAfter);
}

@override
String toString() {
    return 'AgentStep(attempt: $attempt, plan: $plan, prediction: $prediction, outcome: $outcome, failedChecks: $failedChecks, selected: $selected, qualityAfter: $qualityAfter)';
}


}

/// @nodoc
abstract mixin class _$AgentStepCopyWith<$Res> implements $AgentStepCopyWith<$Res> {
  factory _$AgentStepCopyWith(_AgentStep value, $Res Function(_AgentStep) _then) = __$AgentStepCopyWithImpl;
@override @useResult
$Res call({
 int attempt, AnalysisPlan plan, Prediction? prediction,@JsonKey(unknownEnumValue: AgentOutcome.uncertain) AgentOutcome outcome, List<String> failedChecks, bool selected, ImageQuality? qualityAfter
});


@override $AnalysisPlanCopyWith<$Res> get plan;@override $PredictionCopyWith<$Res>? get prediction;@override $ImageQualityCopyWith<$Res>? get qualityAfter;

}
/// @nodoc
class __$AgentStepCopyWithImpl<$Res>
    implements _$AgentStepCopyWith<$Res> {
  __$AgentStepCopyWithImpl(this._self, this._then);

  final _AgentStep _self;
  final $Res Function(_AgentStep) _then;

/// Create a copy of AgentStep
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? attempt = null,Object? plan = null,Object? prediction = freezed,Object? outcome = null,Object? failedChecks = null,Object? selected = null,Object? qualityAfter = freezed,}) {
  return _then(_AgentStep(
attempt: null == attempt ? _self.attempt : attempt // ignore: cast_nullable_to_non_nullable
as int,plan: null == plan ? _self.plan : plan // ignore: cast_nullable_to_non_nullable
as AnalysisPlan,prediction: freezed == prediction ? _self.prediction : prediction // ignore: cast_nullable_to_non_nullable
as Prediction?,outcome: null == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
as AgentOutcome,failedChecks: null == failedChecks ? _self._failedChecks : failedChecks // ignore: cast_nullable_to_non_nullable
as List<String>,selected: null == selected ? _self.selected : selected // ignore: cast_nullable_to_non_nullable
as bool,qualityAfter: freezed == qualityAfter ? _self.qualityAfter : qualityAfter // ignore: cast_nullable_to_non_nullable
as ImageQuality?,
  ));
}

/// Create a copy of AgentStep
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AnalysisPlanCopyWith<$Res> get plan {
  
  return $AnalysisPlanCopyWith<$Res>(_self.plan, (value) {
    return _then(_self.copyWith(plan: value));
  });
}/// Create a copy of AgentStep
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
}/// Create a copy of AgentStep
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ImageQualityCopyWith<$Res>? get qualityAfter {
    if (_self.qualityAfter == null) {
    return null;
  }

  return $ImageQualityCopyWith<$Res>(_self.qualityAfter!, (value) {
    return _then(_self.copyWith(qualityAfter: value));
  });
}
}


/// @nodoc
mixin _$OpenSetCheck {

 bool get supported; String get rule; double? get clipScore; String? get clipLabel; double? get clipThreshold; double? get oodDistance; double? get oodThreshold; List<String> get reasons;
/// Create a copy of OpenSetCheck
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OpenSetCheckCopyWith<OpenSetCheck> get copyWith => _$OpenSetCheckCopyWithImpl<OpenSetCheck>(this as OpenSetCheck, _$identity);

  /// Serializes this OpenSetCheck to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OpenSetCheck;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OpenSetCheck&&(identical(other.supported, _this.supported) || other.supported == _this.supported)&&(identical(other.rule, _this.rule) || other.rule == _this.rule)&&(identical(other.clipScore, _this.clipScore) || other.clipScore == _this.clipScore)&&(identical(other.clipLabel, _this.clipLabel) || other.clipLabel == _this.clipLabel)&&(identical(other.clipThreshold, _this.clipThreshold) || other.clipThreshold == _this.clipThreshold)&&(identical(other.oodDistance, _this.oodDistance) || other.oodDistance == _this.oodDistance)&&(identical(other.oodThreshold, _this.oodThreshold) || other.oodThreshold == _this.oodThreshold)&&const DeepCollectionEquality().equals(other.reasons, _this.reasons));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OpenSetCheck;
  return Object.hash(runtimeType,_this.supported,_this.rule,_this.clipScore,_this.clipLabel,_this.clipThreshold,_this.oodDistance,_this.oodThreshold,const DeepCollectionEquality().hash(_this.reasons));
}

@override
String toString() {
  final _this = this as OpenSetCheck;
  return 'OpenSetCheck(supported: ${_this.supported}, rule: ${_this.rule}, clipScore: ${_this.clipScore}, clipLabel: ${_this.clipLabel}, clipThreshold: ${_this.clipThreshold}, oodDistance: ${_this.oodDistance}, oodThreshold: ${_this.oodThreshold}, reasons: ${_this.reasons})';
}


}

/// @nodoc
abstract mixin class $OpenSetCheckCopyWith<$Res>  {
  factory $OpenSetCheckCopyWith(OpenSetCheck value, $Res Function(OpenSetCheck) _then) = _$OpenSetCheckCopyWithImpl;
@useResult
$Res call({
 bool supported, String rule, double? clipScore, String? clipLabel, double? clipThreshold, double? oodDistance, double? oodThreshold, List<String> reasons
});




}
/// @nodoc
class _$OpenSetCheckCopyWithImpl<$Res>
    implements $OpenSetCheckCopyWith<$Res> {
  _$OpenSetCheckCopyWithImpl(this._self, this._then);

  final OpenSetCheck _self;
  final $Res Function(OpenSetCheck) _then;

/// Create a copy of OpenSetCheck
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? supported = null,Object? rule = null,Object? clipScore = freezed,Object? clipLabel = freezed,Object? clipThreshold = freezed,Object? oodDistance = freezed,Object? oodThreshold = freezed,Object? reasons = null,}) {
  return _then(OpenSetCheck(
supported: null == supported ? _self.supported : supported // ignore: cast_nullable_to_non_nullable
as bool,rule: null == rule ? _self.rule : rule // ignore: cast_nullable_to_non_nullable
as String,clipScore: freezed == clipScore ? _self.clipScore : clipScore // ignore: cast_nullable_to_non_nullable
as double?,clipLabel: freezed == clipLabel ? _self.clipLabel : clipLabel // ignore: cast_nullable_to_non_nullable
as String?,clipThreshold: freezed == clipThreshold ? _self.clipThreshold : clipThreshold // ignore: cast_nullable_to_non_nullable
as double?,oodDistance: freezed == oodDistance ? _self.oodDistance : oodDistance // ignore: cast_nullable_to_non_nullable
as double?,oodThreshold: freezed == oodThreshold ? _self.oodThreshold : oodThreshold // ignore: cast_nullable_to_non_nullable
as double?,reasons: null == reasons ? _self.reasons : reasons // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [OpenSetCheck].
extension OpenSetCheckPatterns on OpenSetCheck {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OpenSetCheck value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OpenSetCheck() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OpenSetCheck value)  $default,){
final _that = this;
switch (_that) {
case _OpenSetCheck():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OpenSetCheck value)?  $default,){
final _that = this;
switch (_that) {
case _OpenSetCheck() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool supported,  String rule,  double? clipScore,  String? clipLabel,  double? clipThreshold,  double? oodDistance,  double? oodThreshold,  List<String> reasons)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OpenSetCheck() when $default != null:
return $default(_that.supported,_that.rule,_that.clipScore,_that.clipLabel,_that.clipThreshold,_that.oodDistance,_that.oodThreshold,_that.reasons);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool supported,  String rule,  double? clipScore,  String? clipLabel,  double? clipThreshold,  double? oodDistance,  double? oodThreshold,  List<String> reasons)  $default,) {final _that = this;
switch (_that) {
case _OpenSetCheck():
return $default(_that.supported,_that.rule,_that.clipScore,_that.clipLabel,_that.clipThreshold,_that.oodDistance,_that.oodThreshold,_that.reasons);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool supported,  String rule,  double? clipScore,  String? clipLabel,  double? clipThreshold,  double? oodDistance,  double? oodThreshold,  List<String> reasons)?  $default,) {final _that = this;
switch (_that) {
case _OpenSetCheck() when $default != null:
return $default(_that.supported,_that.rule,_that.clipScore,_that.clipLabel,_that.clipThreshold,_that.oodDistance,_that.oodThreshold,_that.reasons);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OpenSetCheck implements OpenSetCheck {
  const _OpenSetCheck({this.supported = true, this.rule = 'either', this.clipScore, this.clipLabel, this.clipThreshold, this.oodDistance, this.oodThreshold,  List<String> reasons = const <String>[]}): _reasons = reasons;
  factory _OpenSetCheck.fromJson(Map<String, dynamic> json) => _$OpenSetCheckFromJson(json);

@override@JsonKey() final  bool supported;
@override@JsonKey() final  String rule;
@override final  double? clipScore;
@override final  String? clipLabel;
@override final  double? clipThreshold;
@override final  double? oodDistance;
@override final  double? oodThreshold;
 final  List<String> _reasons;
@override@JsonKey() List<String> get reasons {
  if (_reasons is EqualUnmodifiableListView) return _reasons;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_reasons);
}


/// Create a copy of OpenSetCheck
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OpenSetCheckCopyWith<_OpenSetCheck> get copyWith => __$OpenSetCheckCopyWithImpl<_OpenSetCheck>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OpenSetCheckToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OpenSetCheck&&(identical(other.supported, supported) || other.supported == supported)&&(identical(other.rule, rule) || other.rule == rule)&&(identical(other.clipScore, clipScore) || other.clipScore == clipScore)&&(identical(other.clipLabel, clipLabel) || other.clipLabel == clipLabel)&&(identical(other.clipThreshold, clipThreshold) || other.clipThreshold == clipThreshold)&&(identical(other.oodDistance, oodDistance) || other.oodDistance == oodDistance)&&(identical(other.oodThreshold, oodThreshold) || other.oodThreshold == oodThreshold)&&const DeepCollectionEquality().equals(other.reasons, _reasons));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,supported,rule,clipScore,clipLabel,clipThreshold,oodDistance,oodThreshold,const DeepCollectionEquality().hash(_reasons));
}

@override
String toString() {
    return 'OpenSetCheck(supported: $supported, rule: $rule, clipScore: $clipScore, clipLabel: $clipLabel, clipThreshold: $clipThreshold, oodDistance: $oodDistance, oodThreshold: $oodThreshold, reasons: $reasons)';
}


}

/// @nodoc
abstract mixin class _$OpenSetCheckCopyWith<$Res> implements $OpenSetCheckCopyWith<$Res> {
  factory _$OpenSetCheckCopyWith(_OpenSetCheck value, $Res Function(_OpenSetCheck) _then) = __$OpenSetCheckCopyWithImpl;
@override @useResult
$Res call({
 bool supported, String rule, double? clipScore, String? clipLabel, double? clipThreshold, double? oodDistance, double? oodThreshold, List<String> reasons
});




}
/// @nodoc
class __$OpenSetCheckCopyWithImpl<$Res>
    implements _$OpenSetCheckCopyWith<$Res> {
  __$OpenSetCheckCopyWithImpl(this._self, this._then);

  final _OpenSetCheck _self;
  final $Res Function(_OpenSetCheck) _then;

/// Create a copy of OpenSetCheck
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? supported = null,Object? rule = null,Object? clipScore = freezed,Object? clipLabel = freezed,Object? clipThreshold = freezed,Object? oodDistance = freezed,Object? oodThreshold = freezed,Object? reasons = null,}) {
  return _then(_OpenSetCheck(
supported: null == supported ? _self.supported : supported // ignore: cast_nullable_to_non_nullable
as bool,rule: null == rule ? _self.rule : rule // ignore: cast_nullable_to_non_nullable
as String,clipScore: freezed == clipScore ? _self.clipScore : clipScore // ignore: cast_nullable_to_non_nullable
as double?,clipLabel: freezed == clipLabel ? _self.clipLabel : clipLabel // ignore: cast_nullable_to_non_nullable
as String?,clipThreshold: freezed == clipThreshold ? _self.clipThreshold : clipThreshold // ignore: cast_nullable_to_non_nullable
as double?,oodDistance: freezed == oodDistance ? _self.oodDistance : oodDistance // ignore: cast_nullable_to_non_nullable
as double?,oodThreshold: freezed == oodThreshold ? _self.oodThreshold : oodThreshold // ignore: cast_nullable_to_non_nullable
as double?,reasons: null == reasons ? _self._reasons : reasons // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}


/// @nodoc
mixin _$EstimateCandidate {

 String get name; String? get freshness; double get probability; String get source;
/// Create a copy of EstimateCandidate
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EstimateCandidateCopyWith<EstimateCandidate> get copyWith => _$EstimateCandidateCopyWithImpl<EstimateCandidate>(this as EstimateCandidate, _$identity);

  /// Serializes this EstimateCandidate to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as EstimateCandidate;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EstimateCandidate&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.freshness, _this.freshness) || other.freshness == _this.freshness)&&(identical(other.probability, _this.probability) || other.probability == _this.probability)&&(identical(other.source, _this.source) || other.source == _this.source));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as EstimateCandidate;
  return Object.hash(runtimeType,_this.name,_this.freshness,_this.probability,_this.source);
}

@override
String toString() {
  final _this = this as EstimateCandidate;
  return 'EstimateCandidate(name: ${_this.name}, freshness: ${_this.freshness}, probability: ${_this.probability}, source: ${_this.source})';
}


}

/// @nodoc
abstract mixin class $EstimateCandidateCopyWith<$Res>  {
  factory $EstimateCandidateCopyWith(EstimateCandidate value, $Res Function(EstimateCandidate) _then) = _$EstimateCandidateCopyWithImpl;
@useResult
$Res call({
 String name, String? freshness, double probability, String source
});




}
/// @nodoc
class _$EstimateCandidateCopyWithImpl<$Res>
    implements $EstimateCandidateCopyWith<$Res> {
  _$EstimateCandidateCopyWithImpl(this._self, this._then);

  final EstimateCandidate _self;
  final $Res Function(EstimateCandidate) _then;

/// Create a copy of EstimateCandidate
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? freshness = freezed,Object? probability = null,Object? source = null,}) {
  return _then(EstimateCandidate(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,freshness: freezed == freshness ? _self.freshness : freshness // ignore: cast_nullable_to_non_nullable
as String?,probability: null == probability ? _self.probability : probability // ignore: cast_nullable_to_non_nullable
as double,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [EstimateCandidate].
extension EstimateCandidatePatterns on EstimateCandidate {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EstimateCandidate value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EstimateCandidate() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EstimateCandidate value)  $default,){
final _that = this;
switch (_that) {
case _EstimateCandidate():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EstimateCandidate value)?  $default,){
final _that = this;
switch (_that) {
case _EstimateCandidate() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  String? freshness,  double probability,  String source)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EstimateCandidate() when $default != null:
return $default(_that.name,_that.freshness,_that.probability,_that.source);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  String? freshness,  double probability,  String source)  $default,) {final _that = this;
switch (_that) {
case _EstimateCandidate():
return $default(_that.name,_that.freshness,_that.probability,_that.source);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  String? freshness,  double probability,  String source)?  $default,) {final _that = this;
switch (_that) {
case _EstimateCandidate() when $default != null:
return $default(_that.name,_that.freshness,_that.probability,_that.source);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _EstimateCandidate extends EstimateCandidate {
  const _EstimateCandidate({this.name = '', this.freshness, this.probability = 0, this.source = 'clip'}): super._();
  factory _EstimateCandidate.fromJson(Map<String, dynamic> json) => _$EstimateCandidateFromJson(json);

@override@JsonKey() final  String name;
@override final  String? freshness;
@override@JsonKey() final  double probability;
@override@JsonKey() final  String source;

/// Create a copy of EstimateCandidate
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EstimateCandidateCopyWith<_EstimateCandidate> get copyWith => __$EstimateCandidateCopyWithImpl<_EstimateCandidate>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EstimateCandidateToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EstimateCandidate&&(identical(other.name, name) || other.name == name)&&(identical(other.freshness, freshness) || other.freshness == freshness)&&(identical(other.probability, probability) || other.probability == probability)&&(identical(other.source, source) || other.source == source));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,freshness,probability,source);
}

@override
String toString() {
    return 'EstimateCandidate(name: $name, freshness: $freshness, probability: $probability, source: $source)';
}


}

/// @nodoc
abstract mixin class _$EstimateCandidateCopyWith<$Res> implements $EstimateCandidateCopyWith<$Res> {
  factory _$EstimateCandidateCopyWith(_EstimateCandidate value, $Res Function(_EstimateCandidate) _then) = __$EstimateCandidateCopyWithImpl;
@override @useResult
$Res call({
 String name, String? freshness, double probability, String source
});




}
/// @nodoc
class __$EstimateCandidateCopyWithImpl<$Res>
    implements _$EstimateCandidateCopyWith<$Res> {
  __$EstimateCandidateCopyWithImpl(this._self, this._then);

  final _EstimateCandidate _self;
  final $Res Function(_EstimateCandidate) _then;

/// Create a copy of EstimateCandidate
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? freshness = freezed,Object? probability = null,Object? source = null,}) {
  return _then(_EstimateCandidate(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,freshness: freezed == freshness ? _self.freshness : freshness // ignore: cast_nullable_to_non_nullable
as String?,probability: null == probability ? _self.probability : probability // ignore: cast_nullable_to_non_nullable
as double,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ProduceEstimate {

 String get label; bool get abstained; String? get name; String? get freshness; double? get confidence;@JsonKey(unknownEnumValue: EstimateAgreement.none) EstimateAgreement get agreement; String get reason; List<String> get evidence; List<EstimateCandidate> get candidates; String? get visionModel; String? get trainedClass;
/// Create a copy of ProduceEstimate
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProduceEstimateCopyWith<ProduceEstimate> get copyWith => _$ProduceEstimateCopyWithImpl<ProduceEstimate>(this as ProduceEstimate, _$identity);

  /// Serializes this ProduceEstimate to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProduceEstimate;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProduceEstimate&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.abstained, _this.abstained) || other.abstained == _this.abstained)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.freshness, _this.freshness) || other.freshness == _this.freshness)&&(identical(other.confidence, _this.confidence) || other.confidence == _this.confidence)&&(identical(other.agreement, _this.agreement) || other.agreement == _this.agreement)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&const DeepCollectionEquality().equals(other.evidence, _this.evidence)&&const DeepCollectionEquality().equals(other.candidates, _this.candidates)&&(identical(other.visionModel, _this.visionModel) || other.visionModel == _this.visionModel)&&(identical(other.trainedClass, _this.trainedClass) || other.trainedClass == _this.trainedClass));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProduceEstimate;
  return Object.hash(runtimeType,_this.label,_this.abstained,_this.name,_this.freshness,_this.confidence,_this.agreement,_this.reason,const DeepCollectionEquality().hash(_this.evidence),const DeepCollectionEquality().hash(_this.candidates),_this.visionModel,_this.trainedClass);
}

@override
String toString() {
  final _this = this as ProduceEstimate;
  return 'ProduceEstimate(label: ${_this.label}, abstained: ${_this.abstained}, name: ${_this.name}, freshness: ${_this.freshness}, confidence: ${_this.confidence}, agreement: ${_this.agreement}, reason: ${_this.reason}, evidence: ${_this.evidence}, candidates: ${_this.candidates}, visionModel: ${_this.visionModel}, trainedClass: ${_this.trainedClass})';
}


}

/// @nodoc
abstract mixin class $ProduceEstimateCopyWith<$Res>  {
  factory $ProduceEstimateCopyWith(ProduceEstimate value, $Res Function(ProduceEstimate) _then) = _$ProduceEstimateCopyWithImpl;
@useResult
$Res call({
 String label, bool abstained, String? name, String? freshness, double? confidence,@JsonKey(unknownEnumValue: EstimateAgreement.none) EstimateAgreement agreement, String reason, List<String> evidence, List<EstimateCandidate> candidates, String? visionModel, String? trainedClass
});




}
/// @nodoc
class _$ProduceEstimateCopyWithImpl<$Res>
    implements $ProduceEstimateCopyWith<$Res> {
  _$ProduceEstimateCopyWithImpl(this._self, this._then);

  final ProduceEstimate _self;
  final $Res Function(ProduceEstimate) _then;

/// Create a copy of ProduceEstimate
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? label = null,Object? abstained = null,Object? name = freezed,Object? freshness = freezed,Object? confidence = freezed,Object? agreement = null,Object? reason = null,Object? evidence = null,Object? candidates = null,Object? visionModel = freezed,Object? trainedClass = freezed,}) {
  return _then(ProduceEstimate(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,abstained: null == abstained ? _self.abstained : abstained // ignore: cast_nullable_to_non_nullable
as bool,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,freshness: freezed == freshness ? _self.freshness : freshness // ignore: cast_nullable_to_non_nullable
as String?,confidence: freezed == confidence ? _self.confidence : confidence // ignore: cast_nullable_to_non_nullable
as double?,agreement: null == agreement ? _self.agreement : agreement // ignore: cast_nullable_to_non_nullable
as EstimateAgreement,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,evidence: null == evidence ? _self.evidence : evidence // ignore: cast_nullable_to_non_nullable
as List<String>,candidates: null == candidates ? _self.candidates : candidates // ignore: cast_nullable_to_non_nullable
as List<EstimateCandidate>,visionModel: freezed == visionModel ? _self.visionModel : visionModel // ignore: cast_nullable_to_non_nullable
as String?,trainedClass: freezed == trainedClass ? _self.trainedClass : trainedClass // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ProduceEstimate].
extension ProduceEstimatePatterns on ProduceEstimate {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProduceEstimate value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProduceEstimate() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProduceEstimate value)  $default,){
final _that = this;
switch (_that) {
case _ProduceEstimate():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProduceEstimate value)?  $default,){
final _that = this;
switch (_that) {
case _ProduceEstimate() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String label,  bool abstained,  String? name,  String? freshness,  double? confidence, @JsonKey(unknownEnumValue: EstimateAgreement.none)  EstimateAgreement agreement,  String reason,  List<String> evidence,  List<EstimateCandidate> candidates,  String? visionModel,  String? trainedClass)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProduceEstimate() when $default != null:
return $default(_that.label,_that.abstained,_that.name,_that.freshness,_that.confidence,_that.agreement,_that.reason,_that.evidence,_that.candidates,_that.visionModel,_that.trainedClass);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String label,  bool abstained,  String? name,  String? freshness,  double? confidence, @JsonKey(unknownEnumValue: EstimateAgreement.none)  EstimateAgreement agreement,  String reason,  List<String> evidence,  List<EstimateCandidate> candidates,  String? visionModel,  String? trainedClass)  $default,) {final _that = this;
switch (_that) {
case _ProduceEstimate():
return $default(_that.label,_that.abstained,_that.name,_that.freshness,_that.confidence,_that.agreement,_that.reason,_that.evidence,_that.candidates,_that.visionModel,_that.trainedClass);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String label,  bool abstained,  String? name,  String? freshness,  double? confidence, @JsonKey(unknownEnumValue: EstimateAgreement.none)  EstimateAgreement agreement,  String reason,  List<String> evidence,  List<EstimateCandidate> candidates,  String? visionModel,  String? trainedClass)?  $default,) {final _that = this;
switch (_that) {
case _ProduceEstimate() when $default != null:
return $default(_that.label,_that.abstained,_that.name,_that.freshness,_that.confidence,_that.agreement,_that.reason,_that.evidence,_that.candidates,_that.visionModel,_that.trainedClass);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProduceEstimate implements ProduceEstimate {
  const _ProduceEstimate({this.label = 'Estimated (outside the trained model)', this.abstained = true, this.name, this.freshness, this.confidence, @JsonKey(unknownEnumValue: EstimateAgreement.none) this.agreement = EstimateAgreement.none, this.reason = '',  List<String> evidence = const <String>[],  List<EstimateCandidate> candidates = const <EstimateCandidate>[], this.visionModel, this.trainedClass}): _evidence = evidence,_candidates = candidates;
  factory _ProduceEstimate.fromJson(Map<String, dynamic> json) => _$ProduceEstimateFromJson(json);

@override@JsonKey() final  String label;
@override@JsonKey() final  bool abstained;
@override final  String? name;
@override final  String? freshness;
@override final  double? confidence;
@override@JsonKey(unknownEnumValue: EstimateAgreement.none) final  EstimateAgreement agreement;
@override@JsonKey() final  String reason;
 final  List<String> _evidence;
@override@JsonKey() List<String> get evidence {
  if (_evidence is EqualUnmodifiableListView) return _evidence;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_evidence);
}

 final  List<EstimateCandidate> _candidates;
@override@JsonKey() List<EstimateCandidate> get candidates {
  if (_candidates is EqualUnmodifiableListView) return _candidates;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_candidates);
}

@override final  String? visionModel;
@override final  String? trainedClass;

/// Create a copy of ProduceEstimate
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProduceEstimateCopyWith<_ProduceEstimate> get copyWith => __$ProduceEstimateCopyWithImpl<_ProduceEstimate>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProduceEstimateToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProduceEstimate&&(identical(other.label, label) || other.label == label)&&(identical(other.abstained, abstained) || other.abstained == abstained)&&(identical(other.name, name) || other.name == name)&&(identical(other.freshness, freshness) || other.freshness == freshness)&&(identical(other.confidence, confidence) || other.confidence == confidence)&&(identical(other.agreement, agreement) || other.agreement == agreement)&&(identical(other.reason, reason) || other.reason == reason)&&const DeepCollectionEquality().equals(other.evidence, _evidence)&&const DeepCollectionEquality().equals(other.candidates, _candidates)&&(identical(other.visionModel, visionModel) || other.visionModel == visionModel)&&(identical(other.trainedClass, trainedClass) || other.trainedClass == trainedClass));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,label,abstained,name,freshness,confidence,agreement,reason,const DeepCollectionEquality().hash(_evidence),const DeepCollectionEquality().hash(_candidates),visionModel,trainedClass);
}

@override
String toString() {
    return 'ProduceEstimate(label: $label, abstained: $abstained, name: $name, freshness: $freshness, confidence: $confidence, agreement: $agreement, reason: $reason, evidence: $evidence, candidates: $candidates, visionModel: $visionModel, trainedClass: $trainedClass)';
}


}

/// @nodoc
abstract mixin class _$ProduceEstimateCopyWith<$Res> implements $ProduceEstimateCopyWith<$Res> {
  factory _$ProduceEstimateCopyWith(_ProduceEstimate value, $Res Function(_ProduceEstimate) _then) = __$ProduceEstimateCopyWithImpl;
@override @useResult
$Res call({
 String label, bool abstained, String? name, String? freshness, double? confidence,@JsonKey(unknownEnumValue: EstimateAgreement.none) EstimateAgreement agreement, String reason, List<String> evidence, List<EstimateCandidate> candidates, String? visionModel, String? trainedClass
});




}
/// @nodoc
class __$ProduceEstimateCopyWithImpl<$Res>
    implements _$ProduceEstimateCopyWith<$Res> {
  __$ProduceEstimateCopyWithImpl(this._self, this._then);

  final _ProduceEstimate _self;
  final $Res Function(_ProduceEstimate) _then;

/// Create a copy of ProduceEstimate
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? label = null,Object? abstained = null,Object? name = freezed,Object? freshness = freezed,Object? confidence = freezed,Object? agreement = null,Object? reason = null,Object? evidence = null,Object? candidates = null,Object? visionModel = freezed,Object? trainedClass = freezed,}) {
  return _then(_ProduceEstimate(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,abstained: null == abstained ? _self.abstained : abstained // ignore: cast_nullable_to_non_nullable
as bool,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,freshness: freezed == freshness ? _self.freshness : freshness // ignore: cast_nullable_to_non_nullable
as String?,confidence: freezed == confidence ? _self.confidence : confidence // ignore: cast_nullable_to_non_nullable
as double?,agreement: null == agreement ? _self.agreement : agreement // ignore: cast_nullable_to_non_nullable
as EstimateAgreement,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,evidence: null == evidence ? _self._evidence : evidence // ignore: cast_nullable_to_non_nullable
as List<String>,candidates: null == candidates ? _self._candidates : candidates // ignore: cast_nullable_to_non_nullable
as List<EstimateCandidate>,visionModel: freezed == visionModel ? _self.visionModel : visionModel // ignore: cast_nullable_to_non_nullable
as String?,trainedClass: freezed == trainedClass ? _self.trainedClass : trainedClass // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$Assessment {

 String get id; DateTime? get createdAt;@JsonKey(unknownEnumValue: AssessmentStatus.uncertain) AssessmentStatus get status; ImageQuality? get quality; AnalysisPlan? get plan; Prediction? get prediction; Map<String, double> get indicators; StorageGuidance? get storage; List<String> get stages; List<String> get notes; String? get modelMode; DecisionExplanation? get explanation; SpoilageMap? get spoilageMap; List<AgentStep> get agentTrace; OpenSetCheck? get openSet; ProduceEstimate? get estimate;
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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Assessment&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.quality, _this.quality) || other.quality == _this.quality)&&(identical(other.plan, _this.plan) || other.plan == _this.plan)&&(identical(other.prediction, _this.prediction) || other.prediction == _this.prediction)&&const DeepCollectionEquality().equals(other.indicators, _this.indicators)&&(identical(other.storage, _this.storage) || other.storage == _this.storage)&&const DeepCollectionEquality().equals(other.stages, _this.stages)&&const DeepCollectionEquality().equals(other.notes, _this.notes)&&(identical(other.modelMode, _this.modelMode) || other.modelMode == _this.modelMode)&&(identical(other.explanation, _this.explanation) || other.explanation == _this.explanation)&&(identical(other.spoilageMap, _this.spoilageMap) || other.spoilageMap == _this.spoilageMap)&&const DeepCollectionEquality().equals(other.agentTrace, _this.agentTrace)&&(identical(other.openSet, _this.openSet) || other.openSet == _this.openSet)&&(identical(other.estimate, _this.estimate) || other.estimate == _this.estimate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Assessment;
  return Object.hash(runtimeType,_this.id,_this.createdAt,_this.status,_this.quality,_this.plan,_this.prediction,const DeepCollectionEquality().hash(_this.indicators),_this.storage,const DeepCollectionEquality().hash(_this.stages),const DeepCollectionEquality().hash(_this.notes),_this.modelMode,_this.explanation,_this.spoilageMap,const DeepCollectionEquality().hash(_this.agentTrace),_this.openSet,_this.estimate);
}

@override
String toString() {
  final _this = this as Assessment;
  return 'Assessment(id: ${_this.id}, createdAt: ${_this.createdAt}, status: ${_this.status}, quality: ${_this.quality}, plan: ${_this.plan}, prediction: ${_this.prediction}, indicators: ${_this.indicators}, storage: ${_this.storage}, stages: ${_this.stages}, notes: ${_this.notes}, modelMode: ${_this.modelMode}, explanation: ${_this.explanation}, spoilageMap: ${_this.spoilageMap}, agentTrace: ${_this.agentTrace}, openSet: ${_this.openSet}, estimate: ${_this.estimate})';
}


}

/// @nodoc
abstract mixin class $AssessmentCopyWith<$Res>  {
  factory $AssessmentCopyWith(Assessment value, $Res Function(Assessment) _then) = _$AssessmentCopyWithImpl;
@useResult
$Res call({
 String id, DateTime? createdAt,@JsonKey(unknownEnumValue: AssessmentStatus.uncertain) AssessmentStatus status, ImageQuality? quality, AnalysisPlan? plan, Prediction? prediction, Map<String, double> indicators, StorageGuidance? storage, List<String> stages, List<String> notes, String? modelMode, DecisionExplanation? explanation, SpoilageMap? spoilageMap, List<AgentStep> agentTrace, OpenSetCheck? openSet, ProduceEstimate? estimate
});


$ImageQualityCopyWith<$Res>? get quality;$AnalysisPlanCopyWith<$Res>? get plan;$PredictionCopyWith<$Res>? get prediction;$StorageGuidanceCopyWith<$Res>? get storage;$DecisionExplanationCopyWith<$Res>? get explanation;$SpoilageMapCopyWith<$Res>? get spoilageMap;$OpenSetCheckCopyWith<$Res>? get openSet;$ProduceEstimateCopyWith<$Res>? get estimate;

}
/// @nodoc
class _$AssessmentCopyWithImpl<$Res>
    implements $AssessmentCopyWith<$Res> {
  _$AssessmentCopyWithImpl(this._self, this._then);

  final Assessment _self;
  final $Res Function(Assessment) _then;

/// Create a copy of Assessment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? createdAt = freezed,Object? status = null,Object? quality = freezed,Object? plan = freezed,Object? prediction = freezed,Object? indicators = null,Object? storage = freezed,Object? stages = null,Object? notes = null,Object? modelMode = freezed,Object? explanation = freezed,Object? spoilageMap = freezed,Object? agentTrace = null,Object? openSet = freezed,Object? estimate = freezed,}) {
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
as DecisionExplanation?,spoilageMap: freezed == spoilageMap ? _self.spoilageMap : spoilageMap // ignore: cast_nullable_to_non_nullable
as SpoilageMap?,agentTrace: null == agentTrace ? _self.agentTrace : agentTrace // ignore: cast_nullable_to_non_nullable
as List<AgentStep>,openSet: freezed == openSet ? _self.openSet : openSet // ignore: cast_nullable_to_non_nullable
as OpenSetCheck?,estimate: freezed == estimate ? _self.estimate : estimate // ignore: cast_nullable_to_non_nullable
as ProduceEstimate?,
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
}/// Create a copy of Assessment
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SpoilageMapCopyWith<$Res>? get spoilageMap {
    if (_self.spoilageMap == null) {
    return null;
  }

  return $SpoilageMapCopyWith<$Res>(_self.spoilageMap!, (value) {
    return _then(_self.copyWith(spoilageMap: value));
  });
}/// Create a copy of Assessment
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OpenSetCheckCopyWith<$Res>? get openSet {
    if (_self.openSet == null) {
    return null;
  }

  return $OpenSetCheckCopyWith<$Res>(_self.openSet!, (value) {
    return _then(_self.copyWith(openSet: value));
  });
}/// Create a copy of Assessment
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProduceEstimateCopyWith<$Res>? get estimate {
    if (_self.estimate == null) {
    return null;
  }

  return $ProduceEstimateCopyWith<$Res>(_self.estimate!, (value) {
    return _then(_self.copyWith(estimate: value));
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  DateTime? createdAt, @JsonKey(unknownEnumValue: AssessmentStatus.uncertain)  AssessmentStatus status,  ImageQuality? quality,  AnalysisPlan? plan,  Prediction? prediction,  Map<String, double> indicators,  StorageGuidance? storage,  List<String> stages,  List<String> notes,  String? modelMode,  DecisionExplanation? explanation,  SpoilageMap? spoilageMap,  List<AgentStep> agentTrace,  OpenSetCheck? openSet,  ProduceEstimate? estimate)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Assessment() when $default != null:
return $default(_that.id,_that.createdAt,_that.status,_that.quality,_that.plan,_that.prediction,_that.indicators,_that.storage,_that.stages,_that.notes,_that.modelMode,_that.explanation,_that.spoilageMap,_that.agentTrace,_that.openSet,_that.estimate);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  DateTime? createdAt, @JsonKey(unknownEnumValue: AssessmentStatus.uncertain)  AssessmentStatus status,  ImageQuality? quality,  AnalysisPlan? plan,  Prediction? prediction,  Map<String, double> indicators,  StorageGuidance? storage,  List<String> stages,  List<String> notes,  String? modelMode,  DecisionExplanation? explanation,  SpoilageMap? spoilageMap,  List<AgentStep> agentTrace,  OpenSetCheck? openSet,  ProduceEstimate? estimate)  $default,) {final _that = this;
switch (_that) {
case _Assessment():
return $default(_that.id,_that.createdAt,_that.status,_that.quality,_that.plan,_that.prediction,_that.indicators,_that.storage,_that.stages,_that.notes,_that.modelMode,_that.explanation,_that.spoilageMap,_that.agentTrace,_that.openSet,_that.estimate);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  DateTime? createdAt, @JsonKey(unknownEnumValue: AssessmentStatus.uncertain)  AssessmentStatus status,  ImageQuality? quality,  AnalysisPlan? plan,  Prediction? prediction,  Map<String, double> indicators,  StorageGuidance? storage,  List<String> stages,  List<String> notes,  String? modelMode,  DecisionExplanation? explanation,  SpoilageMap? spoilageMap,  List<AgentStep> agentTrace,  OpenSetCheck? openSet,  ProduceEstimate? estimate)?  $default,) {final _that = this;
switch (_that) {
case _Assessment() when $default != null:
return $default(_that.id,_that.createdAt,_that.status,_that.quality,_that.plan,_that.prediction,_that.indicators,_that.storage,_that.stages,_that.notes,_that.modelMode,_that.explanation,_that.spoilageMap,_that.agentTrace,_that.openSet,_that.estimate);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Assessment extends Assessment {
  const _Assessment({this.id = '', this.createdAt, @JsonKey(unknownEnumValue: AssessmentStatus.uncertain) this.status = AssessmentStatus.uncertain, this.quality, this.plan, this.prediction,  Map<String, double> indicators = const <String, double>{}, this.storage,  List<String> stages = const <String>[],  List<String> notes = const <String>[], this.modelMode, this.explanation, this.spoilageMap,  List<AgentStep> agentTrace = const <AgentStep>[], this.openSet, this.estimate}): _indicators = indicators,_stages = stages,_notes = notes,_agentTrace = agentTrace,super._();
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
@override final  SpoilageMap? spoilageMap;
 final  List<AgentStep> _agentTrace;
@override@JsonKey() List<AgentStep> get agentTrace {
  if (_agentTrace is EqualUnmodifiableListView) return _agentTrace;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_agentTrace);
}

@override final  OpenSetCheck? openSet;
@override final  ProduceEstimate? estimate;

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
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Assessment&&(identical(other.id, id) || other.id == id)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.status, status) || other.status == status)&&(identical(other.quality, quality) || other.quality == quality)&&(identical(other.plan, plan) || other.plan == plan)&&(identical(other.prediction, prediction) || other.prediction == prediction)&&const DeepCollectionEquality().equals(other.indicators, _indicators)&&(identical(other.storage, storage) || other.storage == storage)&&const DeepCollectionEquality().equals(other.stages, _stages)&&const DeepCollectionEquality().equals(other.notes, _notes)&&(identical(other.modelMode, modelMode) || other.modelMode == modelMode)&&(identical(other.explanation, explanation) || other.explanation == explanation)&&(identical(other.spoilageMap, spoilageMap) || other.spoilageMap == spoilageMap)&&const DeepCollectionEquality().equals(other.agentTrace, _agentTrace)&&(identical(other.openSet, openSet) || other.openSet == openSet)&&(identical(other.estimate, estimate) || other.estimate == estimate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,createdAt,status,quality,plan,prediction,const DeepCollectionEquality().hash(_indicators),storage,const DeepCollectionEquality().hash(_stages),const DeepCollectionEquality().hash(_notes),modelMode,explanation,spoilageMap,const DeepCollectionEquality().hash(_agentTrace),openSet,estimate);
}

@override
String toString() {
    return 'Assessment(id: $id, createdAt: $createdAt, status: $status, quality: $quality, plan: $plan, prediction: $prediction, indicators: $indicators, storage: $storage, stages: $stages, notes: $notes, modelMode: $modelMode, explanation: $explanation, spoilageMap: $spoilageMap, agentTrace: $agentTrace, openSet: $openSet, estimate: $estimate)';
}


}

/// @nodoc
abstract mixin class _$AssessmentCopyWith<$Res> implements $AssessmentCopyWith<$Res> {
  factory _$AssessmentCopyWith(_Assessment value, $Res Function(_Assessment) _then) = __$AssessmentCopyWithImpl;
@override @useResult
$Res call({
 String id, DateTime? createdAt,@JsonKey(unknownEnumValue: AssessmentStatus.uncertain) AssessmentStatus status, ImageQuality? quality, AnalysisPlan? plan, Prediction? prediction, Map<String, double> indicators, StorageGuidance? storage, List<String> stages, List<String> notes, String? modelMode, DecisionExplanation? explanation, SpoilageMap? spoilageMap, List<AgentStep> agentTrace, OpenSetCheck? openSet, ProduceEstimate? estimate
});


@override $ImageQualityCopyWith<$Res>? get quality;@override $AnalysisPlanCopyWith<$Res>? get plan;@override $PredictionCopyWith<$Res>? get prediction;@override $StorageGuidanceCopyWith<$Res>? get storage;@override $DecisionExplanationCopyWith<$Res>? get explanation;@override $SpoilageMapCopyWith<$Res>? get spoilageMap;@override $OpenSetCheckCopyWith<$Res>? get openSet;@override $ProduceEstimateCopyWith<$Res>? get estimate;

}
/// @nodoc
class __$AssessmentCopyWithImpl<$Res>
    implements _$AssessmentCopyWith<$Res> {
  __$AssessmentCopyWithImpl(this._self, this._then);

  final _Assessment _self;
  final $Res Function(_Assessment) _then;

/// Create a copy of Assessment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? createdAt = freezed,Object? status = null,Object? quality = freezed,Object? plan = freezed,Object? prediction = freezed,Object? indicators = null,Object? storage = freezed,Object? stages = null,Object? notes = null,Object? modelMode = freezed,Object? explanation = freezed,Object? spoilageMap = freezed,Object? agentTrace = null,Object? openSet = freezed,Object? estimate = freezed,}) {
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
as DecisionExplanation?,spoilageMap: freezed == spoilageMap ? _self.spoilageMap : spoilageMap // ignore: cast_nullable_to_non_nullable
as SpoilageMap?,agentTrace: null == agentTrace ? _self._agentTrace : agentTrace // ignore: cast_nullable_to_non_nullable
as List<AgentStep>,openSet: freezed == openSet ? _self.openSet : openSet // ignore: cast_nullable_to_non_nullable
as OpenSetCheck?,estimate: freezed == estimate ? _self.estimate : estimate // ignore: cast_nullable_to_non_nullable
as ProduceEstimate?,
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
}/// Create a copy of Assessment
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SpoilageMapCopyWith<$Res>? get spoilageMap {
    if (_self.spoilageMap == null) {
    return null;
  }

  return $SpoilageMapCopyWith<$Res>(_self.spoilageMap!, (value) {
    return _then(_self.copyWith(spoilageMap: value));
  });
}/// Create a copy of Assessment
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OpenSetCheckCopyWith<$Res>? get openSet {
    if (_self.openSet == null) {
    return null;
  }

  return $OpenSetCheckCopyWith<$Res>(_self.openSet!, (value) {
    return _then(_self.copyWith(openSet: value));
  });
}/// Create a copy of Assessment
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProduceEstimateCopyWith<$Res>? get estimate {
    if (_self.estimate == null) {
    return null;
  }

  return $ProduceEstimateCopyWith<$Res>(_self.estimate!, (value) {
    return _then(_self.copyWith(estimate: value));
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
