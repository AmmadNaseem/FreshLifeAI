import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/studio_card.dart';
import '../../assessment/ui/widgets/result_report.dart';
import 'history_view_model.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reports = ref.watch(historyViewModelProvider);
    return ListView(
      padding: const EdgeInsets.all(22),
      children: [
        const SectionHeading(
          eyebrow: 'Your collection',
          title: 'Fresh insights, saved.',
          subtitle:
              'Revisit your quality reports. History stays on this device.',
        ),
        const SizedBox(height: 24),
        if (reports.isEmpty)
          const StudioCard(
            child: Column(
              children: [
                Icon(
                  Icons.inventory_2_outlined,
                  size: 50,
                  color: AppTheme.lime,
                ),
                SizedBox(height: 18),
                Text('Your first scan is a fresh start.'),
              ],
            ),
          ),
        ...reports.map(
          (report) => Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: ResultReport(report: report),
          ),
        ),
        if (reports.isNotEmpty)
          TextButton.icon(
            onPressed: ref.read(historyViewModelProvider.notifier).clear,
            icon: const Icon(Icons.delete_outline),
            label: const Text('Clear local history'),
          ),
      ],
    );
  }
}
