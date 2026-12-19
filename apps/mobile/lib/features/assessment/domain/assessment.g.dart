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
      blurEffect: (json['blur_effect'] as num?)?.toDouble(),
      sceneBrightness: (json['scene_brightness'] as num?)?.toDouble(),
      blurred: json['blurred'] as bool? ?? false,
      underexposed: json['underexposed'] as bool? ?? false,
      overexposed: json['overexposed'] as bool? ?? false,
      corrections:
          (json['corrections'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      measuredOn: json['measured_on'] as String?,
    );

Map<String, dynamic> _$ImageQualityToJson(_ImageQuality instance) =>
    <String, dynamic>{
      'blur_score': instance.blurScore,
      'brightness': instance.brightness,
      'noise': instance.noise,
      'acceptable': instance.acceptable,
      'issues': instance.issues,
      'blur_effect': instance.blurEffect,
      'scene_brightness': instance.sceneBrightness,
      'blurred': instance.blurred,
      'underexposed': instance.underexposed,
      'overexposed': instance.overexposed,
      'corrections': instance.corrections,
      'measured_on': instance.measuredOn,
    };

_AnalysisPlan _$AnalysisPlanFromJson(Map<String, dynamic> json) =>
    _AnalysisPlan(
      denoise: json['denoise'] as bool? ?? false,
      enhanceContrast: json['enhance_contrast'] as bool? ?? false,
      sharpen: json['sharpen'] as String? ?? 'none',
      exposure: json['exposure'] as String? ?? 'none',
      reason: json['reason'] as String? ?? '',
      provider: json['provider'] as String? ?? 'rules',
    );

Map<String, dynamic> _$AnalysisPlanToJson(_AnalysisPlan instance) =>
    <String, dynamic>{
      'denoise': instance.denoise,
      'enhance_contrast': instance.enhanceContrast,
      'sharpen': instance.sharpen,
      'exposure': instance.exposure,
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

_Citation _$CitationFromJson(Map<String, dynamic> json) => _Citation(
  id: json['id'] as String? ?? '',
  title: json['title'] as String? ?? '',
  url: json['url'] as String? ?? '',
);

Map<String, dynamic> _$CitationToJson(_Citation instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'url': instance.url,
};

_ShelfLife _$ShelfLifeFromJson(Map<String, dynamic> json) => _ShelfLife(
  place: json['place'] as String? ?? '',
  duration: json['duration'] as String? ?? '',
  note: json['note'] as String?,
  source: json['source'] as String? ?? '',
);

Map<String, dynamic> _$ShelfLifeToJson(_ShelfLife instance) =>
    <String, dynamic>{
      'place': instance.place,
      'duration': instance.duration,
      'note': instance.note,
      'source': instance.source,
    };

_StorageGuidance _$StorageGuidanceFromJson(
  Map<String, dynamic> json,
) => _StorageGuidance(
  advice: json['advice'] as String,
  source: json['source'] as String?,
  sourceUrl: json['source_url'] as String?,
  produce: json['produce'] as String?,
  freshness: json['freshness'] as String?,
  action: $enumDecodeNullable(
    _$AdviceActionEnumMap,
    json['action'],
    unknownValue: JsonKey.nullForUndefinedEnumValue,
  ),
  freshnessGuidance: json['freshness_guidance'] as String?,
  location: json['location'] as String?,
  shelfLife:
      (json['shelf_life'] as List<dynamic>?)
          ?.map((e) => ShelfLife.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <ShelfLife>[],
  idealTemperature: json['ideal_temperature'] as String?,
  ethylene: json['ethylene'] as String?,
  keepApart: json['keep_apart'] as String?,
  safety:
      (json['safety'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  citations:
      (json['citations'] as List<dynamic>?)
          ?.map((e) => Citation.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <Citation>[],
  phrasedBy: json['phrased_by'] as String? ?? 'template',
  knowledgeVersion: json['knowledge_version'] as String?,
  grounding:
      $enumDecodeNullable(
        _$AdviceGroundingEnumMap,
        json['grounding'],
        unknownValue: AdviceGrounding.direct,
      ) ??
      AdviceGrounding.direct,
  matched:
      (json['matched'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
);

Map<String, dynamic> _$StorageGuidanceToJson(_StorageGuidance instance) =>
    <String, dynamic>{
      'advice': instance.advice,
      'source': instance.source,
      'source_url': instance.sourceUrl,
      'produce': instance.produce,
      'freshness': instance.freshness,
      'action': _$AdviceActionEnumMap[instance.action],
      'freshness_guidance': instance.freshnessGuidance,
      'location': instance.location,
      'shelf_life': instance.shelfLife.map((e) => e.toJson()).toList(),
      'ideal_temperature': instance.idealTemperature,
      'ethylene': instance.ethylene,
      'keep_apart': instance.keepApart,
      'safety': instance.safety,
      'citations': instance.citations.map((e) => e.toJson()).toList(),
      'phrased_by': instance.phrasedBy,
      'knowledge_version': instance.knowledgeVersion,
      'grounding': _$AdviceGroundingEnumMap[instance.grounding]!,
      'matched': instance.matched,
    };

const _$AdviceActionEnumMap = {
  AdviceAction.store: 'store',
  AdviceAction.useSoon: 'use_soon',
  AdviceAction.discard: 'discard',
};

const _$AdviceGroundingEnumMap = {
  AdviceGrounding.direct: 'direct',
  AdviceGrounding.retrieved: 'retrieved',
  AdviceGrounding.general: 'general',
};

_SpoilageRegion _$SpoilageRegionFromJson(Map<String, dynamic> json) =>
    _SpoilageRegion(
      x: (json['x'] as num?)?.toDouble() ?? 0,
      y: (json['y'] as num?)?.toDouble() ?? 0,
      width: (json['width'] as num?)?.toDouble() ?? 0,
      height: (json['height'] as num?)?.toDouble() ?? 0,
      areaPercent: (json['area_percent'] as num?)?.toDouble() ?? 0,
      modelEvidence: (json['model_evidence'] as num?)?.toDouble() ?? 0,
    );

Map<String, dynamic> _$SpoilageRegionToJson(_SpoilageRegion instance) =>
    <String, dynamic>{
      'x': instance.x,
      'y': instance.y,
      'width': instance.width,
      'height': instance.height,
      'area_percent': instance.areaPercent,
      'model_evidence': instance.modelEvidence,
    };

_SpoilageMap _$SpoilageMapFromJson(Map<String, dynamic> json) => _SpoilageMap(
  method: json['method'] as String? ?? '',
  target: json['target'] as String? ?? 'Semi-fresh or Rotten',
  overlay: json['overlay'] as String,
  width: (json['width'] as num?)?.toInt() ?? 0,
  height: (json['height'] as num?)?.toInt() ?? 0,
  baselineScore: (json['baseline_score'] as num?)?.toDouble() ?? 0,
  peakEvidence: (json['peak_evidence'] as num?)?.toDouble() ?? 0,
  affectedAreaPercent: (json['affected_area_percent'] as num?)?.toDouble(),
  regions:
      (json['regions'] as List<dynamic>?)
          ?.map((e) => SpoilageRegion.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <SpoilageRegion>[],
  legend: json['legend'] as String? ?? '',
  notes:
      (json['notes'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
);

Map<String, dynamic> _$SpoilageMapToJson(_SpoilageMap instance) =>
    <String, dynamic>{
      'method': instance.method,
      'target': instance.target,
      'overlay': instance.overlay,
      'width': instance.width,
      'height': instance.height,
      'baseline_score': instance.baselineScore,
      'peak_evidence': instance.peakEvidence,
      'affected_area_percent': instance.affectedAreaPercent,
      'regions': instance.regions.map((e) => e.toJson()).toList(),
      'legend': instance.legend,
      'notes': instance.notes,
    };

_AgentStep _$AgentStepFromJson(Map<String, dynamic> json) => _AgentStep(
  attempt: (json['attempt'] as num?)?.toInt() ?? 1,
  plan: json['plan'] == null
      ? const AnalysisPlan()
      : AnalysisPlan.fromJson(json['plan'] as Map<String, dynamic>),
  prediction: json['prediction'] == null
      ? null
      : Prediction.fromJson(json['prediction'] as Map<String, dynamic>),
  outcome:
      $enumDecodeNullable(
        _$AgentOutcomeEnumMap,
        json['outcome'],
        unknownValue: AgentOutcome.uncertain,
      ) ??
      AgentOutcome.uncertain,
  failedChecks:
      (json['failed_checks'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  selected: json['selected'] as bool? ?? false,
  qualityAfter: json['quality_after'] == null
      ? null
      : ImageQuality.fromJson(json['quality_after'] as Map<String, dynamic>),
);

Map<String, dynamic> _$AgentStepToJson(_AgentStep instance) =>
    <String, dynamic>{
      'attempt': instance.attempt,
      'plan': instance.plan.toJson(),
      'prediction': instance.prediction?.toJson(),
      'outcome': _$AgentOutcomeEnumMap[instance.outcome]!,
      'failed_checks': instance.failedChecks,
      'selected': instance.selected,
      'quality_after': instance.qualityAfter?.toJson(),
    };

const _$AgentOutcomeEnumMap = {
  AgentOutcome.verified: 'verified',
  AgentOutcome.uncertain: 'uncertain',
  AgentOutcome.modelUnavailable: 'model_unavailable',
  AgentOutcome.outsideTrainedClasses: 'outside_trained_classes',
};

_OpenSetCheck _$OpenSetCheckFromJson(Map<String, dynamic> json) =>
    _OpenSetCheck(
      supported: json['supported'] as bool? ?? true,
      rule: json['rule'] as String? ?? 'either',
      clipScore: (json['clip_score'] as num?)?.toDouble(),
      clipLabel: json['clip_label'] as String?,
      clipThreshold: (json['clip_threshold'] as num?)?.toDouble(),
      oodDistance: (json['ood_distance'] as num?)?.toDouble(),
      oodThreshold: (json['ood_threshold'] as num?)?.toDouble(),
      reasons:
          (json['reasons'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
    );

Map<String, dynamic> _$OpenSetCheckToJson(_OpenSetCheck instance) =>
    <String, dynamic>{
      'supported': instance.supported,
      'rule': instance.rule,
      'clip_score': instance.clipScore,
      'clip_label': instance.clipLabel,
      'clip_threshold': instance.clipThreshold,
      'ood_distance': instance.oodDistance,
      'ood_threshold': instance.oodThreshold,
      'reasons': instance.reasons,
    };

_EstimateCandidate _$EstimateCandidateFromJson(Map<String, dynamic> json) =>
    _EstimateCandidate(
      name: json['name'] as String? ?? '',
      freshness: json['freshness'] as String?,
      probability: (json['probability'] as num?)?.toDouble() ?? 0,
      source: json['source'] as String? ?? 'clip',
    );

Map<String, dynamic> _$EstimateCandidateToJson(_EstimateCandidate instance) =>
    <String, dynamic>{
      'name': instance.name,
      'freshness': instance.freshness,
      'probability': instance.probability,
      'source': instance.source,
    };

_ProduceEstimate _$ProduceEstimateFromJson(
  Map<String, dynamic> json,
) => _ProduceEstimate(
  label: json['label'] as String? ?? 'Estimated (outside the trained model)',
  abstained: json['abstained'] as bool? ?? true,
  name: json['name'] as String?,
  freshness: json['freshness'] as String?,
  confidence: (json['confidence'] as num?)?.toDouble(),
  agreement:
      $enumDecodeNullable(
        _$EstimateAgreementEnumMap,
        json['agreement'],
        unknownValue: EstimateAgreement.none,
      ) ??
      EstimateAgreement.none,
  reason: json['reason'] as String? ?? '',
  evidence:
      (json['evidence'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  candidates:
      (json['candidates'] as List<dynamic>?)
          ?.map((e) => EstimateCandidate.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <EstimateCandidate>[],
  visionModel: json['vision_model'] as String?,
  trainedClass: json['trained_class'] as String?,
);

Map<String, dynamic> _$ProduceEstimateToJson(_ProduceEstimate instance) =>
    <String, dynamic>{
      'label': instance.label,
      'abstained': instance.abstained,
      'name': instance.name,
      'freshness': instance.freshness,
      'confidence': instance.confidence,
      'agreement': _$EstimateAgreementEnumMap[instance.agreement]!,
      'reason': instance.reason,
      'evidence': instance.evidence,
      'candidates': instance.candidates.map((e) => e.toJson()).toList(),
      'vision_model': instance.visionModel,
      'trained_class': instance.trainedClass,
    };

const _$EstimateAgreementEnumMap = {
  EstimateAgreement.agree: 'agree',
  EstimateAgreement.nameOnly: 'name_only',
  EstimateAgreement.disagree: 'disagree',
  EstimateAgreement.singleSource: 'single_source',
  EstimateAgreement.none: 'none',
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
  spoilageMap: json['spoilage_map'] == null
      ? null
      : SpoilageMap.fromJson(json['spoilage_map'] as Map<String, dynamic>),
  agentTrace:
      (json['agent_trace'] as List<dynamic>?)
          ?.map((e) => AgentStep.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <AgentStep>[],
  openSet: json['open_set'] == null
      ? null
      : OpenSetCheck.fromJson(json['open_set'] as Map<String, dynamic>),
  estimate: json['estimate'] == null
      ? null
      : ProduceEstimate.fromJson(json['estimate'] as Map<String, dynamic>),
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
      'spoilage_map': instance.spoilageMap?.toJson(),
      'agent_trace': instance.agentTrace.map((e) => e.toJson()).toList(),
      'open_set': instance.openSet?.toJson(),
      'estimate': instance.estimate?.toJson(),
    };

const _$AssessmentStatusEnumMap = {
  AssessmentStatus.verified: 'verified',
  AssessmentStatus.estimated: 'estimated',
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
