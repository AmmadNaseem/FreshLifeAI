// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'client_config.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ClientConfig {

 String get appName; int get requestTimeoutSeconds; int get connectionTimeoutSeconds; int get maxUploadBytes; int get photoMaxWidth; int get photoQuality; int get historyLimit; bool get onboardingEnabled; int get scanDurationMs;
/// Create a copy of ClientConfig
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClientConfigCopyWith<ClientConfig> get copyWith => _$ClientConfigCopyWithImpl<ClientConfig>(this as ClientConfig, _$identity);

  /// Serializes this ClientConfig to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ClientConfig;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClientConfig&&(identical(other.appName, _this.appName) || other.appName == _this.appName)&&(identical(other.requestTimeoutSeconds, _this.requestTimeoutSeconds) || other.requestTimeoutSeconds == _this.requestTimeoutSeconds)&&(identical(other.connectionTimeoutSeconds, _this.connectionTimeoutSeconds) || other.connectionTimeoutSeconds == _this.connectionTimeoutSeconds)&&(identical(other.maxUploadBytes, _this.maxUploadBytes) || other.maxUploadBytes == _this.maxUploadBytes)&&(identical(other.photoMaxWidth, _this.photoMaxWidth) || other.photoMaxWidth == _this.photoMaxWidth)&&(identical(other.photoQuality, _this.photoQuality) || other.photoQuality == _this.photoQuality)&&(identical(other.historyLimit, _this.historyLimit) || other.historyLimit == _this.historyLimit)&&(identical(other.onboardingEnabled, _this.onboardingEnabled) || other.onboardingEnabled == _this.onboardingEnabled)&&(identical(other.scanDurationMs, _this.scanDurationMs) || other.scanDurationMs == _this.scanDurationMs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ClientConfig;
  return Object.hash(runtimeType,_this.appName,_this.requestTimeoutSeconds,_this.connectionTimeoutSeconds,_this.maxUploadBytes,_this.photoMaxWidth,_this.photoQuality,_this.historyLimit,_this.onboardingEnabled,_this.scanDurationMs);
}

@override
String toString() {
  final _this = this as ClientConfig;
  return 'ClientConfig(appName: ${_this.appName}, requestTimeoutSeconds: ${_this.requestTimeoutSeconds}, connectionTimeoutSeconds: ${_this.connectionTimeoutSeconds}, maxUploadBytes: ${_this.maxUploadBytes}, photoMaxWidth: ${_this.photoMaxWidth}, photoQuality: ${_this.photoQuality}, historyLimit: ${_this.historyLimit}, onboardingEnabled: ${_this.onboardingEnabled}, scanDurationMs: ${_this.scanDurationMs})';
}


}

