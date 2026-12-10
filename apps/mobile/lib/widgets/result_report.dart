import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../core/theme/app_theme.dart';
import '../models/assessment.dart';
import 'studio_card.dart';

class ResultReport extends StatelessWidget {
  final Assessment report;
  final VoidCallback? onRetake;
  final VoidCallback? onGallery;
  const ResultReport({
    super.key,
    required this.report,
    this.onRetake,
    this.onGallery,
  });

  Future<void> _copy(BuildContext context) async {
    final text =
        '${report.produce}\n${report.freshness}\nStatus: ${report.status}\n'
        'Model confidence: ${(report.confidence * 100).toStringAsFixed(1)}%\n'
        '${report.explanationSummary ?? ''}\n'
        '${report.verificationChecks.map((check) => '${check.title}: ${check.passed ? 'Passed' : 'Needs review'}. ${check.detail}').join('\n')}\n'
        '${report.nextStep ?? ''}\n${report.modelBasis ?? ''}\n'
        '${report.storage ?? ''}\n${report.notes.join('\n')}';
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Report copied.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final verified = report.status == 'verified';
    final accent = verified ? AppTheme.lime : const Color(0xffffcf88);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StudioCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    verified ? Icons.verified_outlined : Icons.info_outline,
                    color: accent,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      verified ? 'Quality report' : 'Another look will help',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => _copy(context),
                    tooltip: 'Copy report',
                    icon: const Icon(Icons.ios_share_outlined),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                report.produce,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  Chip(label: Text(report.freshness)),
                  Chip(
                    label: Text(report.status),
                    side: BorderSide(color: accent),
                  ),
                ],
              ),
              if (report.prediction != null) ...[
                const SizedBox(height: 14),
                Text(
                  '${(report.confidence * 100).toStringAsFixed(1)}% model confidence',
                  style: TextStyle(color: accent),
                ),
                const SizedBox(height: 10),
                LinearProgressIndicator(
                  value: report.confidence.clamp(0, 1),
                  color: accent,
                  borderRadius: BorderRadius.circular(8),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Confidence measures model certainty, not freshness or food safety.',
                  style: TextStyle(color: AppTheme.muted, height: 1.5),
                ),
              ],
              if (!verified) ...[
                const SizedBox(height: 16),
                Text(
                  report.explanationSummary ??
                      (report.notes.isEmpty
                          ? 'Use one clearly visible supported item with even lighting.'
                          : report.notes.first),
                  style: const TextStyle(height: 1.6),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    if (onRetake != null)
                      FilledButton.icon(
                        onPressed: onRetake,
                        icon: const Icon(Icons.camera_alt_outlined),
                        label: const Text('Retake photo'),
                      ),
                    if (onGallery != null)
                      OutlinedButton.icon(
                        onPressed: onGallery,
                        icon: const Icon(Icons.photo_outlined),
                        label: const Text('Choose another'),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
        if (report.verificationChecks.isNotEmpty) ...[
          const SizedBox(height: 16),
          StudioCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  verified
                      ? 'Why this result was verified'
                      : 'Why this result needs review',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                ...report.verificationChecks.map(_verificationCheck),
                if (report.nextStep case final String step)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      'Next step: $step',
                      style: const TextStyle(height: 1.6),
                    ),
                  ),
              ],
            ),
          ),
        ],
        if (report.prediction != null) ...[
          const SizedBox(height: 16),
          StudioCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Classification alternatives',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                ...report.rankedAlternatives.map(
                  (entry) => _measurement(
                    entry.key.replaceAll('|', ' · '),
                    '${(entry.value * 100).toStringAsFixed(1)}%',
                  ),
                ),
                if (report.modelBasis case final String basis)
                  Material(
                    type: MaterialType.transparency,
                    child: ExpansionTile(
                      tilePadding: EdgeInsets.zero,
                      title: const Text('What the model uses'),
                      children: [
                        Text(basis, style: const TextStyle(height: 1.6)),
                        const SizedBox(height: 12),
                        const Text(
                          'These features do not identify which pixels caused this prediction. Brown-pixel measurements are separate observations, not a model explanation.',
                          style: TextStyle(color: AppTheme.muted, height: 1.5),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        StudioCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Visible analysis',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              _measurement(
                'Image quality',
                report.quality['acceptable'] == true
                    ? 'Acceptable'
                    : 'Review capture',
              ),
              if (report.quality['blur_score'] case final num value)
                _measurement('Sharpness score', value.toStringAsFixed(1)),
              if (report.quality['brightness'] case final num value)
                _measurement('Brightness / 255', value.toStringAsFixed(1)),
              if (report.indicators['brown_pixel_fraction']
                  case final num value)
                _measurement(
                  'Brown pixels · full frame',
                  '${(value * 100).toStringAsFixed(1)}%',
                ),
              if (report.plan != null) ...[
                _measurement('Planner', report.planner.replaceAll('_', ' ')),
                const SizedBox(height: 8),
                Text(
                  report.plan!['reason'] as String? ?? '',
                  style: const TextStyle(color: AppTheme.muted, height: 1.5),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        StudioCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.kitchen_outlined, color: AppTheme.lime),
                  SizedBox(width: 10),
                  Text(
                    'Store smarter',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                report.storage ??
                    'Storage advice is available after a reliable assessment.',
                style: const TextStyle(height: 1.7),
              ),
              if (report.storage != null)
                const Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: Text(
                    'General handling guidance · consult USDA FoodKeeper for item-specific advice.',
                    style: TextStyle(color: AppTheme.muted, fontSize: 12),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ExpansionTile(
          title: const Text('Analysis steps & limitations'),
          tilePadding: EdgeInsets.zero,
          children: [
            ...report.stages.map(
              (step) => ListTile(
                leading: const Icon(Icons.arrow_forward, color: AppTheme.muted),
                title: Text(step),
              ),
            ),
            ...report.notes.map(
              (note) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  note,
                  style: const TextStyle(color: AppTheme.muted, height: 1.5),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _verificationCheck(DecisionCheck check) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          check.passed
              ? Icons.check_circle_outline
              : Icons.warning_amber_rounded,
          color: check.passed ? AppTheme.lime : const Color(0xffffcf88),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${check.title} · ${check.passed ? 'Passed' : 'Needs review'}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Text(
                check.detail,
                style: const TextStyle(color: AppTheme.muted, height: 1.5),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _measurement(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      children: [
        Expanded(
          child: Text(label, style: const TextStyle(color: AppTheme.muted)),
        ),
        const SizedBox(width: 12),
        Flexible(child: Text(value, textAlign: TextAlign.right)),
      ],
    ),
  );
}
