import 'package:freezed_annotation/freezed_annotation.dart';

part 'server_health.freezed.dart';
part 'server_health.g.dart';

/// Response of `GET /api/v1/health`.
@freezed
abstract class ServerHealth with _$ServerHealth {
  const factory ServerHealth({
    required String status,
    required bool modelReady,
    String? featureMode,
    String? appName,
    String? plannerProvider,
    bool? plannerConfigured,
  }) = _ServerHealth;

  factory ServerHealth.fromJson(Map<String, dynamic> json) =>
      _$ServerHealthFromJson(json);
}
