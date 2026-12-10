import 'dart:convert';
import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';

part 'assessment.freezed.dart';
part 'assessment.g.dart';

/// Outcome of the server-side verification step.
enum AssessmentStatus {
  @JsonValue('verified')
  verified('verified'),
  @JsonValue('uncertain')
  uncertain('uncertain'),
  @JsonValue('retake')
  retake('retake'),
  @JsonValue('model_unavailable')
  modelUnavailable('model_unavailable');

  const AssessmentStatus(this.label);

  /// The wire value, which is also what the report shows.
  final String label;
}

@freezed
abstract class ImageQuality with _$ImageQuality {
  const factory ImageQuality({
    double? blurScore,
    double? brightness,
    double? noise,
    @Default(false) bool acceptable,
    @Default(<String>[]) List<String> issues,
    double? blurEffect,
    double? sceneBrightness,
    @Default(false) bool blurred,
    @Default(false) bool underexposed,
    @Default(false) bool overexposed,
    @Default(<String>[]) List<String> corrections,
    String? measuredOn,
  }) = _ImageQuality;

  factory ImageQuality.fromJson(Map<String, dynamic> json) =>
      _$ImageQualityFromJson(json);
}

@freezed
abstract class AnalysisPlan with _$AnalysisPlan {
  const factory AnalysisPlan({
    @Default(false) bool denoise,
    @Default(false) bool enhanceContrast,
    @Default('none') String sharpen,
    @Default('none') String exposure,
    @Default('') String reason,
    @Default('rules') String provider,
  }) = _AnalysisPlan;

  factory AnalysisPlan.fromJson(Map<String, dynamic> json) =>
      _$AnalysisPlanFromJson(json);
}

@freezed
abstract class Prediction with _$Prediction {
  const Prediction._();

  const factory Prediction({
    String? produce,
    String? freshness,
    @Default(0) double confidence,
    @Default(0) double margin,
    @Default(<String, double>{}) Map<String, double> alternatives,
    String? basis,
  }) = _Prediction;

  factory Prediction.fromJson(Map<String, dynamic> json) =>
      _$PredictionFromJson(json);

  /// Alternatives ordered from most to least likely.
  List<MapEntry<String, double>> get rankedAlternatives =>
      alternatives.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
}

@freezed
abstract class DecisionCheck with _$DecisionCheck {
  const factory DecisionCheck({
    String? id,
    @Default('Verification check') String title,
    @Default(false) bool passed,
    @Default('') String detail,
  }) = _DecisionCheck;

  factory DecisionCheck.fromJson(Map<String, dynamic> json) =>
      _$DecisionCheckFromJson(json);
}

@freezed
abstract class DecisionExplanation with _$DecisionExplanation {
  const factory DecisionExplanation({
    String? summary,
    String? nextStep,
    @Default(<DecisionCheck>[]) List<DecisionCheck> checks,
    Prediction? mirroredPrediction,
  }) = _DecisionExplanation;

  factory DecisionExplanation.fromJson(Map<String, dynamic> json) =>
      _$DecisionExplanationFromJson(json);
}

/// What to do with the item, given its predicted freshness.
enum AdviceAction {
  @JsonValue('store')
  store('Store'),
  @JsonValue('use_soon')
  useSoon('Use soon'),
  @JsonValue('discard')
  discard('Discard safely');

  const AdviceAction(this.label);

  final String label;
}

@freezed
abstract class Citation with _$Citation {
  const factory Citation({
    @Default('') String id,
    @Default('') String title,
    @Default('') String url,
  }) = _Citation;

  factory Citation.fromJson(Map<String, dynamic> json) =>
      _$CitationFromJson(json);
}

@freezed
abstract class ShelfLife with _$ShelfLife {
  const factory ShelfLife({
    @Default('') String place,
    @Default('') String duration,
    String? note,
    @Default('') String source,
  }) = _ShelfLife;

  factory ShelfLife.fromJson(Map<String, dynamic> json) =>
      _$ShelfLifeFromJson(json);
}

/// Storage advice. Every field after [sourceUrl] comes from the cited
/// knowledge base and is absent in reports saved by older versions.
@freezed
abstract class StorageGuidance with _$StorageGuidance {
  const StorageGuidance._();

  const factory StorageGuidance({
    required String advice,
    String? source,
    String? sourceUrl,
    String? produce,
    String? freshness,
    @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)
    AdviceAction? action,
    String? freshnessGuidance,
    String? location,
    @Default(<ShelfLife>[]) List<ShelfLife> shelfLife,
    String? idealTemperature,
    String? ethylene,
    String? keepApart,
    @Default(<String>[]) List<String> safety,
    @Default(<Citation>[]) List<Citation> citations,
    @Default('template') String phrasedBy,
    String? knowledgeVersion,
  }) = _StorageGuidance;

  /// True for advice built from the knowledge base, with its citations.
  bool get grounded => citations.isNotEmpty;

  factory StorageGuidance.fromJson(Map<String, dynamic> json) =>
      _$StorageGuidanceFromJson(json);
}

/// A discoloured area; the box is given as fractions of the overlay size.
@freezed
abstract class SpoilageRegion with _$SpoilageRegion {
  const factory SpoilageRegion({
    @Default(0) double x,
    @Default(0) double y,
    @Default(0) double width,
    @Default(0) double height,
    @Default(0) double areaPercent,
    @Default(0) double modelEvidence,
  }) = _SpoilageRegion;

  factory SpoilageRegion.fromJson(Map<String, dynamic> json) =>
      _$SpoilageRegionFromJson(json);
}

