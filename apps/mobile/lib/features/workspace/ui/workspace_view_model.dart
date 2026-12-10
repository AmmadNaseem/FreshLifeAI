import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:image_picker/image_picker.dart';

import '../../capture/data/photo_picker_service.dart';

part 'workspace_view_model.freezed.dart';

@freezed
abstract class WorkspaceState with _$WorkspaceState {
  const factory WorkspaceState({
    /// True while the camera or gallery is open; navigation is paused.
    @Default(false) bool picking,

    /// Shown as a dismissible banner above the current tab.
    String? error,
  }) = _WorkspaceState;
}

final workspaceViewModelProvider =
    NotifierProvider<WorkspaceViewModel, WorkspaceState>(
      WorkspaceViewModel.new,
    );

/// State shared by the tabbed workspace: the banner and the photo flow.
class WorkspaceViewModel extends Notifier<WorkspaceState> {
  @override
  WorkspaceState build() => const WorkspaceState();

  /// Runs [pick] unless a pick is already in progress, reporting failures in
  /// the banner. Returns the chosen photo, if any.
  Future<XFile?> pick(Future<XFile?> Function() pick) async {
    if (state.picking) return null;
    state = state.copyWith(picking: true, error: null);
    try {
      return await pick();
    } on Exception {
      showError('Camera or gallery could not open. Check device permissions.');
      return null;
    } finally {
      if (ref.mounted) state = state.copyWith(picking: false);
    }
  }

  /// A photo Android picked before the app was killed, if any.
  Future<XFile?> recoverLostPhoto() async {
    try {
      return await ref.read(photoPickerServiceProvider).retrieveLostPhoto();
    } on Exception {
      showError('Choose your photo again to recover the interrupted upload.');
      return null;
    }
  }

  void showError(String message) {
    if (ref.mounted) state = state.copyWith(error: message);
  }

  void dismissError() => state = state.copyWith(error: null);
}
