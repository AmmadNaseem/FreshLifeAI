import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freshlife_mobile/core/theme/app_theme.dart';
import 'package:freshlife_mobile/features/assessment/domain/assessment.dart';
import 'package:freshlife_mobile/features/assessment/ui/widgets/result_report.dart';

// A valid 1x1 PNG, so Image.memory can decode it in tests.
const _pixel =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==';

Map<String, dynamic> _reportJson() => {
  'id': 'spoilage-test',
  'status': 'verified',
  'prediction': {
    'produce': 'Banana',
    'freshness': 'Rotten',
    'confidence': 0.91,
    'alternatives': {'Banana|Rotten': 0.91},
  },
  'quality': {'acceptable': true},
  'spoilage_map': <String, dynamic>{
    'method': 'occlusion_sensitivity+lab_defect_segmentation',
    'target': 'Semi-fresh or Rotten',
    'overlay': 'data:image/png;base64,$_pixel',
    'width': 320,
    'height': 240,
    'baseline_score': 0.93,
    'peak_evidence': 0.31,
    'affected_area_percent': 12.5,
    'regions': [
      {
        'x': 0.5,
        'y': 0.1,
        'width': 0.2,
        'height': 0.2,
        'area_percent': 8.0,
        'model_evidence': 0.75,
      },
    ],
    'legend': 'Warm colours mark areas that pushed the classifier.',
    'notes': ['The heatmap is not a measurement of decay.'],
  },
};

Future<void> _pump(
  WidgetTester tester,
  Assessment report, {
  bool photo = true,
}) async {
  tester.view.physicalSize = const Size(412, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        theme: AppTheme.theme,
        home: Scaffold(
          body: SingleChildScrollView(
            child: ResultReport(
              report: report,
              preview: photo ? base64Decode(_pixel) : null,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  test('Spoilage map decodes from the API and older reports have none', () {
    final report = Assessment.fromJson(_reportJson());
    final map = report.spoilageMap!;
    expect(map.affectedAreaPercent, 12.5);
    expect(map.regions.single.modelEvidence, 0.75);
    expect(map.overlayBytes, isNotNull);
    expect(Assessment.fromJson({'id': 'legacy'}).spoilageMap, isNull);
    final unseparated = _reportJson();
    (unseparated['spoilage_map']
            as Map<String, dynamic>)['affected_area_percent'] =
        null;
    expect(
      Assessment.fromJson(unseparated).spoilageMap!.affectedAreaPercent,
      isNull,
    );
  });

  testWidgets('Toggle switches between heatmap and photo', (tester) async {
    await _pump(tester, Assessment.fromJson(_reportJson()));
    expect(find.text('Where we see spoilage'), findsOneWidget);
    expect(find.text('12.5%'), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp('^Photo with glowing areas')),
      findsOneWidget,
    );

    await tester.tap(find.text('Photo'));
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel('Uploaded produce without overlay'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(RegExp('^Photo with glowing areas')),
      findsNothing,
    );

    await tester.tap(find.text('Heatmap'));
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel(RegExp('^Photo with glowing areas')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Side by side is the default view', (tester) async {
    await _pump(tester, Assessment.fromJson(_reportJson()));
    expect(find.text('Original'), findsOneWidget);
    expect(find.text('Spoilage map'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Uploaded produce without overlay'),
      findsOneWidget,
    );
  });

  testWidgets('Saved reports without a photo show only the overlay', (
    tester,
  ) async {
    await _pump(tester, Assessment.fromJson(_reportJson()), photo: false);
    expect(find.byType(SegmentedButton<bool>), findsNothing);
    expect(
      find.bySemanticsLabel(RegExp('^Photo with glowing areas')),
      findsOneWidget,
    );
  });
}
