import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/network/api_client.dart';
import '../domain/course_lab.dart';

final courseLabRepositoryProvider = Provider<CourseLabRepository>(
  (ref) => CourseLabRepository(ref.watch(apiClientProvider)),
);

class CourseLabRepository {
  CourseLabRepository(this._api);
  final ApiClient _api;

  /// `POST /api/v1/course-lab`, with an optional later frame for optical flow.
  Future<CourseLab> explore(XFile first, XFile? second) async =>
      ApiClient.parse(
        await _api.upload('course-lab', {'file': first, 'second': ?second}),
        CourseLab.fromJson,
      );
}