/// @nodoc
abstract mixin class $ClientConfigCopyWith<$Res>  {
  factory $ClientConfigCopyWith(ClientConfig value, $Res Function(ClientConfig) _then) = _$ClientConfigCopyWithImpl;
@useResult
$Res call({
 String appName, int requestTimeoutSeconds, int connectionTimeoutSeconds, int maxUploadBytes, int photoMaxWidth, int photoQuality, int historyLimit, bool onboardingEnabled, int scanDurationMs
});




}
/// @nodoc
class _$ClientConfigCopyWithImpl<$Res>
    implements $ClientConfigCopyWith<$Res> {
  _$ClientConfigCopyWithImpl(this._self, this._then);

  final ClientConfig _self;
  final $Res Function(ClientConfig) _then;

/// Create a copy of ClientConfig
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? appName = null,Object? requestTimeoutSeconds = null,Object? connectionTimeoutSeconds = null,Object? maxUploadBytes = null,Object? photoMaxWidth = null,Object? photoQuality = null,Object? historyLimit = null,Object? onboardingEnabled = null,Object? scanDurationMs = null,}) {
  return _then(ClientConfig(
appName: null == appName ? _self.appName : appName // ignore: cast_nullable_to_non_nullable
as String,requestTimeoutSeconds: null == requestTimeoutSeconds ? _self.requestTimeoutSeconds : requestTimeoutSeconds // ignore: cast_nullable_to_non_nullable
as int,connectionTimeoutSeconds: null == connectionTimeoutSeconds ? _self.connectionTimeoutSeconds : connectionTimeoutSeconds // ignore: cast_nullable_to_non_nullable
as int,maxUploadBytes: null == maxUploadBytes ? _self.maxUploadBytes : maxUploadBytes // ignore: cast_nullable_to_non_nullable
as int,photoMaxWidth: null == photoMaxWidth ? _self.photoMaxWidth : photoMaxWidth // ignore: cast_nullable_to_non_nullable
as int,photoQuality: null == photoQuality ? _self.photoQuality : photoQuality // ignore: cast_nullable_to_non_nullable
as int,historyLimit: null == historyLimit ? _self.historyLimit : historyLimit // ignore: cast_nullable_to_non_nullable
as int,onboardingEnabled: null == onboardingEnabled ? _self.onboardingEnabled : onboardingEnabled // ignore: cast_nullable_to_non_nullable
as bool,scanDurationMs: null == scanDurationMs ? _self.scanDurationMs : scanDurationMs // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ClientConfig].
extension ClientConfigPatterns on ClientConfig {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClientConfig value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClientConfig() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClientConfig value)  $default,){
final _that = this;
switch (_that) {
case _ClientConfig():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClientConfig value)?  $default,){
final _that = this;
switch (_that) {
case _ClientConfig() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String appName,  int requestTimeoutSeconds,  int connectionTimeoutSeconds,  int maxUploadBytes,  int photoMaxWidth,  int photoQuality,  int historyLimit,  bool onboardingEnabled,  int scanDurationMs)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClientConfig() when $default != null:
return $default(_that.appName,_that.requestTimeoutSeconds,_that.connectionTimeoutSeconds,_that.maxUploadBytes,_that.photoMaxWidth,_that.photoQuality,_that.historyLimit,_that.onboardingEnabled,_that.scanDurationMs);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String appName,  int requestTimeoutSeconds,  int connectionTimeoutSeconds,  int maxUploadBytes,  int photoMaxWidth,  int photoQuality,  int historyLimit,  bool onboardingEnabled,  int scanDurationMs)  $default,) {final _that = this;
switch (_that) {
case _ClientConfig():
return $default(_that.appName,_that.requestTimeoutSeconds,_that.connectionTimeoutSeconds,_that.maxUploadBytes,_that.photoMaxWidth,_that.photoQuality,_that.historyLimit,_that.onboardingEnabled,_that.scanDurationMs);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String appName,  int requestTimeoutSeconds,  int connectionTimeoutSeconds,  int maxUploadBytes,  int photoMaxWidth,  int photoQuality,  int historyLimit,  bool onboardingEnabled,  int scanDurationMs)?  $default,) {final _that = this;
switch (_that) {
case _ClientConfig() when $default != null:
return $default(_that.appName,_that.requestTimeoutSeconds,_that.connectionTimeoutSeconds,_that.maxUploadBytes,_that.photoMaxWidth,_that.photoQuality,_that.historyLimit,_that.onboardingEnabled,_that.scanDurationMs);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ClientConfig extends ClientConfig {
  const _ClientConfig({required this.appName, required this.requestTimeoutSeconds, required this.connectionTimeoutSeconds, required this.maxUploadBytes, required this.photoMaxWidth, required this.photoQuality, required this.historyLimit, required this.onboardingEnabled, required this.scanDurationMs}): super._();
  factory _ClientConfig.fromJson(Map<String, dynamic> json) => _$ClientConfigFromJson(json);

@override final  String appName;
@override final  int requestTimeoutSeconds;
@override final  int connectionTimeoutSeconds;
@override final  int maxUploadBytes;
@override final  int photoMaxWidth;
@override final  int photoQuality;
@override final  int historyLimit;
@override final  bool onboardingEnabled;
@override final  int scanDurationMs;

/// Create a copy of ClientConfig
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClientConfigCopyWith<_ClientConfig> get copyWith => __$ClientConfigCopyWithImpl<_ClientConfig>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ClientConfigToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClientConfig&&(identical(other.appName, appName) || other.appName == appName)&&(identical(other.requestTimeoutSeconds, requestTimeoutSeconds) || other.requestTimeoutSeconds == requestTimeoutSeconds)&&(identical(other.connectionTimeoutSeconds, connectionTimeoutSeconds) || other.connectionTimeoutSeconds == connectionTimeoutSeconds)&&(identical(other.maxUploadBytes, maxUploadBytes) || other.maxUploadBytes == maxUploadBytes)&&(identical(other.photoMaxWidth, photoMaxWidth) || other.photoMaxWidth == photoMaxWidth)&&(identical(other.photoQuality, photoQuality) || other.photoQuality == photoQuality)&&(identical(other.historyLimit, historyLimit) || other.historyLimit == historyLimit)&&(identical(other.onboardingEnabled, onboardingEnabled) || other.onboardingEnabled == onboardingEnabled)&&(identical(other.scanDurationMs, scanDurationMs) || other.scanDurationMs == scanDurationMs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,appName,requestTimeoutSeconds,connectionTimeoutSeconds,maxUploadBytes,photoMaxWidth,photoQuality,historyLimit,onboardingEnabled,scanDurationMs);
}

@override
String toString() {
    return 'ClientConfig(appName: $appName, requestTimeoutSeconds: $requestTimeoutSeconds, connectionTimeoutSeconds: $connectionTimeoutSeconds, maxUploadBytes: $maxUploadBytes, photoMaxWidth: $photoMaxWidth, photoQuality: $photoQuality, historyLimit: $historyLimit, onboardingEnabled: $onboardingEnabled, scanDurationMs: $scanDurationMs)';
}


}

/// @nodoc
abstract mixin class _$ClientConfigCopyWith<$Res> implements $ClientConfigCopyWith<$Res> {
  factory _$ClientConfigCopyWith(_ClientConfig value, $Res Function(_ClientConfig) _then) = __$ClientConfigCopyWithImpl;
@override @useResult
$Res call({
 String appName, int requestTimeoutSeconds, int connectionTimeoutSeconds, int maxUploadBytes, int photoMaxWidth, int photoQuality, int historyLimit, bool onboardingEnabled, int scanDurationMs
});




}
/// @nodoc
class __$ClientConfigCopyWithImpl<$Res>
    implements _$ClientConfigCopyWith<$Res> {
  __$ClientConfigCopyWithImpl(this._self, this._then);

  final _ClientConfig _self;
  final $Res Function(_ClientConfig) _then;

/// Create a copy of ClientConfig
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? appName = null,Object? requestTimeoutSeconds = null,Object? connectionTimeoutSeconds = null,Object? maxUploadBytes = null,Object? photoMaxWidth = null,Object? photoQuality = null,Object? historyLimit = null,Object? onboardingEnabled = null,Object? scanDurationMs = null,}) {
  return _then(_ClientConfig(
appName: null == appName ? _self.appName : appName // ignore: cast_nullable_to_non_nullable
as String,requestTimeoutSeconds: null == requestTimeoutSeconds ? _self.requestTimeoutSeconds : requestTimeoutSeconds // ignore: cast_nullable_to_non_nullable
as int,connectionTimeoutSeconds: null == connectionTimeoutSeconds ? _self.connectionTimeoutSeconds : connectionTimeoutSeconds // ignore: cast_nullable_to_non_nullable
as int,maxUploadBytes: null == maxUploadBytes ? _self.maxUploadBytes : maxUploadBytes // ignore: cast_nullable_to_non_nullable
as int,photoMaxWidth: null == photoMaxWidth ? _self.photoMaxWidth : photoMaxWidth // ignore: cast_nullable_to_non_nullable
as int,photoQuality: null == photoQuality ? _self.photoQuality : photoQuality // ignore: cast_nullable_to_non_nullable
as int,historyLimit: null == historyLimit ? _self.historyLimit : historyLimit // ignore: cast_nullable_to_non_nullable
as int,onboardingEnabled: null == onboardingEnabled ? _self.onboardingEnabled : onboardingEnabled // ignore: cast_nullable_to_non_nullable
as bool,scanDurationMs: null == scanDurationMs ? _self.scanDurationMs : scanDurationMs // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
