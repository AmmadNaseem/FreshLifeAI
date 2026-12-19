import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freshlife_mobile/core/theme/app_theme.dart';
import 'package:freshlife_mobile/features/assessment/domain/assessment.dart';
import 'package:freshlife_mobile/features/assessment/ui/widgets/result_report.dart';

Map<String, dynamic> _estimated() => {
  'id': 'estimated-apple',
  'status': 'estimated',
  'quality': {'acceptable': true},
  'prediction': null,
  'open_set': {
    'supported': false,
    'rule': 'either',
    'clip_score': 0.04,
    'clip_label': 'Fresh apple',
    'clip_threshold': 0.5,
    'ood_distance': 41.2,
    'ood_threshold': 30.0,
    'reasons': [
      'CLIP gives 4% to the trained produce kinds (needs 50%); closest prompt: Fresh apple.',
    ],
  },
  'estimate': {
    'label': 'Estimated (outside the trained model)',
    'abstained': false,
    'name': 'Apple',
    'freshness': 'Fresh',
    'confidence': 0.92,
    'agreement': 'agree',
    'reason': 'CLIP and the vision model both identify apple.',
    'evidence': ['Firm, glossy red skin with no spots'],
    'candidates': [
      {
        'name': 'apple',
        'freshness': 'Fresh',
        'probability': 0.81,
        'source': 'clip',
      },
      {
        'name': 'Apple',
        'freshness': 'Fresh',
        'probability': 0.92,
        'source': 'vision_llm',
      },
    ],
    'vision_model': 'gemini:gemini-3.1-flash-lite',
    'trained_class': null,
  },
  'storage': {
    'advice': 'Store it as described below. Pantry: 3 weeks; refrigerator: 4-6 weeks.',
    'source': 'USDA FSIS FoodKeeper data, entry "Apples"',
    'source_url': 'https://www.foodsafety.gov/keep-food-safe/foodkeeper-app',
    'action': 'store',
    'shelf_life': [
      {'place': 'pantry', 'duration': '3 weeks', 'source': 'foodkeeper'},
      {
        'place': 'refrigerator',
        'duration': '4-6 weeks',
        'source': 'foodkeeper',
      },
    ],
    'citations': [
      {
        'id': 'foodkeeper',
        'title': 'USDA FSIS FoodKeeper data',
        'url': 'https://www.foodsafety.gov/keep-food-safe/foodkeeper-app',
      },
    ],
    'grounding': 'retrieved',
    'matched': ['USDA FoodKeeper: Apples'],
  },
  'spoilage_map': {
    'method': 'lab_defect_segmentation',
    'overlay': '',
    'legend': 'Outlined, tinted spots look darker.',
  },
  'agent_trace': [
    {
      'attempt': 1,
      'plan': {'denoise': false, 'enhance_contrast': false, 'reason': 'rules'},
      'outcome': 'outside_trained_classes',
      'selected': false,
    },
  ],
};

void main() {
  test('An estimate for an item outside the trained model decodes', () {
    final report = Assessment.fromJson(_estimated());
    expect(report.status, AssessmentStatus.estimated);
    expect(report.estimated, isTrue);
    expect(report.produce, 'Apple');
    expect(report.freshness, 'Fresh');
    expect(report.openSet!.supported, isFalse);
    expect(report.estimate!.agreement, EstimateAgreement.agree);
    expect(report.storage!.grounding, AdviceGrounding.retrieved);
    expect(report.spoilageMap!.colourOnly, isTrue);
    expect(
      report.agentTrace.single.outcome,
      AgentOutcome.outsideTrainedClasses,
    );
  });

  test('Older reports default to direct grounding and no estimate', () {
    final report = Assessment.fromJson({
      'id': 'legacy',
      'status': 'verified',
      'storage': {'advice': 'Refrigerate.'},
    });
    expect(report.storage!.grounding, AdviceGrounding.direct);
    expect(report.estimate, isNull);
    expect(report.openSet, isNull);
  });

  testWidgets('Report labels the estimate and its retrieved advice', (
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
              child: ResultReport(report: Assessment.fromJson(_estimated())),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Estimated report'), findsOneWidget);
    expect(find.text('Estimated (outside the trained model)'), findsOneWidget);
    expect(find.text('Outside the trained model'), findsOneWidget);
    expect(find.text('• Firm, glossy red skin with no spots'), findsOneWidget);
    expect(
      find.text('Retrieved from the indexed sources (RAG)'),
      findsOneWidget,
    );
    expect(find.text('Discoloured areas'), findsOneWidget);
    expect(find.text('Spoilage score'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
