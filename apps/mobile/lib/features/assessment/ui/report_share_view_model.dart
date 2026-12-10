import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../workspace/ui/workspace_view_model.dart';
import '../data/report_share_repository.dart';
import '../domain/assessment.dart';

final reportShareViewModelProvider =
    NotifierProvider<ReportShareViewModel, bool>(ReportShareViewModel.new);

/// Shares a report as a PDF. The state is true while a PDF is being built or
/// the share sheet is opening, so the button can show progress and ignore
/// repeated taps.
class ReportShareViewModel extends Notifier<bool> {
  @override
  bool build() => false;

  Future<void> share(
    Assessment report, {
    Uint8List? photo,
    Rect? origin,
  }) async {
    if (state) return;
    state = true;
    try {
      await ref
          .read(reportShareRepositoryProvider)
          .share(report, photo: photo, origin: origin);
    } on Exception {
      ref
          .read(workspaceViewModelProvider.notifier)
          .showError('The report could not be shared. Please retry.');
    } finally {
      if (ref.mounted) state = false;
    }
  }
}
