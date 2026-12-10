// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'course_lab_view_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CourseLabState {

/// The first image, then an optional later frame for optical flow.
 List<XFile?> get frames; bool get busy; String? get error; CourseLab? get result;
/// Create a copy of CourseLabState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CourseLabStateCopyWith<CourseLabState> get copyWith => _$CourseLabStateCopyWithImpl<CourseLabState>(this as CourseLabState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CourseLabState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CourseLabState&&const DeepCollectionEquality().equals(other.frames, _this.frames)&&(identical(other.busy, _this.busy) || other.busy == _this.busy)&&(identical(other.error, _this.error) || other.error == _this.error)&&(identical(other.result, _this.result) || other.result == _this.result));
}


@override
int get hashCode {
  final _this = this as CourseLabState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.frames),_this.busy,_this.error,_this.result);
}

@override
String toString() {
  final _this = this as CourseLabState;
  return 'CourseLabState(frames: ${_this.frames}, busy: ${_this.busy}, error: ${_this.error}, result: ${_this.result})';
}


}

/// @nodoc
abstract mixin class $CourseLabStateCopyWith<$Res>  {
  factory $CourseLabStateCopyWith(CourseLabState value, $Res Function(CourseLabState) _then) = _$CourseLabStateCopyWithImpl;
@useResult
$Res call({
 List<XFile?> frames, bool busy, String? error, CourseLab? result
});


$CourseLabCopyWith<$Res>? get result;

}
/// @nodoc
class _$CourseLabStateCopyWithImpl<$Res>
    implements $CourseLabStateCopyWith<$Res> {
  _$CourseLabStateCopyWithImpl(this._self, this._then);

  final CourseLabState _self;
  final $Res Function(CourseLabState) _then;

/// Create a copy of CourseLabState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? frames = null,Object? busy = null,Object? error = freezed,Object? result = freezed,}) {
  return _then(CourseLabState(
frames: null == frames ? _self.frames : frames // ignore: cast_nullable_to_non_nullable
as List<XFile?>,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String?,result: freezed == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as CourseLab?,
  ));
}
/// Create a copy of CourseLabState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CourseLabCopyWith<$Res>? get result {
    if (_self.result == null) {
    return null;
  }

  return $CourseLabCopyWith<$Res>(_self.result!, (value) {
    return _then(_self.copyWith(result: value));
  });
}
}


/// Adds pattern-matching-related methods to [CourseLabState].
extension CourseLabStatePatterns on CourseLabState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CourseLabState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CourseLabState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CourseLabState value)  $default,){
final _that = this;
switch (_that) {
case _CourseLabState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CourseLabState value)?  $default,){
final _that = this;
switch (_that) {
case _CourseLabState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<XFile?> frames,  bool busy,  String? error,  CourseLab? result)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CourseLabState() when $default != null:
return $default(_that.frames,_that.busy,_that.error,_that.result);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<XFile?> frames,  bool busy,  String? error,  CourseLab? result)  $default,) {final _that = this;
switch (_that) {
case _CourseLabState():
return $default(_that.frames,_that.busy,_that.error,_that.result);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<XFile?> frames,  bool busy,  String? error,  CourseLab? result)?  $default,) {final _that = this;
switch (_that) {
case _CourseLabState() when $default != null:
return $default(_that.frames,_that.busy,_that.error,_that.result);case _:
  return null;

}
}

}

/// @nodoc


class _CourseLabState implements CourseLabState {
  const _CourseLabState({ List<XFile?> frames = const <XFile?>[null, null], this.busy = false, this.error, this.result}): _frames = frames;
  

/// The first image, then an optional later frame for optical flow.
 final  List<XFile?> _frames;
/// The first image, then an optional later frame for optical flow.
@override@JsonKey() List<XFile?> get frames {
  if (_frames is EqualUnmodifiableListView) return _frames;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_frames);
}

@override@JsonKey() final  bool busy;
@override final  String? error;
@override final  CourseLab? result;

/// Create a copy of CourseLabState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CourseLabStateCopyWith<_CourseLabState> get copyWith => __$CourseLabStateCopyWithImpl<_CourseLabState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CourseLabState&&const DeepCollectionEquality().equals(other.frames, _frames)&&(identical(other.busy, busy) || other.busy == busy)&&(identical(other.error, error) || other.error == error)&&(identical(other.result, result) || other.result == result));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_frames),busy,error,result);
}

@override
String toString() {
    return 'CourseLabState(frames: $frames, busy: $busy, error: $error, result: $result)';
}


}

/// @nodoc
abstract mixin class _$CourseLabStateCopyWith<$Res> implements $CourseLabStateCopyWith<$Res> {
  factory _$CourseLabStateCopyWith(_CourseLabState value, $Res Function(_CourseLabState) _then) = __$CourseLabStateCopyWithImpl;
@override @useResult
$Res call({
 List<XFile?> frames, bool busy, String? error, CourseLab? result
});


@override $CourseLabCopyWith<$Res>? get result;

}
/// @nodoc
class __$CourseLabStateCopyWithImpl<$Res>
    implements _$CourseLabStateCopyWith<$Res> {
  __$CourseLabStateCopyWithImpl(this._self, this._then);

  final _CourseLabState _self;
  final $Res Function(_CourseLabState) _then;

/// Create a copy of CourseLabState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? frames = null,Object? busy = null,Object? error = freezed,Object? result = freezed,}) {
  return _then(_CourseLabState(
frames: null == frames ? _self._frames : frames // ignore: cast_nullable_to_non_nullable
as List<XFile?>,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String?,result: freezed == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as CourseLab?,
  ));
}

/// Create a copy of CourseLabState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CourseLabCopyWith<$Res>? get result {
    if (_self.result == null) {
    return null;
  }

  return $CourseLabCopyWith<$Res>(_self.result!, (value) {
    return _then(_self.copyWith(result: value));
  });
}
}

// dart format on
