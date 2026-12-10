import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/studio_card.dart';
import '../../capture/ui/photo_capture.dart';
import '../domain/course_lab.dart';
import 'course_lab_view_model.dart';

class CourseLabScreen extends ConsumerWidget {
  const CourseLabScreen({super.key});

  Widget _technique(TechniqueOutput item) {
    final encoded = item.image;
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: StudioCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item.title,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              'Purpose: ${item.purpose}',
              style: const TextStyle(height: 1.6),
            ),
            if (encoded != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.memory(
                    base64Decode(encoded.substring(encoded.indexOf(',') + 1)),
                    width: double.infinity,
                    fit: BoxFit.contain,
                    semanticLabel: item.title,
                  ),
                ),
              ),
            Text(
              item.interpretation,
              style: const TextStyle(color: AppTheme.muted, height: 1.6),
            ),
            if (item.status != TechniqueStatus.complete)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  item.status.label,
                  style: const TextStyle(color: AppTheme.lime),
                ),
              ),
            for (final MapEntry(:key, :value) in item.metrics.entries)
              Text(
                '${key.replaceAll('_', ' ')}: ${_metric(value)}',
                style: const TextStyle(height: 1.6),
              ),
          ],
        ),
      ),
    );
  }

  /// Whole-number metrics such as counts read without a trailing ".0".
  static String _metric(double value) =>
      value == value.truncateToDouble() ? '${value.toInt()}' : '$value';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lab = ref.watch(courseLabViewModelProvider);
    final busy = lab.busy;
    final frames = lab.frames;
    final viewModel = ref.read(courseLabViewModelProvider.notifier);
    void pick(int index, ImageSource source) =>
        viewModel.setFrame(index, () => capturePhoto(context, ref, source));
    return Scaffold(
      appBar: AppBar(title: const Text('Classical vision lab')),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          const SectionHeading(
            eyebrow: 'From class to camera',
            title: 'See the techniques.',
            subtitle: 'Real visual outputs with their purpose and limitations. These demonstrations do not change the trained freshness classifier.',
          ),
          const SizedBox(height: 18),
          const Text(
            'Optical flow needs two nearby frames of the same scene in time order. A single photo cannot measure motion.',
            style: TextStyle(color: AppTheme.muted, height: 1.6),
          ),
          const SizedBox(height: 18),
          for (var index = 0; index < 2; index++)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: StudioCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      index == 0
                          ? 'First image / earlier frame'
                          : 'Optional later frame',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    if (frames[index] != null) Text(frames[index]!.name),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: busy
                              ? null
                              : () => pick(index, ImageSource.camera),
                          icon: const Icon(Icons.camera_alt_outlined),
                          label: const Text('Camera'),
                        ),
                        OutlinedButton.icon(
                          onPressed: busy
                              ? null
                              : () => pick(index, ImageSource.gallery),
                          icon: const Icon(Icons.photo_outlined),
                          label: const Text('Gallery'),
                        ),
                        if (index == 1 && frames[1] != null)
                          TextButton(
                            onPressed: busy ? null : viewModel.removeLaterFrame,
                            child: const Text('Remove later frame'),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          FilledButton(
            onPressed: busy || frames[0] == null ? null : viewModel.run,
            child: Text(busy ? 'Computing outputs…' : 'Explore techniques'),
          ),
          if (busy)
            const Padding(
              padding: EdgeInsets.all(20),
              child: LinearProgressIndicator(),
            ),
          if (lab.error case final error?)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  error,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            ),
          if (lab.result case final result?) ...[
            const SizedBox(height: 22),
            ...result.techniques.map(_technique),
            ...result.notes.map(
              (note) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  note,
                  style: const TextStyle(color: AppTheme.muted, height: 1.6),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
