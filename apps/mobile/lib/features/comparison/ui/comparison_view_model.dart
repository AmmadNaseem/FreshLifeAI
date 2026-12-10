import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:image_picker/image_picker.dart';

import '../../../app/app_session.dart';
import '../../../core/config/client_config_repository.dart';
import '../../../core/network/api_client.dart';
import '../../history/data/history_repository.dart';
import '../data/comparison_repository.dart';
import '../domain/comparison.dart';

part 'comparison_view_model.freezed.dart';

@freezed
abstract class ComparisonState with _$ComparisonState {
  const ComparisonState._();

  const factory ComparisonState({
    @Default(<XFile?>[null, null]) List<XFile?> photos,
    @Default(<Uint8List?>[null, null]) List<Uint8List?> previews,
    @Default(false) bool busy,
    String? error,
    Comparison? comparison,
  }) = _ComparisonState;

  bool get ready => photos.every((photo) => photo != null);
}

final comparisonViewModelProvider =
    NotifierProvider.autoDispose<ComparisonViewModel, ComparisonState>(
      ComparisonViewModel.new,
    );

class ComparisonViewModel extends Notifier<ComparisonState> {
  @override
  ComparisonState build() => const ComparisonState();

  /// Validates and sets the photo for item [index] (0 = A, 1 = B).
  Future<void> setPhoto(int index, Future<XFile?> Function() pick) async {
    try {
      final image = await pick();
      if (image == null || !ref.mounted) return;
      final bytes = await image.readAsBytes();
      if (bytes.isEmpty ||
          bytes.length > ref.read(clientConfigProvider).maxUploadBytes) {
        throw const ApiFailure(
          'Choose a photo within the configured upload limit.',
        );
      }
      if (!ref.mounted) return;
      state = state.copyWith(
        photos: [...state.photos]..[index] = image,
        previews: [...state.previews]..[index] = bytes,
        comparison: null,
        error: null,
      );
    } on ApiFailure catch (error) {
      if (ref.mounted) state = state.copyWith(error: error.message);
    } on Exception {
      if (ref.mounted) {
        state = state.copyWith(
          error: 'The photo could not be opened. Please retry.',
        );
      }
    }
  }

  Future<void> compare() async {
    final [first, second] = state.photos;
    if (first == null || second == null || state.busy) return;
    state = state.copyWith(busy: true, error: null);
    try {
      final result = await ref
          .read(comparisonRepositoryProvider)
          .compare(first, second);
      if (!ref.mounted) return;
      state = state.copyWith(comparison: result);
      final warning = await ref.read(historyRepositoryProvider).remember([
        result.first,
        result.second,
      ]);
      if (warning != null && ref.mounted) {
        ref.read(appSessionProvider.notifier).warn(warning);
      }
    } on ApiFailure catch (error) {
      if (ref.mounted) state = state.copyWith(error: error.message);
    } on Exception {
      if (ref.mounted) {
        state = state.copyWith(
          error: 'Comparison failed. Check your connection and retry.',
        );
      }
    } finally {
      if (ref.mounted) state = state.copyWith(busy: false);
    }
  }
}
