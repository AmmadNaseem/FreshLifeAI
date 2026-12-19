import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freshlife_mobile/core/theme/app_theme.dart';
import 'package:freshlife_mobile/features/assessment/domain/assessment.dart';
import 'package:freshlife_mobile/features/assessment/ui/widgets/result_report.dart';

Map<String, dynamic> _report() => {
  'id': 'grounded-advice',
  'status': 'verified',
  'quality': {'acceptable': true},
  'prediction': {
    'produce': 'Cucumber',
    'freshness': 'Fresh',
    'confidence': 0.91,
    'alternatives': {'Cucumber|Fresh': 0.91},
  },
  'storage': {
    'advice': 'Refrigerator. Refrigerator: 4-6 days; freezer: Not recommended.',
    'source': 'USDA FSIS FoodKeeper data, entry "Cucumbers"',
    'source_url': 'https://www.foodsafety.gov/keep-food-safe/foodkeeper-app',
    'produce': 'Cucumber',
    'freshness': 'Fresh',
    'action': 'store',
    'location': 'Refrigerator.',
    'shelf_life': [
      {'place': 'refrigerator', 'duration': '4-6 days', 'source': 'foodkeeper'},
    ],
    'ideal_temperature': '10-13 °C, 95% RH. Chilling-sensitive.',
    'keep_apart': 'Keep away from ethylene producers such as ripening bananas.',
    'citations': [
      {
        'id': 'foodkeeper',
        'title': 'USDA FSIS FoodKeeper data',
        'url': 'https://www.foodsafety.gov/keep-food-safe/foodkeeper-app',
      },
    ],
    'phrased_by': 'template',
    'knowledge_version': '2026.12.1',
  },
  'agent_trace': [
    {
      'attempt': 1,
      'plan': {'denoise': false, 'enhance_contrast': false, 'reason': 'rules'},
      'prediction': {
        'produce': 'Cucumber',
        'freshness': 'Fresh',
        'confidence': 0.52,
      },
      'outcome': 'uncertain',
      'failed_checks': ['original_confidence'],
      'selected': false,
    },
    {
      'attempt': 2,
      'plan': {
        'denoise': true,
        'enhance_contrast': false,
        'sharpen': 'wiener',
        'reason': 'retry',
      },
      'quality_after': {'blur_score': 40.0, 'blur_effect': 0.41},
      'prediction': {
        'produce': 'Cucumber',
        'freshness': 'Fresh',
        'confidence': 0.91,
      },
      'outcome': 'verified',
      'selected': true,
    },
  ],
};

void main() {
  test('Grounded advice and the agent trace decode', () {
    final report = Assessment.fromJson(_report());
    expect(report.storage!.grounded, isTrue);
    expect(report.storage!.action, AdviceAction.store);
    expect(report.storage!.shelfLife.single.duration, '4-6 days');
    expect(report.agentTrace.map((step) => step.planLabel), [
      'no preprocessing',
      'denoise + Wiener deconvolution',
    ]);
    expect(report.agentTrace.last.selected, isTrue);
  });

  test('Older reports keep plain advice and an empty trace', () {
    final report = Assessment.fromJson({
      'id': 'legacy',
      'status': 'verified',
      'storage': {'advice': 'Refrigerate.', 'source': 'x', 'source_url': 'y'},
    });
    expect(report.storage!.grounded, isFalse);
    expect(report.storage!.action, isNull);
    expect(report.agentTrace, isEmpty);
  });

  testWidgets('Report shows cited facts and what the agent tried', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.theme,
          home: Scaffold(
            body: SingleChildScrollView(
              child: ResultReport(report: Assessment.fromJson(_report())),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Store'), findsOneWidget);
    expect(find.text('4-6 days'), findsOneWidget);
    expect(find.text('What the agent tried'), findsOneWidget);
    expect(find.text('After preprocessing: blur effect 0.41'), findsOneWidget);
    expect(
      find.text(
        'Attempt 2 · denoise + Wiener deconvolution · verified · reported',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('USDA FSIS FoodKeeper data'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
