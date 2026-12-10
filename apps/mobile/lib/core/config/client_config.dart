import 'package:freezed_annotation/freezed_annotation.dart';

import 'app_config.dart';

part 'client_config.freezed.dart';
part 'client_config.g.dart';

/// Settings the app applies at runtime. The server sends them from its `.env`
/// (`GET /api/v1/client-config`) on every connection, and the last copy is
/// cached on the device, so changing them needs an API restart, not a rebuild.
@freezed
abstract class ClientConfig with _$ClientConfig {
  const ClientConfig._();

  const factory ClientConfig({
    required String appName,
    required int requestTimeoutSeconds,
    required int connectionTimeoutSeconds,
    required int maxUploadBytes,
    required int photoMaxWidth,
    required int photoQuality,
    required int historyLimit,
    required bool onboardingEnabled,
    required int scanDurationMs,
  }) = _ClientConfig;

  factory ClientConfig.fromJson(Map<String, dynamic> json) =>
      _$ClientConfigFromJson(json);

  /// First-launch values from `apps/mobile/.env`, used until the server or the
  /// device cache provides newer ones.
  static const bootstrap = ClientConfig(
    appName: AppConfig.appName,
    requestTimeoutSeconds: AppConfig.requestTimeoutSeconds,
    connectionTimeoutSeconds: AppConfig.connectionTimeoutSeconds,
    maxUploadBytes: AppConfig.maxUploadBytes,
    photoMaxWidth: AppConfig.photoMaxWidth,
    photoQuality: AppConfig.photoQuality,
    historyLimit: AppConfig.historyLimit,
    onboardingEnabled: AppConfig.onboardingEnabled,
    scanDurationMs: AppConfig.scanDurationMs,
  );

  Duration get requestTimeout => Duration(seconds: requestTimeoutSeconds);
  Duration get connectionTimeout => Duration(seconds: connectionTimeoutSeconds);
  Duration get scanDuration => Duration(milliseconds: scanDurationMs);

  /// Names every out-of-range value; empty when the config is usable.
  List<String> get problems => [
    if (appName.trim().isEmpty) 'app name is empty',
    if (requestTimeoutSeconds <= 0) 'request timeout must be > 0',
    if (connectionTimeoutSeconds <= 0) 'connection timeout must be > 0',
    if (maxUploadBytes <= 0) 'upload limit must be > 0',
    if (photoMaxWidth <= 0) 'photo width must be > 0',
    if (photoQuality < 1 || photoQuality > 100) 'photo quality must be 1-100',
    if (historyLimit <= 0) 'history limit must be > 0',
    if (scanDurationMs <= 0) 'scan duration must be > 0',
  ];
}
