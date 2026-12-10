import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/network/api_client.dart';
import '../domain/comparison.dart';

final comparisonRepositoryProvider = Provider<ComparisonRepository>(
  (ref) => ComparisonRepository(ref.watch(apiClientProvider)),
);

class ComparisonRepository {
  ComparisonRepository(this._api);
  final ApiClient _api;

  /// `POST /api/v1/comparisons`.
  Future<Comparison> compare(XFile first, XFile second) async =>
      ApiClient.parse(
        await _api.upload('comparisons', {'first': first, 'second': second}),
        Comparison.fromJson,
      );
}