/// Occlusion-sensitivity heatmap with colour-defect outlines.
///
/// The heatmap shows where covering the produce lowered the classifier's
/// probability of Semi-fresh or Rotten; the area is a colour estimate.
@freezed
abstract class SpoilageMap with _$SpoilageMap {
  const SpoilageMap._();

  const factory SpoilageMap({
    @Default('') String method,
    @Default('Semi-fresh or Rotten') String target,
    required String overlay,
    @Default(0) int width,
    @Default(0) int height,
    @Default(0) double baselineScore,
    @Default(0) double peakEvidence,

    /// Null when the produce could not be separated from the background.
    double? affectedAreaPercent,
    @Default(<SpoilageRegion>[]) List<SpoilageRegion> regions,
    @Default('') String legend,
    @Default(<String>[]) List<String> notes,
  }) = _SpoilageMap;

  factory SpoilageMap.fromJson(Map<String, dynamic> json) =>
      _$SpoilageMapFromJson(json);

  /// The overlay's JPEG bytes from its data URL, or null when it is malformed.
  Uint8List? get overlayBytes {
    final comma = overlay.indexOf(',');
    if (comma < 0) return null;
    try {
      return base64Decode(overlay.substring(comma + 1));
    } on FormatException {
      return null;
    }
  }
}

/// Readable names of the sharpening methods the agent can choose.
const sharpenLabels = {
  'unsharp_mask': 'unsharp mask',
  'wiener': 'Wiener deconvolution',
  'richardson_lucy': 'Richardson-Lucy deconvolution',
};

/// Outcome of one agent attempt.
enum AgentOutcome {
  @JsonValue('verified')
  verified('verified'),
  @JsonValue('uncertain')
  uncertain('uncertain'),
  @JsonValue('model_unavailable')
  modelUnavailable('model unavailable');

  const AgentOutcome(this.label);

  final String label;
}

/// One plan, preprocess, classify and verify pass of the assessment agent.
@freezed
abstract class AgentStep with _$AgentStep {
  const AgentStep._();

  const factory AgentStep({
    @Default(1) int attempt,
    @Default(AnalysisPlan()) AnalysisPlan plan,
    Prediction? prediction,
    @JsonKey(unknownEnumValue: AgentOutcome.uncertain)
    @Default(AgentOutcome.uncertain)
    AgentOutcome outcome,
    @Default(<String>[]) List<String> failedChecks,
    @Default(false) bool selected,
    ImageQuality? qualityAfter,
  }) = _AgentStep;

  factory AgentStep.fromJson(Map<String, dynamic> json) =>
      _$AgentStepFromJson(json);

  /// Readable preprocessing, such as "denoise + contrast boost".
  String get planLabel {
    final steps = [
      if (plan.denoise) 'denoise',
      if (plan.enhanceContrast) 'contrast boost',
      if (plan.sharpen != 'none') sharpenLabels[plan.sharpen] ?? plan.sharpen,
      if (plan.exposure != 'none') plan.exposure,
    ];
    return steps.isEmpty ? 'no preprocessing' : steps.join(' + ');
  }
}

/// A produce quality report returned by `POST /api/v1/assessments`.
///
/// Fields the API always sends are still tolerant of absence, because reports
/// saved by older app versions are decoded with this model too.
@freezed
abstract class Assessment with _$Assessment {
  const Assessment._();

  const factory Assessment({
    @Default('') String id,
    DateTime? createdAt,
    @JsonKey(unknownEnumValue: AssessmentStatus.uncertain)
    @Default(AssessmentStatus.uncertain)
    AssessmentStatus status,
    ImageQuality? quality,
    AnalysisPlan? plan,
    Prediction? prediction,
    @Default(<String, double>{}) Map<String, double> indicators,
    StorageGuidance? storage,
    @Default(<String>[]) List<String> stages,
    @Default(<String>[]) List<String> notes,
    String? modelMode,
    DecisionExplanation? explanation,
    SpoilageMap? spoilageMap,
    @Default(<AgentStep>[]) List<AgentStep> agentTrace,
  }) = _Assessment;

  factory Assessment.fromJson(Map<String, dynamic> json) =>
      _$AssessmentFromJson(json);

  bool get verified => status == AssessmentStatus.verified;
  String get produce => prediction?.produce ?? 'Image assessment';
  String get freshness => prediction?.freshness ?? 'No prediction';
  double get confidence => prediction?.confidence ?? 0;
  String? get storageAdvice => storage?.advice;
  String get planner => plan?.provider ?? 'rules';
  String? get explanationSummary => explanation?.summary;
  String? get nextStep => explanation?.nextStep;
  String? get modelBasis => prediction?.basis;
  List<DecisionCheck> get verificationChecks => explanation?.checks ?? const [];
  List<MapEntry<String, double>> get rankedAlternatives =>
      prediction?.rankedAlternatives ?? const [];
  double? get brownPixelFraction => indicators['brown_pixel_fraction'];
}

/// Response of `POST /api/v1/inspections`.
@freezed
abstract class Inspection with _$Inspection {
  const factory Inspection({
    required ImageQuality quality,
    required AnalysisPlan plan,
    @Default(<String, String>{}) Map<String, String> visualizations,
    @Default(<String, List<double>>{}) Map<String, List<double>> histogram,
    @Default('') String featureMode,
  }) = _Inspection;

  factory Inspection.fromJson(Map<String, dynamic> json) =>
      _$InspectionFromJson(json);
}
