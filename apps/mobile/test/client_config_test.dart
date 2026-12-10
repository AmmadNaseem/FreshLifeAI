import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freshlife_mobile/core/config/client_config.dart';
import 'package:freshlife_mobile/core/config/client_config_repository.dart';
import 'package:freshlife_mobile/core/network/api_client.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, Object> _serverConfig({int historyLimit = 5}) => {
  'app_name': 'FreshLife Server',
  'request_timeout_seconds': 45,
  'connection_timeout_seconds': 4,
  'max_upload_bytes': 2048,
  'photo_max_width': 1600,
  'photo_quality': 80,
  'history_limit': historyLimit,
  'onboarding_enabled': false,
  'scan_duration_ms': 1200,
};

ProviderContainer _container(http.Client client) {
  final container = ProviderContainer(
    overrides: [
      apiClientProvider.overrideWith(
        (ref) => ApiClient(
          client: client,
          config: () => ref.read(clientConfigProvider),
        ),
      ),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('Starts from the build bootstrap', () {
    SharedPreferences.setMockInitialValues({});
    final container = _container(
      MockClient((_) async => http.Response('', 500)),
    );
    expect(container.read(clientConfigProvider), ClientConfig.bootstrap);
    expect(ClientConfig.bootstrap.problems, isEmpty);
  });

  test('Server settings apply at runtime and are cached', () async {
    SharedPreferences.setMockInitialValues({});
    final container = _container(
      MockClient((request) async {
        expect(request.url.path, '/api/v1/client-config');
        return http.Response(jsonEncode(_serverConfig()), 200);
      }),
    );
    expect(
      await container.read(clientConfigProvider.notifier).refresh(),
      isTrue,
    );
    final config = container.read(clientConfigProvider);
    expect(config.appName, 'FreshLife Server');
    expect(config.historyLimit, 5);
    expect(config.scanDuration, const Duration(milliseconds: 1200));
    final api = container.read(apiClientProvider);
    expect(api.timeout, const Duration(seconds: 45));
    expect(api.maxUploadBytes, 2048);

    // A later offline start uses the cached copy.
    final offline = _container(
      MockClient((_) async => throw http.ClientException('offline')),
    );
    await offline.read(clientConfigProvider.notifier).restore();
    expect(
      await offline.read(clientConfigProvider.notifier).refresh(),
      isFalse,
    );
    expect(offline.read(clientConfigProvider).historyLimit, 5);
  });

  test(
    'Invalid server settings are rejected and the current ones kept',
    () async {
      SharedPreferences.setMockInitialValues({});
      final container = _container(
        MockClient(
          (_) async =>
              http.Response(jsonEncode(_serverConfig(historyLimit: 0)), 200),
        ),
      );
      expect(
        await container.read(clientConfigProvider.notifier).refresh(),
        isFalse,
      );
      expect(container.read(clientConfigProvider), ClientConfig.bootstrap);
    },
  );
}
