import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freshlife_mobile/features/assessment/data/report_pdf_builder.dart';
import 'package:freshlife_mobile/features/assessment/data/report_share_repository.dart';
import 'package:freshlife_mobile/features/assessment/domain/assessment.dart';

Assessment _report() => Assessment.fromJson({
  'id': 'banana-1',
  'created_at': '2026-12-10T19:30:00Z',
  'status': 'verified',
  'quality': {'acceptable': true, 'blur_score': 812.4, 'brightness': 141.2},
  'prediction': {
    'produce': 'Banana',
    'freshness': 'Semi-fresh',
    'confidence': 0.913,
    'alternatives': {'Banana|Semi-fresh': 0.913, 'Banana|Rotten': 0.06},
    // Model-written text uses typography the built-in PDF fonts cannot show.
    'basis': 'Colour “histograms” – texture — and shape… ≤ 3 features → SVM ✓',
  },
  'explanation': {
    'summary': 'All checks passed.',
    'checks': [
      {'title': 'Confidence', 'passed': true, 'detail': 'Above 70%.'},
    ],
  },
  'storage': {
    'advice': 'Eat within 1–2 days • keep at 13 °C.',
    'action': 'use_soon',
    'shelf_life': [
      {'place': 'pantry', 'duration': '1–2 days'},
    ],
    'citations': [
      {
        'id': 'usda',
        'title': 'USDA FoodKeeper',
        'url': 'https://www.foodsafety.gov/keep-food-safe/foodkeeper-app',
      },
    ],
  },
  'agent_trace': [
    {
      'attempt': 1,
      'plan': {'denoise': true},
      'outcome': 'verified',
      'selected': true,
    },
  ],
  'notes': ['Not a food-safety test 🍌.'],
});

void main() {
  test('builds a PDF from a full report, including non-Latin-1 text', () async {
    final bytes = await ReportPdfBuilder.build(
      ReportPdfRequest(
        report: _report(),
        appName: 'FreshLife AI',
        generatedAt: DateTime.utc(2026, 12, 10),
        photo: File('test_assets/produce.jpg').readAsBytesSync(),
      ),
    );
    expect(latin1.decode(bytes.sublist(0, 5)), '%PDF-');
    expect(bytes.length, greaterThan(10000)); // the photo is embedded
  });

  test('a report without photo or prediction still exports', () async {
    final bytes = await ReportPdfBuilder.build(
      ReportPdfRequest(
        report: Assessment.fromJson({'status': 'retake'}),
        appName: 'FreshLife AI',
        generatedAt: DateTime.utc(2026, 12, 10),
      ),
    );
    expect(latin1.decode(bytes.sublist(0, 5)), '%PDF-');
  });

  test('file name is readable and filesystem-safe', () {
    final name = ReportShareRepository.fileName(
      _report(),
      DateTime.utc(2026, 12, 10),
    );
    expect(
      name,
      matches(RegExp(r'^([a-z0-9-]+-)?banana-report-\d{8}-\d{4}\.pdf$')),
    );
  });
}
