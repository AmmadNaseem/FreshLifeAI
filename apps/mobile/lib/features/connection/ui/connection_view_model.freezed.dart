// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'connection_view_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ServerConnectionState {

 String get address; String get status; ServerHealth? get health; bool get busy;/// Result of the last "Test & save", shown under the button.
 String? get message; bool get success;
/// Create a copy of ServerConnectionState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServerConnectionStateCopyWith<ServerConnectionState> get copyWith => _$ServerConnectionStateCopyWithImpl<ServerConnectionState>(this as ServerConnectionState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ServerConnectionState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ServerConnectionState&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.health, _this.health) || other.health == _this.health)&&(identical(other.busy, _this.busy) || other.busy == _this.busy)&&(identical(other.message, _this.message) || other.message == _this.message)&&(identical(other.success, _this.success) || other.success == _this.success));
}


@override
int get hashCode {
  final _this = this as ServerConnectionState;
  return Object.hash(runtimeType,_this.address,_this.status,_this.health,_this.busy,_this.message,_this.success);
}

@override
String toString() {
  final _this = this as ServerConnectionState;
  return 'ServerConnectionState(address: ${_this.address}, status: ${_this.status}, health: ${_this.health}, busy: ${_this.busy}, message: ${_this.message}, success: ${_this.success})';
}


}

/// @nodoc
abstract mixin class $ServerConnectionStateCopyWith<$Res>  {
  factory $ServerConnectionStateCopyWith(ServerConnectionState value, $Res Function(ServerConnectionState) _then) = _$ServerConnectionStateCopyWithImpl;
@useResult
$Res call({
 String address, String status, ServerHealth? health, bool busy, String? message, bool success
});


$ServerHealthCopyWith<$Res>? get health;

}
/// @nodoc
class _$ServerConnectionStateCopyWithImpl<$Res>
    implements $ServerConnectionStateCopyWith<$Res> {
  _$ServerConnectionStateCopyWithImpl(this._self, this._then);

  final ServerConnectionState _self;
  final $Res Function(ServerConnectionState) _then;

/// Create a copy of ServerConnectionState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? address = null,Object? status = null,Object? health = freezed,Object? busy = null,Object? message = freezed,Object? success = null,}) {
  return _then(ServerConnectionState(
address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,health: freezed == health ? _self.health : health // ignore: cast_nullable_to_non_nullable
as ServerHealth?,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,success: null == success ? _self.success : success // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of ServerConnectionState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ServerHealthCopyWith<$Res>? get health {
    if (_self.health == null) {
    return null;
  }

  return $ServerHealthCopyWith<$Res>(_self.health!, (value) {
    return _then(_self.copyWith(health: value));
  });
}
}


/// Adds pattern-matching-related methods to [ServerConnectionState].
extension ServerConnectionStatePatterns on ServerConnectionState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ServerConnectionState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ServerConnectionState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ServerConnectionState value)  $default,){
final _that = this;
switch (_that) {
case _ServerConnectionState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ServerConnectionState value)?  $default,){
final _that = this;
switch (_that) {
case _ServerConnectionState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String address,  String status,  ServerHealth? health,  bool busy,  String? message,  bool success)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ServerConnectionState() when $default != null:
return $default(_that.address,_that.status,_that.health,_that.busy,_that.message,_that.success);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String address,  String status,  ServerHealth? health,  bool busy,  String? message,  bool success)  $default,) {final _that = this;
switch (_that) {
case _ServerConnectionState():
return $default(_that.address,_that.status,_that.health,_that.busy,_that.message,_that.success);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String address,  String status,  ServerHealth? health,  bool busy,  String? message,  bool success)?  $default,) {final _that = this;
switch (_that) {
case _ServerConnectionState() when $default != null:
return $default(_that.address,_that.status,_that.health,_that.busy,_that.message,_that.success);case _:
  return null;

}
}

}

/// @nodoc


class _ServerConnectionState implements ServerConnectionState {
  const _ServerConnectionState({required this.address, this.status = 'Connection not tested', this.health, this.busy = false, this.message, this.success = false});
  

@override final  String address;
@override@JsonKey() final  String status;
@override final  ServerHealth? health;
@override@JsonKey() final  bool busy;
/// Result of the last "Test & save", shown under the button.
@override final  String? message;
@override@JsonKey() final  bool success;

/// Create a copy of ServerConnectionState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ServerConnectionStateCopyWith<_ServerConnectionState> get copyWith => __$ServerConnectionStateCopyWithImpl<_ServerConnectionState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ServerConnectionState&&(identical(other.address, address) || other.address == address)&&(identical(other.status, status) || other.status == status)&&(identical(other.health, health) || other.health == health)&&(identical(other.busy, busy) || other.busy == busy)&&(identical(other.message, message) || other.message == message)&&(identical(other.success, success) || other.success == success));
}


@override
int get hashCode {
    return Object.hash(runtimeType,address,status,health,busy,message,success);
}

@override
String toString() {
    return 'ServerConnectionState(address: $address, status: $status, health: $health, busy: $busy, message: $message, success: $success)';
}


}

/// @nodoc
abstract mixin class _$ServerConnectionStateCopyWith<$Res> implements $ServerConnectionStateCopyWith<$Res> {
  factory _$ServerConnectionStateCopyWith(_ServerConnectionState value, $Res Function(_ServerConnectionState) _then) = __$ServerConnectionStateCopyWithImpl;
@override @useResult
$Res call({
 String address, String status, ServerHealth? health, bool busy, String? message, bool success
});


@override $ServerHealthCopyWith<$Res>? get health;

}
/// @nodoc
class __$ServerConnectionStateCopyWithImpl<$Res>
    implements _$ServerConnectionStateCopyWith<$Res> {
  __$ServerConnectionStateCopyWithImpl(this._self, this._then);

  final _ServerConnectionState _self;
  final $Res Function(_ServerConnectionState) _then;

/// Create a copy of ServerConnectionState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? address = null,Object? status = null,Object? health = freezed,Object? busy = null,Object? message = freezed,Object? success = null,}) {
  return _then(_ServerConnectionState(
address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,health: freezed == health ? _self.health : health // ignore: cast_nullable_to_non_nullable
as ServerHealth?,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,success: null == success ? _self.success : success // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of ServerConnectionState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ServerHealthCopyWith<$Res>? get health {
    if (_self.health == null) {
    return null;
  }

  return $ServerHealthCopyWith<$Res>(_self.health!, (value) {
    return _then(_self.copyWith(health: value));
  });
}
}

// dart format on
