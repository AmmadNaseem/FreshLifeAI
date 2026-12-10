// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'analysis_view_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AnalysisState {

 bool get busy; Uint8List? get preview; Assessment? get report; String? get error;/// The server said the photo is not a fruit or vegetable.
 bool get notProduce;
/// Create a copy of AnalysisState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AnalysisStateCopyWith<AnalysisState> get copyWith => _$AnalysisStateCopyWithImpl<AnalysisState>(this as AnalysisState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AnalysisState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AnalysisState&&(identical(other.busy, _this.busy) || other.busy == _this.busy)&&const DeepCollectionEquality().equals(other.preview, _this.preview)&&(identical(other.report, _this.report) || other.report == _this.report)&&(identical(other.error, _this.error) || other.error == _this.error)&&(identical(other.notProduce, _this.notProduce) || other.notProduce == _this.notProduce));
}


@override
int get hashCode {
  final _this = this as AnalysisState;
  return Object.hash(runtimeType,_this.busy,const DeepCollectionEquality().hash(_this.preview),_this.report,_this.error,_this.notProduce);
}

@override
String toString() {
  final _this = this as AnalysisState;
  return 'AnalysisState(busy: ${_this.busy}, preview: ${_this.preview}, report: ${_this.report}, error: ${_this.error}, notProduce: ${_this.notProduce})';
}


}

/// @nodoc
abstract mixin class $AnalysisStateCopyWith<$Res>  {
  factory $AnalysisStateCopyWith(AnalysisState value, $Res Function(AnalysisState) _then) = _$AnalysisStateCopyWithImpl;
@useResult
$Res call({
 bool busy, Uint8List? preview, Assessment? report, String? error, bool notProduce
});


$AssessmentCopyWith<$Res>? get report;

}
/// @nodoc
class _$AnalysisStateCopyWithImpl<$Res>
    implements $AnalysisStateCopyWith<$Res> {
  _$AnalysisStateCopyWithImpl(this._self, this._then);

  final AnalysisState _self;
  final $Res Function(AnalysisState) _then;

/// Create a copy of AnalysisState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? busy = null,Object? preview = freezed,Object? report = freezed,Object? error = freezed,Object? notProduce = null,}) {
  return _then(AnalysisState(
busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,preview: freezed == preview ? _self.preview : preview // ignore: cast_nullable_to_non_nullable
as Uint8List?,report: freezed == report ? _self.report : report // ignore: cast_nullable_to_non_nullable
as Assessment?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String?,notProduce: null == notProduce ? _self.notProduce : notProduce // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of AnalysisState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AssessmentCopyWith<$Res>? get report {
    if (_self.report == null) {
    return null;
  }

  return $AssessmentCopyWith<$Res>(_self.report!, (value) {
    return _then(_self.copyWith(report: value));
  });
}
}


/// Adds pattern-matching-related methods to [AnalysisState].
extension AnalysisStatePatterns on AnalysisState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AnalysisState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AnalysisState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AnalysisState value)  $default,){
final _that = this;
switch (_that) {
case _AnalysisState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AnalysisState value)?  $default,){
final _that = this;
switch (_that) {
case _AnalysisState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool busy,  Uint8List? preview,  Assessment? report,  String? error,  bool notProduce)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AnalysisState() when $default != null:
return $default(_that.busy,_that.preview,_that.report,_that.error,_that.notProduce);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool busy,  Uint8List? preview,  Assessment? report,  String? error,  bool notProduce)  $default,) {final _that = this;
switch (_that) {
case _AnalysisState():
return $default(_that.busy,_that.preview,_that.report,_that.error,_that.notProduce);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool busy,  Uint8List? preview,  Assessment? report,  String? error,  bool notProduce)?  $default,) {final _that = this;
switch (_that) {
case _AnalysisState() when $default != null:
return $default(_that.busy,_that.preview,_that.report,_that.error,_that.notProduce);case _:
  return null;

}
}

}

/// @nodoc


class _AnalysisState implements AnalysisState {
  const _AnalysisState({this.busy = true, this.preview, this.report, this.error, this.notProduce = false});
  

@override@JsonKey() final  bool busy;
@override final  Uint8List? preview;
@override final  Assessment? report;
@override final  String? error;
/// The server said the photo is not a fruit or vegetable.
@override@JsonKey() final  bool notProduce;

/// Create a copy of AnalysisState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AnalysisStateCopyWith<_AnalysisState> get copyWith => __$AnalysisStateCopyWithImpl<_AnalysisState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AnalysisState&&(identical(other.busy, busy) || other.busy == busy)&&const DeepCollectionEquality().equals(other.preview, preview)&&(identical(other.report, report) || other.report == report)&&(identical(other.error, error) || other.error == error)&&(identical(other.notProduce, notProduce) || other.notProduce == notProduce));
}


@override
int get hashCode {
    return Object.hash(runtimeType,busy,const DeepCollectionEquality().hash(preview),report,error,notProduce);
}

@override
String toString() {
    return 'AnalysisState(busy: $busy, preview: $preview, report: $report, error: $error, notProduce: $notProduce)';
}


}

/// @nodoc
abstract mixin class _$AnalysisStateCopyWith<$Res> implements $AnalysisStateCopyWith<$Res> {
  factory _$AnalysisStateCopyWith(_AnalysisState value, $Res Function(_AnalysisState) _then) = __$AnalysisStateCopyWithImpl;
@override @useResult
$Res call({
 bool busy, Uint8List? preview, Assessment? report, String? error, bool notProduce
});


@override $AssessmentCopyWith<$Res>? get report;

}
/// @nodoc
class __$AnalysisStateCopyWithImpl<$Res>
    implements _$AnalysisStateCopyWith<$Res> {
  __$AnalysisStateCopyWithImpl(this._self, this._then);

  final _AnalysisState _self;
  final $Res Function(_AnalysisState) _then;

/// Create a copy of AnalysisState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? busy = null,Object? preview = freezed,Object? report = freezed,Object? error = freezed,Object? notProduce = null,}) {
  return _then(_AnalysisState(
busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,preview: freezed == preview ? _self.preview : preview // ignore: cast_nullable_to_non_nullable
as Uint8List?,report: freezed == report ? _self.report : report // ignore: cast_nullable_to_non_nullable
as Assessment?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String?,notProduce: null == notProduce ? _self.notProduce : notProduce // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of AnalysisState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AssessmentCopyWith<$Res>? get report {
    if (_self.report == null) {
    return null;
  }

  return $AssessmentCopyWith<$Res>(_self.report!, (value) {
    return _then(_self.copyWith(report: value));
  });
}
}

// dart format on
