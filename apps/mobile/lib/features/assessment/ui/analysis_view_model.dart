import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:image_picker/image_picker.dart';

import '../../../app/app_session.dart';
import '../../../core/config/client_config_repository.dart';
import '../../../core/network/api_client.dart';
import '../../history/data/history_repository.dart';
import '../data/assessment_repository.dart';
import '../domain/assessment.dart';

part 'analysis_view_model.freezed.dart';

@freezed
abstract class AnalysisState with _$AnalysisState {
  const factory AnalysisState({
    @Default(true) bool busy,
    Uint8List? preview,
    Assessment? report,
    String? error,

    /// The server said the photo is not a fruit or vegetable.
    @Default(false) bool notProduce,
  }) = _AnalysisState;
}

final analysisViewModelProvider = NotifierProvider.autoDispose
    .family<AnalysisViewModel, AnalysisState, XFile>(AnalysisViewModel.new);

/// Uploads one photo for assessment and saves the report to history.
class AnalysisViewModel extends Notifier<AnalysisState> {
  AnalysisViewModel(this.photo);
  final XFile photo;

  @override
  AnalysisState build() {
    Future.microtask(analyze);
    return const AnalysisState();
  }

  Future<void> analyze() async {
    state = state.copyWith(busy: true, error: null, notProduce: false);
    try {
      final bytes = await photo.readAsBytes();
      if (bytes.isEmpty ||
          bytes.length > ref.read(clientConfigProvider).maxUploadBytes) {
        throw const ApiFailure(
          'Choose a nonempty photo within the configured upload limit.',
        );
      }
      if (!ref.mounted) return;
      state = state.copyWith(preview: bytes);
      final report = await ref.read(assessmentRepositoryProvider).assess(photo);
      if (!ref.mounted) return;
      state = state.copyWith(report: report);
      final warning = await ref.read(historyRepositoryProvider).remember([
        report,
      ]);
      if (warning != null && ref.mounted) {
        ref.read(appSessionProvider.notifier).warn(warning);
      }
    } on ApiFailure catch (error) {
      if (ref.mounted) {
        state = state.copyWith(
          error: error.message,
          notProduce: error.notProduce,
        );
      }
    } on Exception {
      if (ref.mounted) {
        state = state.copyWith(
          error: 'The photo could not be processed. Check Settings or try another image.',
        );
      }
    } finally {
      if (ref.mounted) state = state.copyWith(busy: false);
    }
  }
}
