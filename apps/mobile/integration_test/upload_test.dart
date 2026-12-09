import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freshlife_mobile/services/api_client.dart';
import 'package:image_picker/image_picker.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'Physical device uploads a produce photo and receives an assessment',
    (_) async {
      final client = ApiClient();
      addTearDown(client.close);
      final health = await client.health();
      expect(health['model_ready'], isTrue);
      final image = await rootBundle.load('test_assets/produce.jpg');
      final report = await client.assess(
        XFile.fromData(
          image.buffer.asUint8List(image.offsetInBytes, image.lengthInBytes),
          name: 'produce.jpg',
        ),
      );
      expect(report.status, isIn(['verified', 'uncertain']));
      expect(report.prediction, isNotNull);
      expect(report.stages, contains('SVM classification'));
      binding.reportData = {
        'produce': report.produce,
        'freshness': report.freshness,
        'status': report.status,
        'confidence': report.confidence,
      };
    },
  );
}
