import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freshlife_mobile/core/network/api_client.dart';
import 'package:freshlife_mobile/features/course_lab/data/course_lab_repository.dart';
import 'package:freshlife_mobile/features/course_lab/ui/course_lab_screen.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';

class _Picker extends ImagePickerPlatform {
  @override
  Future<XFile?> getImageFromSource({
    required ImageSource source,
    ImagePickerOptions options = const ImagePickerOptions(),
  }) async => XFile.fromData(
    File('test_assets/produce.jpg').readAsBytesSync(),
    path: 'produce.jpg',
    name: 'produce.jpg',
  );
}

void main() {
  test('Course lab accepts one image without a second frame', () async {
    final api = ApiClient(
      client: MockClient((request) async => http.Response('{}', 200)),
    );
    addTearDown(api.close);
    await CourseLabRepository(api).explore(
      XFile.fromData(
        File('test_assets/produce.jpg').readAsBytesSync(),
        path: 'produce.jpg',
        name: 'produce.jpg',
      ),
      null,
    );
  });
  testWidgets(
    'Lab uploads a selected image and displays purpose and actual preview',
    (tester) async {
      tester.view.physicalSize = const Size(480, 960);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final original = ImagePickerPlatform.instance;
      ImagePickerPlatform.instance = _Picker();
      addTearDown(() => ImagePickerPlatform.instance = original);
      var sent = false;
      final api = ApiClient(
        client: MockClient((request) async {
          expect(request.url.path, '/api/v1/course-lab');
          expect(latin1.decode(request.bodyBytes), contains('name="file"'));
          sent = true;
          return http.Response(
            jsonEncode({
              'techniques': [
                {
                  'id': 'sift',
                  'title': 'SIFT keypoints',
                  'purpose': 'Locate distinctive points.',
                  'interpretation': 'No keypoints found.',
                  'status': 'no_features',
                  'metrics': {'keypoints': 0},
                  'image':
                      'data:image/jpeg;base64,${base64Encode(File('test_assets/produce.jpg').readAsBytesSync())}',
                },
              ],
              'notes': ['Demonstration only.'],
            }),
            200,
          );
        }),
      );
      addTearDown(api.close);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [apiClientProvider.overrideWithValue(api)],
          child: const MaterialApp(home: CourseLabScreen()),
        ),
      );
      await tester.tap(find.text('Gallery').first);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Explore techniques'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Explore techniques'));
      await tester.pumpAndSettle();
      expect(
        sent,
        true,
        reason: tester
            .widgetList<Text>(find.byType(Text))
            .map((t) => t.data)
            .join(' | '),
      );
      await tester.scrollUntilVisible(find.text('SIFT keypoints'), 200);
      expect(find.text('Purpose: Locate distinctive points.'), findsOneWidget);
      expect(find.text('No keypoints found.'), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
