// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'comparison_view_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ComparisonState {

 List<XFile?> get photos; List<Uint8List?> get previews; bool get busy; String? get error; Comparison? get comparison;
/// Create a copy of ComparisonState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ComparisonStateCopyWith<ComparisonState> get copyWith => _$ComparisonStateCopyWithImpl<ComparisonState>(this as ComparisonState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ComparisonState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ComparisonState&&const DeepCollectionEquality().equals(other.photos, _this.photos)&&const DeepCollectionEquality().equals(other.previews, _this.previews)&&(identical(other.busy, _this.busy) || other.busy == _this.busy)&&(identical(other.error, _this.error) || other.error == _this.error)&&(identical(other.comparison, _this.comparison) || other.comparison == _this.comparison));
}


@override
int get hashCode {
  final _this = this as ComparisonState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.photos),const DeepCollectionEquality().hash(_this.previews),_this.busy,_this.error,_this.comparison);
}

@override
String toString() {
  final _this = this as ComparisonState;
  return 'ComparisonState(photos: ${_this.photos}, previews: ${_this.previews}, busy: ${_this.busy}, error: ${_this.error}, comparison: ${_this.comparison})';
}


}

/// @nodoc
abstract mixin class $ComparisonStateCopyWith<$Res>  {
  factory $ComparisonStateCopyWith(ComparisonState value, $Res Function(ComparisonState) _then) = _$ComparisonStateCopyWithImpl;
@useResult
$Res call({
 List<XFile?> photos, List<Uint8List?> previews, bool busy, String? error, Comparison? comparison
});


$ComparisonCopyWith<$Res>? get comparison;

}
/// @nodoc
class _$ComparisonStateCopyWithImpl<$Res>
    implements $ComparisonStateCopyWith<$Res> {
  _$ComparisonStateCopyWithImpl(this._self, this._then);

  final ComparisonState _self;
  final $Res Function(ComparisonState) _then;

/// Create a copy of ComparisonState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? photos = null,Object? previews = null,Object? busy = null,Object? error = freezed,Object? comparison = freezed,}) {
  return _then(ComparisonState(
photos: null == photos ? _self.photos : photos // ignore: cast_nullable_to_non_nullable
as List<XFile?>,previews: null == previews ? _self.previews : previews // ignore: cast_nullable_to_non_nullable
as List<Uint8List?>,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String?,comparison: freezed == comparison ? _self.comparison : comparison // ignore: cast_nullable_to_non_nullable
as Comparison?,
  ));
}
/// Create a copy of ComparisonState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ComparisonCopyWith<$Res>? get comparison {
    if (_self.comparison == null) {
    return null;
  }

  return $ComparisonCopyWith<$Res>(_self.comparison!, (value) {
    return _then(_self.copyWith(comparison: value));
  });
}
}


/// Adds pattern-matching-related methods to [ComparisonState].
extension ComparisonStatePatterns on ComparisonState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ComparisonState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ComparisonState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ComparisonState value)  $default,){
final _that = this;
switch (_that) {
case _ComparisonState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ComparisonState value)?  $default,){
final _that = this;
switch (_that) {
case _ComparisonState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<XFile?> photos,  List<Uint8List?> previews,  bool busy,  String? error,  Comparison? comparison)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ComparisonState() when $default != null:
return $default(_that.photos,_that.previews,_that.busy,_that.error,_that.comparison);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<XFile?> photos,  List<Uint8List?> previews,  bool busy,  String? error,  Comparison? comparison)  $default,) {final _that = this;
switch (_that) {
case _ComparisonState():
return $default(_that.photos,_that.previews,_that.busy,_that.error,_that.comparison);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<XFile?> photos,  List<Uint8List?> previews,  bool busy,  String? error,  Comparison? comparison)?  $default,) {final _that = this;
switch (_that) {
case _ComparisonState() when $default != null:
return $default(_that.photos,_that.previews,_that.busy,_that.error,_that.comparison);case _:
  return null;

}
}

}

/// @nodoc


class _ComparisonState extends ComparisonState {
  const _ComparisonState({ List<XFile?> photos = const <XFile?>[null, null],  List<Uint8List?> previews = const <Uint8List?>[null, null], this.busy = false, this.error, this.comparison}): _photos = photos,_previews = previews,super._();
  

 final  List<XFile?> _photos;
@override@JsonKey() List<XFile?> get photos {
  if (_photos is EqualUnmodifiableListView) return _photos;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_photos);
}

 final  List<Uint8List?> _previews;
@override@JsonKey() List<Uint8List?> get previews {
  if (_previews is EqualUnmodifiableListView) return _previews;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_previews);
}

@override@JsonKey() final  bool busy;
@override final  String? error;
@override final  Comparison? comparison;

/// Create a copy of ComparisonState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ComparisonStateCopyWith<_ComparisonState> get copyWith => __$ComparisonStateCopyWithImpl<_ComparisonState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ComparisonState&&const DeepCollectionEquality().equals(other.photos, _photos)&&const DeepCollectionEquality().equals(other.previews, _previews)&&(identical(other.busy, busy) || other.busy == busy)&&(identical(other.error, error) || other.error == error)&&(identical(other.comparison, comparison) || other.comparison == comparison));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_photos),const DeepCollectionEquality().hash(_previews),busy,error,comparison);
}

@override
String toString() {
    return 'ComparisonState(photos: $photos, previews: $previews, busy: $busy, error: $error, comparison: $comparison)';
}


}

/// @nodoc
abstract mixin class _$ComparisonStateCopyWith<$Res> implements $ComparisonStateCopyWith<$Res> {
  factory _$ComparisonStateCopyWith(_ComparisonState value, $Res Function(_ComparisonState) _then) = __$ComparisonStateCopyWithImpl;
@override @useResult
$Res call({
 List<XFile?> photos, List<Uint8List?> previews, bool busy, String? error, Comparison? comparison
});


@override $ComparisonCopyWith<$Res>? get comparison;

}
/// @nodoc
class __$ComparisonStateCopyWithImpl<$Res>
    implements _$ComparisonStateCopyWith<$Res> {
  __$ComparisonStateCopyWithImpl(this._self, this._then);

  final _ComparisonState _self;
  final $Res Function(_ComparisonState) _then;

/// Create a copy of ComparisonState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? photos = null,Object? previews = null,Object? busy = null,Object? error = freezed,Object? comparison = freezed,}) {
  return _then(_ComparisonState(
photos: null == photos ? _self._photos : photos // ignore: cast_nullable_to_non_nullable
as List<XFile?>,previews: null == previews ? _self._previews : previews // ignore: cast_nullable_to_non_nullable
as List<Uint8List?>,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String?,comparison: freezed == comparison ? _self.comparison : comparison // ignore: cast_nullable_to_non_nullable
as Comparison?,
  ));
}

/// Create a copy of ComparisonState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ComparisonCopyWith<$Res>? get comparison {
    if (_self.comparison == null) {
    return null;
  }

  return $ComparisonCopyWith<$Res>(_self.comparison!, (value) {
    return _then(_self.copyWith(comparison: value));
  });
}
}

// dart format on
