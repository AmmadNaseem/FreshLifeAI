import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/studio_card.dart';
import '../../domain/assessment.dart';
import '../report_share_view_model.dart';
import 'spoilage_map_card.dart';

class ResultReport extends ConsumerWidget {
  final Assessment report;
  final VoidCallback? onRetake;
  final VoidCallback? onGallery;

  /// The uploaded photo, for the spoilage map's Photo / Heatmap toggle.
  final Uint8List? preview;
  const ResultReport({
    super.key,
    required this.report,
    this.onRetake,
    this.onGallery,
    this.preview,
  });

  Future<void> _copy(BuildContext context) async {
    final text =
        '${report.produce}\n${report.freshness}\nStatus: ${report.status.label}\n'
        '${report.estimate == null ? '' : '${report.estimate!.label}: ${report.estimate!.reason}\n'}'
        'Model confidence: ${(report.confidence * 100).toStringAsFixed(1)}%\n'
        '${report.explanationSummary ?? ''}\n'
        '${report.verificationChecks.map((check) => '${check.title}: ${check.passed ? 'Passed' : 'Needs review'}. ${check.detail}').join('\n')}\n'
        '${report.nextStep ?? ''}\n${report.modelBasis ?? ''}\n'
        '${report.storageAdvice ?? ''}\n'
        '${report.storage?.citations.map((c) => '${c.title}: ${c.url}').join('\n') ?? ''}\n'
        '${report.agentTrace.map((step) => 'Attempt ${step.attempt} (${step.planLabel}): ${step.outcome.label}').join('\n')}\n'
        '${report.notes.join('\n')}';
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Report copied.')));
    }
  }

  /// Shares the report as a PDF, anchored to [button] for the iPad popover.
  void _share(BuildContext button, WidgetRef ref) {
    final box = button.findRenderObject() as RenderBox?;
    final origin = box != null && box.hasSize
        ? box.localToGlobal(Offset.zero) & box.size
        : null;
    ref
        .read(reportShareViewModelProvider.notifier)
        .share(report, photo: preview, origin: origin);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sharing = ref.watch(reportShareViewModelProvider);
    final verified = report.verified;
    final estimated = report.estimated;
    final accent = verified
        ? AppTheme.lime
        : estimated
        ? _estimateAccent
        : const Color(0xffffcf88);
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
                    verified
                        ? Icons.verified_outlined
                        : estimated
                        ? Icons.travel_explore
                        : Icons.info_outline,
                    color: accent,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      verified
                          ? 'Quality report'
                          : estimated
                          ? 'Estimated report'
                          : 'Another look will help',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => _copy(context),
                    tooltip: 'Copy report',
                    icon: const Icon(Icons.copy_outlined),
                  ),
                  Builder(
                    builder: (button) => IconButton(
                      onPressed: sharing ? null : () => _share(button, ref),
                      tooltip: 'Share report as PDF',
                      icon: sharing
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.ios_share_outlined),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                report.produce,
                style: Theme.of(context).textTheme.headlineMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  Chip(label: Text(report.freshness)),
                  Chip(
                    label: Text(report.status.label),
                    side: BorderSide(color: accent),
                  ),
                  if (report.estimate case final estimate?)
                    Chip(
                      label: Text(estimate.label),
                      side: const BorderSide(color: _estimateAccent),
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
                      : estimated
                      ? 'Why this is an estimate'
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
        if (report.estimate case final estimate?) ...[
          const SizedBox(height: 16),
          _estimateCard(estimate),
        ],
        if (report.spoilageMap case final map?) ...[
          const SizedBox(height: 16),
          SpoilageMapCard(map: map, preview: preview),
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
                          'These features do not identify which pixels caused this prediction; the spoilage map, when shown, does that by covering areas and re-classifying. Brown-pixel measurements are separate observations, not a model explanation.',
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
                report.quality?.acceptable == true
                    ? 'Acceptable'
                    : 'Review capture',
              ),
              if (report.quality?.blurScore case final value?)
                _measurement('Sharpness score', value.toStringAsFixed(1)),
              if (report.quality?.blurEffect case final value?)
                _measurement(
                  'Blur effect (0 sharp, 1 blurred)',
                  value.toStringAsFixed(2),
                ),
              if (report.quality?.corrections case final corrections?
                  when corrections.isNotEmpty)
                _measurement('Corrected by the agent', corrections.join(' ')),
              if (report.quality?.brightness case final value?)
                _measurement('Brightness / 255', value.toStringAsFixed(1)),
              if (report.brownPixelFraction case final value?)
                _measurement(
                  'Brown pixels · full frame',
                  '${(value * 100).toStringAsFixed(1)}%',
                ),
              if (report.plan case final plan?) ...[
                _measurement('Planner', report.planner.replaceAll('_', ' ')),
                const SizedBox(height: 8),
                Text(
                  plan.reason,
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
              if (report.storage case final storage?) ...[
                if (storage.action case final action?)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Chip(
                      label: Text(action.label),
                      backgroundColor: _actionColor(action),
                    ),
                  ),
                Text(storage.advice, style: const TextStyle(height: 1.7)),
                if (storage.grounded)
                  ..._groundedAdvice(storage)
                else
                  const Padding(
                    padding: EdgeInsets.only(top: 12),
                    child: Text(
                      'General handling guidance · consult USDA FoodKeeper for item-specific advice.',
                      style: TextStyle(color: AppTheme.muted, fontSize: 12),
                    ),
                  ),
              ] else
                const Text(
                  'Storage advice is available after a reliable assessment.',
                  style: TextStyle(height: 1.7),
                ),
            ],
          ),
        ),
        if (report.agentTrace.isNotEmpty) ...[
          const SizedBox(height: 16),
          StudioCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'What the agent tried',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                const Text(
                  'When a blurred or badly exposed photo gives an uncertain result, '
                  'the agent re-plans with different preprocessing and classifies '
                  'again. Items outside the trained model go to the estimate branch '
                  'instead of the classifier.',
                  style: TextStyle(color: AppTheme.muted, height: 1.5),
                ),
                ...report.agentTrace.map(_agentStep),
              ],
            ),
          ),
        ],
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

  static const _estimateAccent = Color(0xffb9b4ff);

  Widget _estimateCard(ProduceEstimate estimate) => StudioCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Outside the trained model',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Text(estimate.reason, style: const TextStyle(height: 1.6)),
        const SizedBox(height: 6),
        Text(
          [
            estimate.agreement.label,
            if (estimate.confidence case final confidence?)
              'vision model ${(confidence * 100).toStringAsFixed(0)}% sure',
            ?estimate.visionModel,
          ].join(' · '),
          style: const TextStyle(color: AppTheme.muted, height: 1.5),
        ),
        if (estimate.trainedClass case final trained?)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'This looks like $trained, which the model was trained on, but the '
              'photo differs from the training photos, so the trained classifier '
              'was not used.',
              style: const TextStyle(color: AppTheme.muted, height: 1.5),
            ),
          ),
        if (estimate.evidence.isNotEmpty) ...[
          const SizedBox(height: 12),
          const Text(
            'What is visible',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          ...estimate.evidence.map(
            (item) => Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text('• $item', style: const TextStyle(height: 1.5)),
            ),
          ),
        ],
        if (estimate.candidates.isNotEmpty) ...[
          const SizedBox(height: 12),
          const Text(
            'Candidates',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          ...estimate.candidates.map(
            (candidate) => _measurement(
              '${candidate.sourceLabel} · ${candidate.name}'
                  '${candidate.freshness == null ? '' : ' · ${candidate.freshness}'}',
              '${(candidate.probability * 100).toStringAsFixed(1)}%',
            ),
          ),
          const Text(
            'CLIP values are probabilities over the produce vocabulary; the '
            'vision model value is its own stated confidence.',
            style: TextStyle(color: AppTheme.muted, fontSize: 12, height: 1.5),
          ),
        ],
        if (report.openSet case final check?)
          Material(
            type: MaterialType.transparency,
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: const Text('Why the trained model was not used'),
              children: check.reasons
                  .map(
                    (reason) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(reason, style: const TextStyle(height: 1.5)),
                    ),
                  )
                  .toList(),
            ),
          ),
      ],
    ),
  );

  static Color _actionColor(AdviceAction action) => switch (action) {
    AdviceAction.store => AppTheme.lime.withValues(alpha: 0.25),
    AdviceAction.useSoon => const Color(0xffffcf88).withValues(alpha: 0.35),
    AdviceAction.discard => const Color(0xffff8a7a).withValues(alpha: 0.35),
  };

  List<Widget> _groundedAdvice(StorageGuidance storage) => [
    const SizedBox(height: 8),
    if (storage.location case final location?) _measurement('Where', location),
    ...storage.shelfLife.map(
      (item) => _measurement(_capitalize(item.place), item.duration),
    ),
    if (storage.idealTemperature case final temperature?)
      _measurement('Ideal storage', temperature),
    if (storage.ethylene case final ethylene?)
      _measurement('Ethylene', ethylene),
    if (storage.keepApart case final keepApart?)
      _measurement('Keep apart', keepApart),
    ...storage.safety.indexed.map(
      (entry) => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Text(
          '${entry.$1 + 1}. ${entry.$2}',
          style: const TextStyle(height: 1.5),
        ),
      ),
    ),
    const SizedBox(height: 12),
    const Text('Sources', style: TextStyle(fontWeight: FontWeight.w600)),
    ...storage.citations.map(
      (citation) => Padding(
        padding: const EdgeInsets.only(top: 6),
        child: SelectableText(
          '${citation.title}\n${citation.url}',
          style: const TextStyle(
            color: AppTheme.muted,
            fontSize: 12,
            height: 1.5,
          ),
        ),
      ),
    ),
    if (storage.grounding != AdviceGrounding.direct)
      Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Text(
          storage.grounding.label,
          style: const TextStyle(color: AppTheme.muted, fontSize: 12),
        ),
      ),
    ...storage.matched.map(
      (title) => Text(
        'Matched: $title',
        style: const TextStyle(color: AppTheme.muted, fontSize: 12),
      ),
    ),
    Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(
        'Knowledge base ${storage.knowledgeVersion ?? ''} · wording: '
        '${storage.phrasedBy == 'template' ? 'template' : '${storage.phrasedBy} (LLM)'}',
        style: const TextStyle(color: AppTheme.muted, fontSize: 12),
      ),
    ),
  ];

  static String _capitalize(String value) =>
      value.isEmpty ? value : value[0].toUpperCase() + value.substring(1);

  Widget _agentStep(AgentStep step) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(switch (step.outcome) {
          AgentOutcome.verified => Icons.check_circle_outline,
          AgentOutcome.outsideTrainedClasses => Icons.travel_explore,
          _ => Icons.replay,
        }, color: step.selected ? AppTheme.lime : AppTheme.muted),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Attempt ${step.attempt} · ${step.planLabel} · ${step.outcome.label}'
                '${step.selected ? ' · reported' : ''}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              if (step.prediction case final prediction?)
                Text(
                  '${prediction.produce} · ${prediction.freshness} · '
                  '${(prediction.confidence * 100).toStringAsFixed(1)}% confidence',
                  style: const TextStyle(height: 1.5),
                ),
              if (step.qualityAfter?.blurEffect case final value?)
                Text(
                  'After preprocessing: blur effect ${value.toStringAsFixed(2)}',
                  style: const TextStyle(color: AppTheme.muted, height: 1.5),
                ),
              if (step.failedChecks.isNotEmpty)
                Text(
                  'Needs review: ${step.failedChecks.map((id) => id.replaceAll('_', ' ')).join(', ')}',
                  style: const TextStyle(color: AppTheme.muted, height: 1.5),
                ),
            ],
          ),
        ),
      ],
    ),
  );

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
