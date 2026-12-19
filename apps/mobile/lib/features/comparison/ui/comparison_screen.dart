import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/studio_card.dart';
import '../../assessment/ui/widgets/result_report.dart';
import '../../capture/ui/photo_capture.dart';
import '../domain/comparison.dart';
import 'comparison_view_model.dart';

class ComparisonScreen extends ConsumerWidget {
  const ComparisonScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final comparison = ref.watch(comparisonViewModelProvider);
    final busy = comparison.busy;
    final viewModel = ref.read(comparisonViewModelProvider.notifier);
    void pick(int index, ImageSource source) =>
        viewModel.setPhoto(index, () => capturePhoto(context, ref, source));
    return ListView(
      padding: const EdgeInsets.all(22),
      children: [
        const SectionHeading(
          eyebrow: 'Side by side',
          title: 'Choose the fresher one.',
          subtitle: 'Compare two items of the same produce category. Let measured quality guide your choice.',
        ),
        const SizedBox(height: 24),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: List.generate(
            2,
            (index) => Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  left: index == 1 ? 6 : 0,
                  right: index == 0 ? 6 : 0,
                ),
                child: StudioCard(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      Text(
                        'Item ${index == 0 ? 'A' : 'B'}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      if (comparison.previews[index] case final bytes?)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.memory(
                            bytes,
                            height: 145,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        )
                      else
                        const SizedBox(
                          height: 145,
                          child: Icon(
                            Icons.add_photo_alternate_outlined,
                            size: 42,
                            color: AppTheme.muted,
                          ),
                        ),
                      Wrap(
                        alignment: WrapAlignment.center,
                        children: [
                          IconButton(
                            onPressed: busy
                                ? null
                                : () => pick(index, ImageSource.camera),
                            tooltip: 'Camera item ${index + 1}',
                            icon: const Icon(Icons.camera_alt_outlined),
                          ),
                          IconButton(
                            onPressed: busy
                                ? null
                                : () => pick(index, ImageSource.gallery),
                            tooltip: 'Gallery item ${index + 1}',
                            icon: const Icon(Icons.photo_outlined),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: busy || !comparison.ready ? null : viewModel.compare,
          icon: const Icon(Icons.balance_outlined),
          label: Text(busy ? 'Comparing…' : 'Compare produce'),
        ),
        if (busy)
          const Padding(
            padding: EdgeInsets.all(20),
            child: LinearProgressIndicator(),
          ),
        if (comparison.error case final error?)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(
              error,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        if (comparison.comparison case final result?) ...[
          const SizedBox(height: 20),
          StudioCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  switch (result.preferred) {
                    ComparisonPreference.first => 'Item A is preferred',
                    ComparisonPreference.second => 'Item B is preferred',
                    ComparisonPreference.tie => 'Same predicted freshness',
                    ComparisonPreference.incomparable =>
                      'No reliable comparison',
                  },
                  style: const TextStyle(
                    color: AppTheme.lime,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                Text(result.reason, style: const TextStyle(height: 1.6)),
              ],
            ),
          ),
          const SizedBox(height: 20),
          ResultReport(report: result.first, preview: comparison.previews[0]),
          const SizedBox(height: 20),
          ResultReport(report: result.second, preview: comparison.previews[1]),
        ],
      ],
    );
  }
}
