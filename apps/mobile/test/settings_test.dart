import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freshlife_mobile/controllers/freshlife_controller.dart';
import 'package:freshlife_mobile/core/theme/app_theme.dart';
import 'package:freshlife_mobile/screens/settings_screen.dart';
import 'package:freshlife_mobile/screens/onboarding_screen.dart';
import 'package:freshlife_mobile/services/api_client.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Settings tests and persists a custom server address', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'onboarding-complete': true});
    final controller = FreshLifeController(
      connectionClientFactory: (address) => ApiClient(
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
    );
    addTearDown(controller.dispose);
    await controller.initialize();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.theme,
        home: Scaffold(body: SettingsScreen(controller: controller)),
      ),
    );
    await tester.enterText(find.byType(TextField), 'http://192.168.137.1:8123');
    await tester.ensureVisible(find.text('Test & save'));
    await tester.tap(find.text('Test & save'));
    await tester.pumpAndSettle();
    expect(controller.api.baseUrl, 'http://192.168.137.1:8123');
    expect(
      (await SharedPreferences.getInstance()).getString('api-base-url'),
      controller.api.baseUrl,
    );
    expect(find.text('Connected · model ready'), findsWidgets);
  });

  test('Failed health check preserves the previous saved address', () async {
    SharedPreferences.setMockInitialValues({
      'api-base-url': 'http://192.168.137.1:8000',
      'hotspot-default-migrated': true,
    });
    final controller = FreshLifeController(
      connectionClientFactory: (address) => ApiClient(
        baseUrl: address,
        client: MockClient(
          (request) async => throw http.ClientException('offline'),
        ),
      ),
    );
    addTearDown(controller.dispose);
    await controller.initialize();
    await expectLater(
      controller.connect('http://192.168.137.1:8123'),
      throwsA(isA<ApiFailure>()),
    );
    expect(controller.api.baseUrl, 'http://192.168.137.1:8000');
    expect(
      (await SharedPreferences.getInstance()).getString('api-base-url'),
      controller.api.baseUrl,
    );
  });

  testWidgets('Welcome flow completes only after the third page', (
    tester,
  ) async {
    var completed = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.theme,
        home: OnboardingScreen(
          onComplete: () async {
            completed = true;
          },
        ),
      ),
    );
    for (final label in ['Get started', 'Next', 'Start exploring']) {
      expect(completed, false);
      await tester.scrollUntilVisible(find.text(label), 160);
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }
    expect(completed, true);
  });
}
