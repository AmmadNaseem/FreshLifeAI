// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_session.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AppSession {

 bool get ready; bool get welcomeComplete;/// A non-blocking notice, such as saved data that could not be loaded.
 String? get warning;
/// Create a copy of AppSession
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppSessionCopyWith<AppSession> get copyWith => _$AppSessionCopyWithImpl<AppSession>(this as AppSession, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AppSession;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppSession&&(identical(other.ready, _this.ready) || other.ready == _this.ready)&&(identical(other.welcomeComplete, _this.welcomeComplete) || other.welcomeComplete == _this.welcomeComplete)&&(identical(other.warning, _this.warning) || other.warning == _this.warning));
}


@override
int get hashCode {
  final _this = this as AppSession;
  return Object.hash(runtimeType,_this.ready,_this.welcomeComplete,_this.warning);
}

@override
String toString() {
  final _this = this as AppSession;
  return 'AppSession(ready: ${_this.ready}, welcomeComplete: ${_this.welcomeComplete}, warning: ${_this.warning})';
}


}

/// @nodoc
abstract mixin class $AppSessionCopyWith<$Res>  {
  factory $AppSessionCopyWith(AppSession value, $Res Function(AppSession) _then) = _$AppSessionCopyWithImpl;
@useResult
$Res call({
 bool ready, bool welcomeComplete, String? warning
});




}
/// @nodoc
class _$AppSessionCopyWithImpl<$Res>
    implements $AppSessionCopyWith<$Res> {
  _$AppSessionCopyWithImpl(this._self, this._then);

  final AppSession _self;
  final $Res Function(AppSession) _then;

/// Create a copy of AppSession
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ready = null,Object? welcomeComplete = null,Object? warning = freezed,}) {
  return _then(AppSession(
ready: null == ready ? _self.ready : ready // ignore: cast_nullable_to_non_nullable
as bool,welcomeComplete: null == welcomeComplete ? _self.welcomeComplete : welcomeComplete // ignore: cast_nullable_to_non_nullable
as bool,warning: freezed == warning ? _self.warning : warning // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AppSession].
extension AppSessionPatterns on AppSession {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppSession value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppSession() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppSession value)  $default,){
final _that = this;
switch (_that) {
case _AppSession():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppSession value)?  $default,){
final _that = this;
switch (_that) {
case _AppSession() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool ready,  bool welcomeComplete,  String? warning)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppSession() when $default != null:
return $default(_that.ready,_that.welcomeComplete,_that.warning);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool ready,  bool welcomeComplete,  String? warning)  $default,) {final _that = this;
switch (_that) {
case _AppSession():
return $default(_that.ready,_that.welcomeComplete,_that.warning);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool ready,  bool welcomeComplete,  String? warning)?  $default,) {final _that = this;
switch (_that) {
case _AppSession() when $default != null:
return $default(_that.ready,_that.welcomeComplete,_that.warning);case _:
  return null;

}
}

}

/// @nodoc


class _AppSession implements AppSession {
  const _AppSession({this.ready = false, this.welcomeComplete = false, this.warning});
  

@override@JsonKey() final  bool ready;
@override@JsonKey() final  bool welcomeComplete;
/// A non-blocking notice, such as saved data that could not be loaded.
@override final  String? warning;

/// Create a copy of AppSession
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppSessionCopyWith<_AppSession> get copyWith => __$AppSessionCopyWithImpl<_AppSession>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppSession&&(identical(other.ready, ready) || other.ready == ready)&&(identical(other.welcomeComplete, welcomeComplete) || other.welcomeComplete == welcomeComplete)&&(identical(other.warning, warning) || other.warning == warning));
}


@override
int get hashCode {
    return Object.hash(runtimeType,ready,welcomeComplete,warning);
}

@override
String toString() {
    return 'AppSession(ready: $ready, welcomeComplete: $welcomeComplete, warning: $warning)';
}


}

/// @nodoc
abstract mixin class _$AppSessionCopyWith<$Res> implements $AppSessionCopyWith<$Res> {
  factory _$AppSessionCopyWith(_AppSession value, $Res Function(_AppSession) _then) = __$AppSessionCopyWithImpl;
@override @useResult
$Res call({
 bool ready, bool welcomeComplete, String? warning
});




}
/// @nodoc
class __$AppSessionCopyWithImpl<$Res>
    implements _$AppSessionCopyWith<$Res> {
  __$AppSessionCopyWithImpl(this._self, this._then);

  final _AppSession _self;
  final $Res Function(_AppSession) _then;

/// Create a copy of AppSession
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ready = null,Object? welcomeComplete = null,Object? warning = freezed,}) {
  return _then(_AppSession(
ready: null == ready ? _self.ready : ready // ignore: cast_nullable_to_non_nullable
as bool,welcomeComplete: null == welcomeComplete ? _self.welcomeComplete : welcomeComplete // ignore: cast_nullable_to_non_nullable
as bool,warning: freezed == warning ? _self.warning : warning // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
