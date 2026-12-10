// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'comparison.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Comparison _$ComparisonFromJson(Map<String, dynamic> json) => _Comparison(
  first: Assessment.fromJson(json['first'] as Map<String, dynamic>),
  second: Assessment.fromJson(json['second'] as Map<String, dynamic>),
  preferred:
      $enumDecodeNullable(
        _$ComparisonPreferenceEnumMap,
        json['preferred'],
        unknownValue: ComparisonPreference.incomparable,
      ) ??
      ComparisonPreference.incomparable,
  reason: json['reason'] as String? ?? '',
);

Map<String, dynamic> _$ComparisonToJson(_Comparison instance) =>
    <String, dynamic>{
      'first': instance.first.toJson(),
      'second': instance.second.toJson(),
      'preferred': _$ComparisonPreferenceEnumMap[instance.preferred]!,
      'reason': instance.reason,
    };

const _$ComparisonPreferenceEnumMap = {
  ComparisonPreference.first: 'first',
  ComparisonPreference.second: 'second',
  ComparisonPreference.tie: 'tie',
  ComparisonPreference.incomparable: 'incomparable',
};
