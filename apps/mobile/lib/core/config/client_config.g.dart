// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_config.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ClientConfig _$ClientConfigFromJson(Map<String, dynamic> json) =>
    _ClientConfig(
      appName: json['app_name'] as String,
      requestTimeoutSeconds: (json['request_timeout_seconds'] as num).toInt(),
      connectionTimeoutSeconds: (json['connection_timeout_seconds'] as num)
          .toInt(),
      maxUploadBytes: (json['max_upload_bytes'] as num).toInt(),
      photoMaxWidth: (json['photo_max_width'] as num).toInt(),
      photoQuality: (json['photo_quality'] as num).toInt(),
      historyLimit: (json['history_limit'] as num).toInt(),
      onboardingEnabled: json['onboarding_enabled'] as bool,
      scanDurationMs: (json['scan_duration_ms'] as num).toInt(),
    );

Map<String, dynamic> _$ClientConfigToJson(_ClientConfig instance) =>
    <String, dynamic>{
      'app_name': instance.appName,
      'request_timeout_seconds': instance.requestTimeoutSeconds,
      'connection_timeout_seconds': instance.connectionTimeoutSeconds,
      'max_upload_bytes': instance.maxUploadBytes,
      'photo_max_width': instance.photoMaxWidth,
      'photo_quality': instance.photoQuality,
      'history_limit': instance.historyLimit,
      'onboarding_enabled': instance.onboardingEnabled,
      'scan_duration_ms': instance.scanDurationMs,
    };
