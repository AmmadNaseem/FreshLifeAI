import 'package:freezed_annotation/freezed_annotation.dart';

import '../../assessment/domain/assessment.dart';

part 'comparison.freezed.dart';
part 'comparison.g.dart';

enum ComparisonPreference {
  @JsonValue('first')
  first,
  @JsonValue('second')
  second,
  @JsonValue('tie')
  tie,
  @JsonValue('incomparable')
  incomparable,
}

/// Response of `POST /api/v1/comparisons`.
@freezed
abstract class Comparison with _$Comparison {
  const factory Comparison({
    required Assessment first,
    required Assessment second,
    @JsonKey(unknownEnumValue: ComparisonPreference.incomparable)
    @Default(ComparisonPreference.incomparable)
    ComparisonPreference preferred,
    @Default('') String reason,
  }) = _Comparison;

  factory Comparison.fromJson(Map<String, dynamic> json) =>
      _$ComparisonFromJson(json);
}
