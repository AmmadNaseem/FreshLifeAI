import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../assessment/domain/assessment.dart';
import '../../workspace/ui/workspace_view_model.dart';
import '../data/history_repository.dart';

final historyViewModelProvider =
    NotifierProvider<HistoryViewModel, List<Assessment>>(HistoryViewModel.new);

class HistoryViewModel extends Notifier<List<Assessment>> {
  @override
  List<Assessment> build() =>
      ref.watch(historyProvider).value ??
      ref.read(historyRepositoryProvider).reports;

  Future<void> clear() async {
    try {
      await ref.read(historyRepositoryProvider).clear();
    } on Exception {
      ref
          .read(workspaceViewModelProvider.notifier)
          .showError('History could not be cleared. Please retry.');
    }
  }
}
