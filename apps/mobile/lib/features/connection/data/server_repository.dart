import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/config/client_config_repository.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/preferences.dart';
import '../domain/server_health.dart';

/// Builds a short-lived client that probes an address before it is saved.
typedef ServerProbeFactory = ApiClient Function(String address);

final serverProbeFactoryProvider = Provider<ServerProbeFactory>(
  (ref) =>
      (address) => ApiClient(
        baseUrl: address,
        timeout: ref.read(clientConfigProvider).connectionTimeout,
      ),
);

final serverRepositoryProvider = Provider<ServerRepository>(
  (ref) => ServerRepository(
    api: ref.watch(apiClientProvider),
    preferences: ref.watch(preferencesProvider),
    probeFactory: ref.watch(serverProbeFactoryProvider),
  ),
);

/// Owns the server address: the saved value, its one-time hotspot migration,
/// and the address the shared [ApiClient] talks to.
class ServerRepository {
  ServerRepository({
    required this._api,
    required this._preferences,
    required this._probeFactory,
  });

  final ApiClient _api;
  final PreferencesLoader _preferences;
  final ServerProbeFactory _probeFactory;

  String get address => _api.baseUrl;

  /// Points the API client at the saved address, migrating addresses that
  /// older builds saved by default ([AppConfig.legacyApiBaseUrls]) to
  /// [AppConfig.apiBaseUrl] once.
  Future<String> restore() async {
    final prefs = await _preferences();
    var saved = prefs.getString(PreferenceKeys.serverAddress);
    if (prefs.getBool(PreferenceKeys.hotspotMigrated) != true) {
      if (AppConfig.legacyApiBaseUrls.contains(saved)) {
        saved = AppConfig.apiBaseUrl;
        await _save(saved);
      }
      await prefs.setBool(PreferenceKeys.hotspotMigrated, true);
    }
    _api.setBaseUrl(saved ?? AppConfig.apiBaseUrl);
    return _api.baseUrl;
  }

  /// Checks that [address] is a compatible FreshLife API, then saves it.
  /// The previous address stays in use when the check fails.
  Future<ServerHealth> connect(String address) async {
    final normalized = ApiClient.normalizeUrl(address);
    final probe = _probeFactory(normalized);
    try {
      final health = await checkHealth(probe);
      await _save(normalized);
      _api.setBaseUrl(normalized);
      return health;
    } finally {
      probe.close();
    }
  }

  /// `GET /api/v1/health` on [client].
  static Future<ServerHealth> checkHealth(ApiClient client) async {
    final json = await client.getJson('health');
    if (json['status'] != 'ok' || json['model_ready'] is! bool) {
      throw const ApiFailure('This address is not a compatible FreshLife API.');
    }
    return ApiClient.parse(json, ServerHealth.fromJson);
  }

  Future<void> _save(String address) async {
    final prefs = await _preferences();
    if (!await prefs.setString(PreferenceKeys.serverAddress, address)) {
      throw const ApiFailure(
        'Connection works, but the address could not be saved.',
      );
    }
  }
}
