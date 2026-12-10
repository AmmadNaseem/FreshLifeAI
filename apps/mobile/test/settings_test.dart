import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freshlife_mobile/app/app_session.dart';
import 'package:freshlife_mobile/core/network/api_client.dart';
import 'package:freshlife_mobile/core/theme/app_theme.dart';
import 'package:freshlife_mobile/features/connection/data/server_repository.dart';
import 'package:freshlife_mobile/features/connection/ui/settings_screen.dart';
import 'package:freshlife_mobile/features/onboarding/data/onboarding_repository.dart';
import 'package:freshlife_mobile/features/onboarding/ui/onboarding_screen.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _RecordingOnboarding implements OnboardingRepository {
  var completed = false;
  @override
  Future<bool> isComplete() async => completed;
  @override
  Future<void> complete() async => completed = true;
}

void main() {
  testWidgets('Settings tests and persists a custom server address', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'onboarding-complete': true});
    final container = ProviderContainer(
      overrides: [
        serverProbeFactoryProvider.overrideWithValue(
          (address) => ApiClient(
            baseUrl: address,
            client: MockClient((request) async {
              expect(
                request.url.toString(),
                'http://192.168.137.1:8123/api/v1/health',
              );
              return http.Response(
                jsonEncode({'status': 'ok', 'model_ready': true}),
                200,
              );
            }),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    await container.read(appSessionProvider.notifier).initialize();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.theme,
          home: const Scaffold(body: SettingsScreen()),
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), 'http://192.168.137.1:8123');
    await tester.ensureVisible(find.text('Test & save'));
    await tester.tap(find.text('Test & save'));
    await tester.pumpAndSettle();
    final api = container.read(apiClientProvider);
    expect(api.baseUrl, 'http://192.168.137.1:8123');
    expect(
      (await SharedPreferences.getInstance()).getString('api-base-url'),
      api.baseUrl,
    );
    expect(find.text('Connected · model ready'), findsWidgets);
  });

  test('Failed health check preserves the previous saved address', () async {
    SharedPreferences.setMockInitialValues({
      'api-base-url': 'http://192.168.137.1:8000',
      'hotspot-default-migrated': true,
    });
    final container = ProviderContainer(
      overrides: [
        serverProbeFactoryProvider.overrideWithValue(
          (address) => ApiClient(
            baseUrl: address,
            client: MockClient(
              (request) async => throw http.ClientException('offline'),
            ),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    await container.read(appSessionProvider.notifier).initialize();
    await expectLater(
      container
          .read(serverRepositoryProvider)
          .connect('http://192.168.137.1:8123'),
      throwsA(isA<ApiFailure>()),
    );
    final api = container.read(apiClientProvider);
    expect(api.baseUrl, 'http://192.168.137.1:8000');
    expect(
      (await SharedPreferences.getInstance()).getString('api-base-url'),
      api.baseUrl,
    );
  });

  testWidgets('Welcome flow completes only after the third page', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final onboarding = _RecordingOnboarding();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [onboardingRepositoryProvider.overrideWithValue(onboarding)],
        child: MaterialApp(
          theme: AppTheme.theme,
          home: const OnboardingScreen(),
        ),
      ),
    );
    for (final label in ['Get started', 'Next', 'Start exploring']) {
      expect(onboarding.completed, false);
      await tester.scrollUntilVisible(find.text(label), 160);
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }
    expect(onboarding.completed, true);
  });
}
