// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'assessment.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ImageQuality _$ImageQualityFromJson(Map<String, dynamic> json) =>
    _ImageQuality(
      blurScore: (json['blur_score'] as num?)?.toDouble(),
      brightness: (json['brightness'] as num?)?.toDouble(),
      noise: (json['noise'] as num?)?.toDouble(),
      acceptable: json['acceptable'] as bool? ?? false,
      issues:
          (json['issues'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
    );

Map<String, dynamic> _$ImageQualityToJson(_ImageQuality instance) =>
    <String, dynamic>{
      'blur_score': instance.blurScore,
      'brightness': instance.brightness,
      'noise': instance.noise,
      'acceptable': instance.acceptable,
      'issues': instance.issues,
    };

_AnalysisPlan _$AnalysisPlanFromJson(Map<String, dynamic> json) =>
    _AnalysisPlan(
      denoise: json['denoise'] as bool? ?? false,
      enhanceContrast: json['enhance_contrast'] as bool? ?? false,
      reason: json['reason'] as String? ?? '',
      provider: json['provider'] as String? ?? 'rules',
    );

Map<String, dynamic> _$AnalysisPlanToJson(_AnalysisPlan instance) =>
    <String, dynamic>{
      'denoise': instance.denoise,
      'enhance_contrast': instance.enhanceContrast,
      'reason': instance.reason,
      'provider': instance.provider,
    };

_Prediction _$PredictionFromJson(Map<String, dynamic> json) => _Prediction(
  produce: json['produce'] as String?,
  freshness: json['freshness'] as String?,
  confidence: (json['confidence'] as num?)?.toDouble() ?? 0,
  margin: (json['margin'] as num?)?.toDouble() ?? 0,
  alternatives:
      (json['alternatives'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, (e as num).toDouble()),
      ) ??
      const <String, double>{},
  basis: json['basis'] as String?,
);

Map<String, dynamic> _$PredictionToJson(_Prediction instance) =>
    <String, dynamic>{
      'produce': instance.produce,
      'freshness': instance.freshness,
      'confidence': instance.confidence,
      'margin': instance.margin,
      'alternatives': instance.alternatives,
      'basis': instance.basis,
    };

_DecisionCheck _$DecisionCheckFromJson(Map<String, dynamic> json) =>
    _DecisionCheck(
      id: json['id'] as String?,
      title: json['title'] as String? ?? 'Verification check',
      passed: json['passed'] as bool? ?? false,
      detail: json['detail'] as String? ?? '',
    );

Map<String, dynamic> _$DecisionCheckToJson(_DecisionCheck instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'passed': instance.passed,
      'detail': instance.detail,
    };

_DecisionExplanation _$DecisionExplanationFromJson(Map<String, dynamic> json) =>
    _DecisionExplanation(
      summary: json['summary'] as String?,
      nextStep: json['next_step'] as String?,
      checks:
          (json['checks'] as List<dynamic>?)
              ?.map((e) => DecisionCheck.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <DecisionCheck>[],
      mirroredPrediction: json['mirrored_prediction'] == null
          ? null
          : Prediction.fromJson(
              json['mirrored_prediction'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$DecisionExplanationToJson(
  _DecisionExplanation instance,
) => <String, dynamic>{
  'summary': instance.summary,
  'next_step': instance.nextStep,
  'checks': instance.checks.map((e) => e.toJson()).toList(),
  'mirrored_prediction': instance.mirroredPrediction?.toJson(),
};

_StorageGuidance _$StorageGuidanceFromJson(Map<String, dynamic> json) =>
    _StorageGuidance(
      advice: json['advice'] as String,
      source: json['source'] as String?,
      sourceUrl: json['source_url'] as String?,
    );

Map<String, dynamic> _$StorageGuidanceToJson(_StorageGuidance instance) =>
    <String, dynamic>{
      'advice': instance.advice,
      'source': instance.source,
      'source_url': instance.sourceUrl,
    };

_Assessment _$AssessmentFromJson(Map<String, dynamic> json) => _Assessment(
  id: json['id'] as String? ?? '',
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  status:
      $enumDecodeNullable(
        _$AssessmentStatusEnumMap,
        json['status'],
        unknownValue: AssessmentStatus.uncertain,
      ) ??
      AssessmentStatus.uncertain,
  quality: json['quality'] == null
      ? null
      : ImageQuality.fromJson(json['quality'] as Map<String, dynamic>),
  plan: json['plan'] == null
      ? null
      : AnalysisPlan.fromJson(json['plan'] as Map<String, dynamic>),
  prediction: json['prediction'] == null
      ? null
      : Prediction.fromJson(json['prediction'] as Map<String, dynamic>),
  indicators:
      (json['indicators'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, (e as num).toDouble()),
      ) ??
      const <String, double>{},
  storage: json['storage'] == null
      ? null
      : StorageGuidance.fromJson(json['storage'] as Map<String, dynamic>),
  stages:
      (json['stages'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  notes:
      (json['notes'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  modelMode: json['model_mode'] as String?,
  explanation: json['explanation'] == null
      ? null
      : DecisionExplanation.fromJson(
          json['explanation'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$AssessmentToJson(_Assessment instance) =>
    <String, dynamic>{
      'id': instance.id,
      'created_at': instance.createdAt?.toIso8601String(),
      'status': _$AssessmentStatusEnumMap[instance.status]!,
      'quality': instance.quality?.toJson(),
      'plan': instance.plan?.toJson(),
      'prediction': instance.prediction?.toJson(),
      'indicators': instance.indicators,
      'storage': instance.storage?.toJson(),
      'stages': instance.stages,
      'notes': instance.notes,
      'model_mode': instance.modelMode,
      'explanation': instance.explanation?.toJson(),
    };

const _$AssessmentStatusEnumMap = {
  AssessmentStatus.verified: 'verified',
  AssessmentStatus.uncertain: 'uncertain',
  AssessmentStatus.retake: 'retake',
  AssessmentStatus.modelUnavailable: 'model_unavailable',
};

_Inspection _$InspectionFromJson(Map<String, dynamic> json) => _Inspection(
  quality: ImageQuality.fromJson(json['quality'] as Map<String, dynamic>),
  plan: AnalysisPlan.fromJson(json['plan'] as Map<String, dynamic>),
  visualizations:
      (json['visualizations'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, e as String),
      ) ??
      const <String, String>{},
  histogram:
      (json['histogram'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(
          k,
          (e as List<dynamic>).map((e) => (e as num).toDouble()).toList(),
        ),
      ) ??
      const <String, List<double>>{},
  featureMode: json['feature_mode'] as String? ?? '',
);

Map<String, dynamic> _$InspectionToJson(_Inspection instance) =>
    <String, dynamic>{
      'quality': instance.quality.toJson(),
      'plan': instance.plan.toJson(),
      'visualizations': instance.visualizations,
      'histogram': instance.histogram,
      'feature_mode': instance.featureMode,
    };
