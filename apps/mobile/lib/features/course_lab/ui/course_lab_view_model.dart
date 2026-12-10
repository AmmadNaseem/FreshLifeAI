import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/network/api_client.dart';
import '../data/course_lab_repository.dart';
import '../domain/course_lab.dart';

part 'course_lab_view_model.freezed.dart';

@freezed
abstract class CourseLabState with _$CourseLabState {
  const factory CourseLabState({
    /// The first image, then an optional later frame for optical flow.
    @Default(<XFile?>[null, null]) List<XFile?> frames,
    @Default(false) bool busy,
    String? error,
    CourseLab? result,
  }) = _CourseLabState;
}

final courseLabViewModelProvider =
    NotifierProvider.autoDispose<CourseLabViewModel, CourseLabState>(
      CourseLabViewModel.new,
    );

class CourseLabViewModel extends Notifier<CourseLabState> {
  @override
  CourseLabState build() => const CourseLabState();

  Future<void> setFrame(int index, Future<XFile?> Function() pick) async {
    if (state.busy) return;
    try {
      final photo = await pick();
      if (photo != null && ref.mounted) {
        state = state.copyWith(
          frames: [...state.frames]..[index] = photo,
          result: null,
          error: null,
        );
      }
    } on Exception {
      if (ref.mounted) {
        state = state.copyWith(
          error: 'The image could not be opened. Check device permissions.',
        );
      }
    }
  }

  void removeLaterFrame() =>
      state = state.copyWith(frames: [state.frames[0], null], result: null);

  Future<void> run() async {
    final [first, second] = state.frames;
    if (first == null || state.busy) return;
    state = state.copyWith(busy: true, error: null, result: null);
    try {
      final result = await ref
          .read(courseLabRepositoryProvider)
          .explore(first, second);
      if (ref.mounted) state = state.copyWith(result: result);
    } on ApiFailure catch (error) {
      if (ref.mounted) state = state.copyWith(error: error.message);
    } on Exception {
      if (ref.mounted) {
        state = state.copyWith(
          error:
              'Visual outputs could not be loaded. Check the backend version.',
        );
      }
    } finally {
      if (ref.mounted) state = state.copyWith(busy: false);
    }
  }
}
