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
  }) = _ImageQuality;

  factory ImageQuality.fromJson(Map<String, dynamic> json) =>
      _$ImageQualityFromJson(json);
}

@freezed
abstract class AnalysisPlan with _$AnalysisPlan {
  const factory AnalysisPlan({
    @Default(false) bool denoise,
    @Default(false) bool enhanceContrast,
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

@freezed
abstract class StorageGuidance with _$StorageGuidance {
  const factory StorageGuidance({
    required String advice,
    String? source,
    String? sourceUrl,
  }) = _StorageGuidance;

  factory StorageGuidance.fromJson(Map<String, dynamic> json) =>
      _$StorageGuidanceFromJson(json);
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
