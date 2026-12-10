import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freshlife_mobile/core/network/api_client.dart';
import 'package:freshlife_mobile/main.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _GalleryPicker extends ImagePickerPlatform {
  final XFile photo;
  _GalleryPicker(this.photo);
  @override
  Future<LostDataResponse> getLostData() async => LostDataResponse.empty();
  @override
  Future<XFile?> getImageFromSource({
    required ImageSource source,
    ImagePickerOptions options = const ImagePickerOptions(),
  }) async => photo;
}

void main() {
  testWidgets(
    'Choosing gallery photo automatically uploads and displays the report',
    (tester) async {
      tester.view.physicalSize = const Size(480, 960);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({'onboarding-complete': true});
      final previousPicker = ImagePickerPlatform.instance;
      ImagePickerPlatform.instance = _GalleryPicker(
        XFile.fromData(
          File('test_assets/produce.jpg').readAsBytesSync(),
          name: 'produce.jpg',
        ),
      );
      addTearDown(() => ImagePickerPlatform.instance = previousPicker);
      var requests = 0;
      final api = ApiClient(
        client: MockClient((request) async {
          requests++;
          expect(request.url.path, '/api/v1/assessments');
          return http.Response(
            jsonEncode({
              'id': 'gallery-regression',
              'status': 'verified',
              'prediction': {
                'produce': 'Banana',
                'freshness': 'Fresh',
                'confidence': 0.9,
              },
              'storage': null,
              'stages': ['SVM classification'],
              'notes': [],
            }),
            200,
          );
        }),
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [apiClientProvider.overrideWithValue(api)],
          child: const FreshLifeApp(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Gallery'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Gallery'));
      await tester.pumpAndSettle();
      expect(requests, 1);
      expect(find.text('Banana'), findsOneWidget);
      expect(find.text('verified'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
