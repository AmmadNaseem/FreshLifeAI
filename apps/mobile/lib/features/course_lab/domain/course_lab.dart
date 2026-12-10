import 'package:freezed_annotation/freezed_annotation.dart';

part 'course_lab.freezed.dart';
part 'course_lab.g.dart';

enum TechniqueStatus {
  @JsonValue('complete')
  complete('complete'),
  @JsonValue('requires_second_frame')
  requiresSecondFrame('requires_second_frame'),
  @JsonValue('no_features')
  noFeatures('no_features');

  const TechniqueStatus(this.wire);
  final String wire;

  String get label => wire.replaceAll('_', ' ');
}

@freezed
abstract class TechniqueOutput with _$TechniqueOutput {
  const factory TechniqueOutput({
    @Default('') String id,
    required String title,
    required String purpose,
    required String interpretation,
    String? image,
    @JsonKey(unknownEnumValue: TechniqueStatus.complete)
    @Default(TechniqueStatus.complete)
    TechniqueStatus status,
    @Default(<String, double>{}) Map<String, double> metrics,
  }) = _TechniqueOutput;

  factory TechniqueOutput.fromJson(Map<String, dynamic> json) =>
      _$TechniqueOutputFromJson(json);
}

/// Response of `POST /api/v1/course-lab`.
@freezed
abstract class CourseLab with _$CourseLab {
  const factory CourseLab({
    @Default(<TechniqueOutput>[]) List<TechniqueOutput> techniques,
    @Default(<String>[]) List<String> notes,
  }) = _CourseLab;

  factory CourseLab.fromJson(Map<String, dynamic> json) =>
      _$CourseLabFromJson(json);
}
