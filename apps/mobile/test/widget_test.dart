import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freshlife_mobile/main.dart';
import 'package:freshlife_mobile/core/network/api_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Produce home offers capture and analysis', (tester) async {
    SharedPreferences.setMockInitialValues({'onboarding-complete': true});
    await tester.pumpWidget(const ProviderScope(child: FreshLifeApp()));
    await tester.pumpAndSettle();
    expect(find.text('FreshLife AI'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Camera'), 200);
    expect(find.text('Camera'), findsOneWidget);
    expect(find.text('Gallery'), findsOneWidget);
  });

  testWidgets('Legacy USB address migrates to hotspot once', (tester) async {
    SharedPreferences.setMockInitialValues({
      'api-base-url': 'http://127.0.0.1:8000',
      'onboarding-complete': true,
    });
    await tester.pumpWidget(const ProviderScope(child: FreshLifeApp()));
    await tester.pumpAndSettle();
    expect(
      (await SharedPreferences.getInstance()).getString('api-base-url'),
      ApiClient.hotspotBaseUrl,
    );
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('hotspot-default-migrated'), isTrue);
  });

  testWidgets('A later explicit USB choice is preserved', (tester) async {
    SharedPreferences.setMockInitialValues({
      'api-base-url': 'http://127.0.0.1:8000',
      'hotspot-default-migrated': true,
      'onboarding-complete': true,
    });
    await tester.pumpWidget(const ProviderScope(child: FreshLifeApp()));
    await tester.pumpAndSettle();
    expect(
      (await SharedPreferences.getInstance()).getString('api-base-url'),
      'http://127.0.0.1:8000',
    );
  });
}
