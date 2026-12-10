// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'comparison.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Comparison {

 Assessment get first; Assessment get second;@JsonKey(unknownEnumValue: ComparisonPreference.incomparable) ComparisonPreference get preferred; String get reason;
/// Create a copy of Comparison
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ComparisonCopyWith<Comparison> get copyWith => _$ComparisonCopyWithImpl<Comparison>(this as Comparison, _$identity);

  /// Serializes this Comparison to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Comparison;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Comparison&&(identical(other.first, _this.first) || other.first == _this.first)&&(identical(other.second, _this.second) || other.second == _this.second)&&(identical(other.preferred, _this.preferred) || other.preferred == _this.preferred)&&(identical(other.reason, _this.reason) || other.reason == _this.reason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Comparison;
  return Object.hash(runtimeType,_this.first,_this.second,_this.preferred,_this.reason);
}

@override
String toString() {
  final _this = this as Comparison;
  return 'Comparison(first: ${_this.first}, second: ${_this.second}, preferred: ${_this.preferred}, reason: ${_this.reason})';
}


}

/// @nodoc
abstract mixin class $ComparisonCopyWith<$Res>  {
  factory $ComparisonCopyWith(Comparison value, $Res Function(Comparison) _then) = _$ComparisonCopyWithImpl;
@useResult
$Res call({
 Assessment first, Assessment second,@JsonKey(unknownEnumValue: ComparisonPreference.incomparable) ComparisonPreference preferred, String reason
});


$AssessmentCopyWith<$Res> get first;$AssessmentCopyWith<$Res> get second;

}
/// @nodoc
class _$ComparisonCopyWithImpl<$Res>
    implements $ComparisonCopyWith<$Res> {
  _$ComparisonCopyWithImpl(this._self, this._then);

  final Comparison _self;
  final $Res Function(Comparison) _then;

/// Create a copy of Comparison
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? first = null,Object? second = null,Object? preferred = null,Object? reason = null,}) {
  return _then(Comparison(
first: null == first ? _self.first : first // ignore: cast_nullable_to_non_nullable
as Assessment,second: null == second ? _self.second : second // ignore: cast_nullable_to_non_nullable
as Assessment,preferred: null == preferred ? _self.preferred : preferred // ignore: cast_nullable_to_non_nullable
as ComparisonPreference,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,
  ));
}
/// Create a copy of Comparison
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AssessmentCopyWith<$Res> get first {
  
  return $AssessmentCopyWith<$Res>(_self.first, (value) {
    return _then(_self.copyWith(first: value));
  });
}/// Create a copy of Comparison
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AssessmentCopyWith<$Res> get second {
  
  return $AssessmentCopyWith<$Res>(_self.second, (value) {
    return _then(_self.copyWith(second: value));
  });
}
}


/// Adds pattern-matching-related methods to [Comparison].
extension ComparisonPatterns on Comparison {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Comparison value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Comparison() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Comparison value)  $default,){
final _that = this;
switch (_that) {
case _Comparison():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Comparison value)?  $default,){
final _that = this;
switch (_that) {
case _Comparison() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Assessment first,  Assessment second, @JsonKey(unknownEnumValue: ComparisonPreference.incomparable)  ComparisonPreference preferred,  String reason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Comparison() when $default != null:
return $default(_that.first,_that.second,_that.preferred,_that.reason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Assessment first,  Assessment second, @JsonKey(unknownEnumValue: ComparisonPreference.incomparable)  ComparisonPreference preferred,  String reason)  $default,) {final _that = this;
switch (_that) {
case _Comparison():
return $default(_that.first,_that.second,_that.preferred,_that.reason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Assessment first,  Assessment second, @JsonKey(unknownEnumValue: ComparisonPreference.incomparable)  ComparisonPreference preferred,  String reason)?  $default,) {final _that = this;
switch (_that) {
case _Comparison() when $default != null:
return $default(_that.first,_that.second,_that.preferred,_that.reason);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Comparison implements Comparison {
  const _Comparison({required this.first, required this.second, @JsonKey(unknownEnumValue: ComparisonPreference.incomparable) this.preferred = ComparisonPreference.incomparable, this.reason = ''});
  factory _Comparison.fromJson(Map<String, dynamic> json) => _$ComparisonFromJson(json);

@override final  Assessment first;
@override final  Assessment second;
@override@JsonKey(unknownEnumValue: ComparisonPreference.incomparable) final  ComparisonPreference preferred;
@override@JsonKey() final  String reason;

/// Create a copy of Comparison
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ComparisonCopyWith<_Comparison> get copyWith => __$ComparisonCopyWithImpl<_Comparison>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ComparisonToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Comparison&&(identical(other.first, first) || other.first == first)&&(identical(other.second, second) || other.second == second)&&(identical(other.preferred, preferred) || other.preferred == preferred)&&(identical(other.reason, reason) || other.reason == reason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,first,second,preferred,reason);
}

@override
String toString() {
    return 'Comparison(first: $first, second: $second, preferred: $preferred, reason: $reason)';
}


}

/// @nodoc
abstract mixin class _$ComparisonCopyWith<$Res> implements $ComparisonCopyWith<$Res> {
  factory _$ComparisonCopyWith(_Comparison value, $Res Function(_Comparison) _then) = __$ComparisonCopyWithImpl;
@override @useResult
$Res call({
 Assessment first, Assessment second,@JsonKey(unknownEnumValue: ComparisonPreference.incomparable) ComparisonPreference preferred, String reason
});


@override $AssessmentCopyWith<$Res> get first;@override $AssessmentCopyWith<$Res> get second;

}
/// @nodoc
class __$ComparisonCopyWithImpl<$Res>
    implements _$ComparisonCopyWith<$Res> {
  __$ComparisonCopyWithImpl(this._self, this._then);

  final _Comparison _self;
  final $Res Function(_Comparison) _then;

/// Create a copy of Comparison
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? first = null,Object? second = null,Object? preferred = null,Object? reason = null,}) {
  return _then(_Comparison(
first: null == first ? _self.first : first // ignore: cast_nullable_to_non_nullable
as Assessment,second: null == second ? _self.second : second // ignore: cast_nullable_to_non_nullable
as Assessment,preferred: null == preferred ? _self.preferred : preferred // ignore: cast_nullable_to_non_nullable
as ComparisonPreference,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

/// Create a copy of Comparison
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AssessmentCopyWith<$Res> get first {
  
  return $AssessmentCopyWith<$Res>(_self.first, (value) {
    return _then(_self.copyWith(first: value));
  });
}/// Create a copy of Comparison
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AssessmentCopyWith<$Res> get second {
  
  return $AssessmentCopyWith<$Res>(_self.second, (value) {
    return _then(_self.copyWith(second: value));
  });
}
}

// dart format on
