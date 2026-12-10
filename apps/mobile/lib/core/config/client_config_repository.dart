import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/api_client.dart';
import '../storage/preferences.dart';
import 'client_config.dart';

final clientConfigRepositoryProvider = Provider<ClientConfigRepository>(
  (ref) => ClientConfigRepository(
    api: ref.watch(apiClientProvider),
    preferences: ref.watch(preferencesProvider),
  ),
);

/// Loads [ClientConfig] from the server and keeps the last good copy on the
/// device for offline starts.
class ClientConfigRepository {
  ClientConfigRepository({required this._api, required this._preferences});

  final ApiClient _api;
  final PreferencesLoader _preferences;

  /// The copy saved after the last successful [fetch], if it is still valid.
  Future<ClientConfig?> cached() async {
    final saved = (await _preferences()).getString(PreferenceKeys.clientConfig);
    if (saved == null) return null;
    try {
      final config = ClientConfig.fromJson(
        jsonDecode(saved) as Map<String, dynamic>,
      );
      return config.problems.isEmpty ? config : null;
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }

  /// `GET /api/v1/client-config` from the connected server, saved for later.
  Future<ClientConfig> fetch() async {
    final config = ApiClient.parse(
      await _api.getJson('client-config'),
      ClientConfig.fromJson,
    );
    if (config.problems.isNotEmpty) {
      throw ApiFailure(
        'The server sent invalid app settings: ${config.problems.join('; ')}.',
      );
    }
    await (await _preferences()).setString(
      PreferenceKeys.clientConfig,
      jsonEncode(config.toJson()),
    );
    return config;
  }
}

final clientConfigProvider =
    NotifierProvider<ClientConfigController, ClientConfig>(
      ClientConfigController.new,
    );

/// The runtime settings every feature reads. Starts from the build bootstrap,
/// then the device cache, then the server.
class ClientConfigController extends Notifier<ClientConfig> {
  @override
  ClientConfig build() => ClientConfig.bootstrap;

  /// Applies the cached server settings, if any.
  Future<void> restore() async {
    final cached = await ref.read(clientConfigRepositoryProvider).cached();
    if (cached != null && ref.mounted) state = cached;
  }

  /// Fetches the server's current settings. Returns false, keeping the
  /// current values, when the server cannot provide them.
  Future<bool> refresh() async {
    try {
      final config = await ref.read(clientConfigRepositoryProvider).fetch();
      if (ref.mounted) state = config;
      return true;
    } on Exception {
      return false;
    }
  }
}
