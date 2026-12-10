// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'server_health.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ServerHealth _$ServerHealthFromJson(Map<String, dynamic> json) =>
    _ServerHealth(
      status: json['status'] as String,
      modelReady: json['model_ready'] as bool,
      featureMode: json['feature_mode'] as String?,
      appName: json['app_name'] as String?,
      plannerProvider: json['planner_provider'] as String?,
      plannerConfigured: json['planner_configured'] as bool?,
    );

Map<String, dynamic> _$ServerHealthToJson(_ServerHealth instance) =>
    <String, dynamic>{
      'status': instance.status,
      'model_ready': instance.modelReady,
      'feature_mode': instance.featureMode,
      'app_name': instance.appName,
      'planner_provider': instance.plannerProvider,
      'planner_configured': instance.plannerConfigured,
    };
