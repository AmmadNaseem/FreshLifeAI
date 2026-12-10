// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'course_lab.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TechniqueOutput _$TechniqueOutputFromJson(Map<String, dynamic> json) =>
    _TechniqueOutput(
      id: json['id'] as String? ?? '',
      title: json['title'] as String,
      purpose: json['purpose'] as String,
      interpretation: json['interpretation'] as String,
      image: json['image'] as String?,
      status:
          $enumDecodeNullable(
            _$TechniqueStatusEnumMap,
            json['status'],
            unknownValue: TechniqueStatus.complete,
          ) ??
          TechniqueStatus.complete,
      metrics:
          (json['metrics'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, (e as num).toDouble()),
          ) ??
          const <String, double>{},
    );

Map<String, dynamic> _$TechniqueOutputToJson(_TechniqueOutput instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'purpose': instance.purpose,
      'interpretation': instance.interpretation,
      'image': instance.image,
      'status': _$TechniqueStatusEnumMap[instance.status]!,
      'metrics': instance.metrics,
    };

const _$TechniqueStatusEnumMap = {
  TechniqueStatus.complete: 'complete',
  TechniqueStatus.requiresSecondFrame: 'requires_second_frame',
  TechniqueStatus.noFeatures: 'no_features',
};

_CourseLab _$CourseLabFromJson(Map<String, dynamic> json) => _CourseLab(
  techniques:
      (json['techniques'] as List<dynamic>?)
          ?.map((e) => TechniqueOutput.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <TechniqueOutput>[],
  notes:
      (json['notes'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
);

Map<String, dynamic> _$CourseLabToJson(_CourseLab instance) =>
    <String, dynamic>{
      'techniques': instance.techniques.map((e) => e.toJson()).toList(),
      'notes': instance.notes,
    };
