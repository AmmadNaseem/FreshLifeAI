import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freshlife_mobile/core/theme/app_theme.dart';
import 'package:freshlife_mobile/features/assessment/domain/assessment.dart';
import 'package:freshlife_mobile/features/assessment/ui/widgets/result_report.dart';

void main() {
  testWidgets('Uncertain report shows the failed check at enlarged text size', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final report = Assessment.fromJson({
      'id': 'explanation-test',
      'status': 'uncertain',
      'prediction': {
        'produce': 'Banana',
        'freshness': 'Semi-fresh',
        'confidence': 0.744,
        'alternatives': {'Banana|Semi-fresh': 0.744, 'Banana|Rotten': 0.237},
        'basis':
            'A calibrated hybrid SVM uses color, texture and learned features.',
      },
      'quality': {'acceptable': true},
      'explanation': {
        'summary': 'Mirrored confidence did not meet the threshold.',
        'next_step': 'Try another view of the same item.',
        'checks': [
          {
            'title': 'Original-image confidence',
            'passed': true,
            'detail': 'Original-image confidence is 74.4%; at least 65.0% is required.',
          },
          {
            'title': 'Mirrored-image confidence',
            'passed': false,
            'detail': 'Mirrored-image confidence is 58.0%; at least 65.0% is required.',
          },
        ],
      },
    });
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.theme,
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(1.4)),
            child: Scaffold(
              body: SingleChildScrollView(child: ResultReport(report: report)),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Original-image confidence · Passed'), findsOneWidget);
    expect(
      find.text('Mirrored-image confidence · Needs review'),
      findsOneWidget,
    );
    expect(
      find.text('Mirrored confidence did not meet the threshold.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  test('Older saved reports do not invent verification checks', () {
    final report = Assessment.fromJson({'id': 'legacy', 'status': 'uncertain'});
    expect(report.verificationChecks, isEmpty);
    expect(report.explanationSummary, isNull);
    expect(report.modelBasis, isNull);
  });
}
