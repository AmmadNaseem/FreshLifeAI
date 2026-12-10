import 'package:flutter_test/flutter_test.dart';
import 'package:freshlife_mobile/app/configuration_error_app.dart';

void main() {
  testWidgets('A build without its settings explains what is missing', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ConfigurationErrorApp(problems: ['API_BASE_URL is missing']),
    );

    expect(find.text('This build is missing its settings'), findsOneWidget);
    expect(find.text('• API_BASE_URL is missing'), findsOneWidget);
  });
}
