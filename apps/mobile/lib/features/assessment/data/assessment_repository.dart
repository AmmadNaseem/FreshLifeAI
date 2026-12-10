import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/network/api_client.dart';
import '../domain/assessment.dart';

final assessmentRepositoryProvider = Provider<AssessmentRepository>(
  (ref) => AssessmentRepository(ref.watch(apiClientProvider)),
);

class AssessmentRepository {
  AssessmentRepository(this._api);
  final ApiClient _api;

  /// `POST /api/v1/assessments`.
  Future<Assessment> assess(XFile image) async => ApiClient.parse(
    await _api.upload('assessments', {'file': image}),
    Assessment.fromJson,
  );

  /// `POST /api/v1/inspections`.
  Future<Inspection> inspect(XFile image) async => ApiClient.parse(
    await _api.upload('inspections', {'file': image}),
    Inspection.fromJson,
  );
}
