// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'course_lab.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TechniqueOutput {

 String get id; String get title; String get purpose; String get interpretation; String? get image;@JsonKey(unknownEnumValue: TechniqueStatus.complete) TechniqueStatus get status; Map<String, double> get metrics;
/// Create a copy of TechniqueOutput
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TechniqueOutputCopyWith<TechniqueOutput> get copyWith => _$TechniqueOutputCopyWithImpl<TechniqueOutput>(this as TechniqueOutput, _$identity);

  /// Serializes this TechniqueOutput to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TechniqueOutput;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TechniqueOutput&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.purpose, _this.purpose) || other.purpose == _this.purpose)&&(identical(other.interpretation, _this.interpretation) || other.interpretation == _this.interpretation)&&(identical(other.image, _this.image) || other.image == _this.image)&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.metrics, _this.metrics));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TechniqueOutput;
  return Object.hash(runtimeType,_this.id,_this.title,_this.purpose,_this.interpretation,_this.image,_this.status,const DeepCollectionEquality().hash(_this.metrics));
}

@override
String toString() {
  final _this = this as TechniqueOutput;
  return 'TechniqueOutput(id: ${_this.id}, title: ${_this.title}, purpose: ${_this.purpose}, interpretation: ${_this.interpretation}, image: ${_this.image}, status: ${_this.status}, metrics: ${_this.metrics})';
}


}

/// @nodoc
abstract mixin class $TechniqueOutputCopyWith<$Res>  {
  factory $TechniqueOutputCopyWith(TechniqueOutput value, $Res Function(TechniqueOutput) _then) = _$TechniqueOutputCopyWithImpl;
@useResult
$Res call({
 String id, String title, String purpose, String interpretation, String? image,@JsonKey(unknownEnumValue: TechniqueStatus.complete) TechniqueStatus status, Map<String, double> metrics
});




}
/// @nodoc
class _$TechniqueOutputCopyWithImpl<$Res>
    implements $TechniqueOutputCopyWith<$Res> {
  _$TechniqueOutputCopyWithImpl(this._self, this._then);

  final TechniqueOutput _self;
  final $Res Function(TechniqueOutput) _then;

/// Create a copy of TechniqueOutput
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? purpose = null,Object? interpretation = null,Object? image = freezed,Object? status = null,Object? metrics = null,}) {
  return _then(TechniqueOutput(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,purpose: null == purpose ? _self.purpose : purpose // ignore: cast_nullable_to_non_nullable
as String,interpretation: null == interpretation ? _self.interpretation : interpretation // ignore: cast_nullable_to_non_nullable
as String,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TechniqueStatus,metrics: null == metrics ? _self.metrics : metrics // ignore: cast_nullable_to_non_nullable
as Map<String, double>,
  ));
}

}


