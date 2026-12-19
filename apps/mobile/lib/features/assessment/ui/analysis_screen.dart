import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_session.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/scan_overlay.dart';
import '../../../shared/widgets/studio_card.dart';
import 'analysis_view_model.dart';
import 'widgets/result_report.dart';

/// Analyzes one photo. Pops with an [ImageSource] when the user asks for
/// another photo, or with nothing when they are done.
/// Tallest the photo preview may grow, so a portrait photo still leaves room
/// for the progress card below it.
const double _previewMaxHeight = 420;

class AnalysisScreen extends ConsumerWidget {
  final XFile photo;
  const AnalysisScreen({super.key, required this.photo});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analysis = ref.watch(analysisViewModelProvider(photo));
    final busy = analysis.busy;
    final warning = ref.watch(
      appSessionProvider.select((session) => session.warning),
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(busy ? 'Analyzing produce' : 'Your quality report'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 650),
            child: ListView(
              padding: const EdgeInsets.all(22),
              children: [
                SectionHeading(
                  eyebrow: busy
                      ? 'Vision studio / analyzing'
                      : 'Vision studio / complete',
                  title: busy
                      ? 'A closer look, naturally.'
                      : 'Fresh insight. Clear next steps.',
                  subtitle: busy
                      ? 'Uploading your photo and running quality checks, adaptive planning, classification, and verification.'
                      : 'Measured from your photo. Saved to your history.',
                ),
                const SizedBox(height: 22),
                if (analysis.preview case final bytes?)
                  Center(
                    // The box takes the photo's own shape (portrait or
                    // landscape), so nothing is cropped on screen.
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxHeight: _previewMaxHeight,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: Stack(
                          children: [
                            Image.memory(
                              bytes,
                              fit: BoxFit.contain,
                              semanticLabel: 'Uploaded produce',
                            ),
                            if (busy)
                              const Positioned.fill(
                                child: ScanOverlay(
                                  label: 'ANALYSIS IN PROGRESS',
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 18),
                if (busy)
                  const StudioCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.smart_toy_outlined,
                              color: AppTheme.lime,
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text('Your produce co-pilot is at work.'),
                            ),
                          ],
                        ),
                        SizedBox(height: 18),
                        LinearProgressIndicator(),
                        SizedBox(height: 16),
                        Text(
                          'Quality → tools → features → verification',
                          style: TextStyle(color: AppTheme.muted),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Completed stages appear with the returned report.',
                          style: TextStyle(color: AppTheme.muted, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                if (analysis.error case final error?)
                  StudioCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Icon(
                          analysis.notProduce
                              ? Icons.no_food_outlined
                              : Icons.cloud_off_outlined,
                          color: AppTheme.lime,
                          size: 40,
                        ),
                        const SizedBox(height: 15),
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            error,
                            style: const TextStyle(height: 1.6),
                          ),
                        ),
                        const SizedBox(height: 18),
                        if (analysis.notProduce) ...[
                          FilledButton.icon(
                            onPressed: () => context.pop(ImageSource.camera),
                            icon: const Icon(Icons.photo_camera_outlined),
                            label: const Text('Take another photo'),
                          ),
                          TextButton(
                            onPressed: () => context.pop(ImageSource.gallery),
                            child: const Text('Choose from gallery'),
                          ),
                        ] else ...[
                          FilledButton(
                            onPressed: ref
                                .read(analysisViewModelProvider(photo).notifier)
                                .analyze,
                            child: const Text('Retry upload'),
                          ),
                          TextButton(
                            onPressed: () => context.pop(),
                            child: const Text('Back to workspace'),
                          ),
                        ],
                      ],
                    ),
                  ),
                if (analysis.report case final report?)
                  ResultReport(
                    report: report,
                    preview: analysis.preview,
                    onRetake: () => context.pop(ImageSource.camera),
                    onGallery: () => context.pop(ImageSource.gallery),
                  ),
                if (warning != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Text(
                      warning,
                      style: const TextStyle(color: AppTheme.muted),
                    ),
                  ),
                const SizedBox(height: 22),
                if (!busy && analysis.report != null)
                  FilledButton.icon(
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.add_a_photo_outlined),
                    label: const Text('Analyze another produce'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
