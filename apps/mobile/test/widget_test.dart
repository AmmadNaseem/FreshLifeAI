import 'package:flutter_test/flutter_test.dart';
import 'package:freshlife_mobile/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Produce home offers capture and analysis', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const FreshLifeApp());
    await tester.pump();
    expect(find.text('FreshLife AI'), findsOneWidget);
    expect(find.text('Camera'), findsOneWidget);
    expect(find.text('Gallery'), findsOneWidget);
  });
}