/// Adds pattern-matching-related methods to [TechniqueOutput].
extension TechniqueOutputPatterns on TechniqueOutput {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TechniqueOutput value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TechniqueOutput() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TechniqueOutput value)  $default,){
final _that = this;
switch (_that) {
case _TechniqueOutput():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TechniqueOutput value)?  $default,){
final _that = this;
switch (_that) {
case _TechniqueOutput() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String purpose,  String interpretation,  String? image, @JsonKey(unknownEnumValue: TechniqueStatus.complete)  TechniqueStatus status,  Map<String, double> metrics)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TechniqueOutput() when $default != null:
return $default(_that.id,_that.title,_that.purpose,_that.interpretation,_that.image,_that.status,_that.metrics);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String purpose,  String interpretation,  String? image, @JsonKey(unknownEnumValue: TechniqueStatus.complete)  TechniqueStatus status,  Map<String, double> metrics)  $default,) {final _that = this;
switch (_that) {
case _TechniqueOutput():
return $default(_that.id,_that.title,_that.purpose,_that.interpretation,_that.image,_that.status,_that.metrics);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String purpose,  String interpretation,  String? image, @JsonKey(unknownEnumValue: TechniqueStatus.complete)  TechniqueStatus status,  Map<String, double> metrics)?  $default,) {final _that = this;
switch (_that) {
case _TechniqueOutput() when $default != null:
return $default(_that.id,_that.title,_that.purpose,_that.interpretation,_that.image,_that.status,_that.metrics);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TechniqueOutput implements TechniqueOutput {
  const _TechniqueOutput({this.id = '', required this.title, required this.purpose, required this.interpretation, this.image, @JsonKey(unknownEnumValue: TechniqueStatus.complete) this.status = TechniqueStatus.complete,  Map<String, double> metrics = const <String, double>{}}): _metrics = metrics;
  factory _TechniqueOutput.fromJson(Map<String, dynamic> json) => _$TechniqueOutputFromJson(json);

@override@JsonKey() final  String id;
@override final  String title;
@override final  String purpose;
@override final  String interpretation;
@override final  String? image;
@override@JsonKey(unknownEnumValue: TechniqueStatus.complete) final  TechniqueStatus status;
 final  Map<String, double> _metrics;
@override@JsonKey() Map<String, double> get metrics {
  if (_metrics is EqualUnmodifiableMapView) return _metrics;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_metrics);
}


/// Create a copy of TechniqueOutput
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TechniqueOutputCopyWith<_TechniqueOutput> get copyWith => __$TechniqueOutputCopyWithImpl<_TechniqueOutput>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TechniqueOutputToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TechniqueOutput&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.purpose, purpose) || other.purpose == purpose)&&(identical(other.interpretation, interpretation) || other.interpretation == interpretation)&&(identical(other.image, image) || other.image == image)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.metrics, _metrics));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,title,purpose,interpretation,image,status,const DeepCollectionEquality().hash(_metrics));
}

@override
String toString() {
    return 'TechniqueOutput(id: $id, title: $title, purpose: $purpose, interpretation: $interpretation, image: $image, status: $status, metrics: $metrics)';
}


}

/// @nodoc
abstract mixin class _$TechniqueOutputCopyWith<$Res> implements $TechniqueOutputCopyWith<$Res> {
  factory _$TechniqueOutputCopyWith(_TechniqueOutput value, $Res Function(_TechniqueOutput) _then) = __$TechniqueOutputCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String purpose, String interpretation, String? image,@JsonKey(unknownEnumValue: TechniqueStatus.complete) TechniqueStatus status, Map<String, double> metrics
});




}
/// @nodoc
class __$TechniqueOutputCopyWithImpl<$Res>
    implements _$TechniqueOutputCopyWith<$Res> {
  __$TechniqueOutputCopyWithImpl(this._self, this._then);

  final _TechniqueOutput _self;
  final $Res Function(_TechniqueOutput) _then;

/// Create a copy of TechniqueOutput
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? purpose = null,Object? interpretation = null,Object? image = freezed,Object? status = null,Object? metrics = null,}) {
  return _then(_TechniqueOutput(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,purpose: null == purpose ? _self.purpose : purpose // ignore: cast_nullable_to_non_nullable
as String,interpretation: null == interpretation ? _self.interpretation : interpretation // ignore: cast_nullable_to_non_nullable
as String,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TechniqueStatus,metrics: null == metrics ? _self._metrics : metrics // ignore: cast_nullable_to_non_nullable
as Map<String, double>,
  ));
}


}


/// @nodoc
mixin _$CourseLab {

 List<TechniqueOutput> get techniques; List<String> get notes;
/// Create a copy of CourseLab
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CourseLabCopyWith<CourseLab> get copyWith => _$CourseLabCopyWithImpl<CourseLab>(this as CourseLab, _$identity);

  /// Serializes this CourseLab to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CourseLab;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CourseLab&&const DeepCollectionEquality().equals(other.techniques, _this.techniques)&&const DeepCollectionEquality().equals(other.notes, _this.notes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CourseLab;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.techniques),const DeepCollectionEquality().hash(_this.notes));
}

@override
String toString() {
  final _this = this as CourseLab;
  return 'CourseLab(techniques: ${_this.techniques}, notes: ${_this.notes})';
}


}

/// @nodoc
abstract mixin class $CourseLabCopyWith<$Res>  {
  factory $CourseLabCopyWith(CourseLab value, $Res Function(CourseLab) _then) = _$CourseLabCopyWithImpl;
@useResult
$Res call({
 List<TechniqueOutput> techniques, List<String> notes
});




}
/// @nodoc
class _$CourseLabCopyWithImpl<$Res>
    implements $CourseLabCopyWith<$Res> {
  _$CourseLabCopyWithImpl(this._self, this._then);

  final CourseLab _self;
  final $Res Function(CourseLab) _then;

/// Create a copy of CourseLab
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? techniques = null,Object? notes = null,}) {
  return _then(CourseLab(
techniques: null == techniques ? _self.techniques : techniques // ignore: cast_nullable_to_non_nullable
as List<TechniqueOutput>,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [CourseLab].
extension CourseLabPatterns on CourseLab {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CourseLab value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CourseLab() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CourseLab value)  $default,){
final _that = this;
switch (_that) {
case _CourseLab():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CourseLab value)?  $default,){
final _that = this;
switch (_that) {
case _CourseLab() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<TechniqueOutput> techniques,  List<String> notes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CourseLab() when $default != null:
return $default(_that.techniques,_that.notes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<TechniqueOutput> techniques,  List<String> notes)  $default,) {final _that = this;
switch (_that) {
case _CourseLab():
return $default(_that.techniques,_that.notes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<TechniqueOutput> techniques,  List<String> notes)?  $default,) {final _that = this;
switch (_that) {
case _CourseLab() when $default != null:
return $default(_that.techniques,_that.notes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CourseLab implements CourseLab {
  const _CourseLab({ List<TechniqueOutput> techniques = const <TechniqueOutput>[],  List<String> notes = const <String>[]}): _techniques = techniques,_notes = notes;
  factory _CourseLab.fromJson(Map<String, dynamic> json) => _$CourseLabFromJson(json);

 final  List<TechniqueOutput> _techniques;
@override@JsonKey() List<TechniqueOutput> get techniques {
  if (_techniques is EqualUnmodifiableListView) return _techniques;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_techniques);
}

 final  List<String> _notes;
@override@JsonKey() List<String> get notes {
  if (_notes is EqualUnmodifiableListView) return _notes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_notes);
}


/// Create a copy of CourseLab
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CourseLabCopyWith<_CourseLab> get copyWith => __$CourseLabCopyWithImpl<_CourseLab>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CourseLabToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CourseLab&&const DeepCollectionEquality().equals(other.techniques, _techniques)&&const DeepCollectionEquality().equals(other.notes, _notes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_techniques),const DeepCollectionEquality().hash(_notes));
}

@override
String toString() {
    return 'CourseLab(techniques: $techniques, notes: $notes)';
}


}

/// @nodoc
abstract mixin class _$CourseLabCopyWith<$Res> implements $CourseLabCopyWith<$Res> {
  factory _$CourseLabCopyWith(_CourseLab value, $Res Function(_CourseLab) _then) = __$CourseLabCopyWithImpl;
@override @useResult
$Res call({
 List<TechniqueOutput> techniques, List<String> notes
});




}
/// @nodoc
class __$CourseLabCopyWithImpl<$Res>
    implements _$CourseLabCopyWith<$Res> {
  __$CourseLabCopyWithImpl(this._self, this._then);

  final _CourseLab _self;
  final $Res Function(_CourseLab) _then;

/// Create a copy of CourseLab
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? techniques = null,Object? notes = null,}) {
  return _then(_CourseLab(
techniques: null == techniques ? _self._techniques : techniques // ignore: cast_nullable_to_non_nullable
as List<TechniqueOutput>,notes: null == notes ? _self._notes : notes // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on
