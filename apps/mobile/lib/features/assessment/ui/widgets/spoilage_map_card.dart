import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/studio_card.dart';
import '../../domain/assessment.dart';

/// Shows where the classifier sees spoilage, with a Photo / Heatmap toggle.
///
/// The toggle is ephemeral view state, so it lives in this widget rather than
/// in a view model.
enum _SpoilageView { both, photo, heatmap }

/// Shows where the app sees spoilage, with Both / Photo / Heatmap views.
class SpoilageMapCard extends StatefulWidget {
  final SpoilageMap map;

  /// The uploaded photo; without it (saved reports) only the overlay is shown.
  final Uint8List? preview;

  const SpoilageMapCard({super.key, required this.map, this.preview});

  @override
  State<SpoilageMapCard> createState() => _SpoilageMapCardState();
}

class _SpoilageMapCardState extends State<SpoilageMapCard> {
  _SpoilageView _view = _SpoilageView.both;
  Uint8List? _overlay;

  @override
  void initState() {
    super.initState();
    _overlay = widget.map.overlayBytes;
  }

  @override
  void didUpdateWidget(SpoilageMapCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.map.overlay != widget.map.overlay) {
      _overlay = widget.map.overlayBytes;
    }
  }

  String _percent(double value, [int digits = 1]) =>
      '${(value * 100).toStringAsFixed(digits)}%';

  @override
  Widget build(BuildContext context) {
    final map = widget.map;
    final overlay = _overlay;
    final preview = widget.preview;
    final aspect = map.width > 0 && map.height > 0
        ? map.width / map.height
        : 1.0;
    final colourOnly = map.colourOnly;
    return StudioCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            colourOnly ? 'Discoloured areas' : 'Where we see spoilage',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          if (preview != null && overlay != null) ...[
            const SizedBox(height: 12),
            SegmentedButton<_SpoilageView>(
              showSelectedIcon: false,
              segments: [
                const ButtonSegment(
                  value: _SpoilageView.both,
                  icon: Icon(Icons.compare_outlined),
                  label: Text('Both'),
                ),
                const ButtonSegment(
                  value: _SpoilageView.photo,
                  icon: Icon(Icons.photo_outlined),
                  label: Text('Photo'),
                ),
                ButtonSegment(
                  value: _SpoilageView.heatmap,
                  icon: const Icon(Icons.local_fire_department_outlined),
                  label: Text(colourOnly ? 'Outlines' : 'Heatmap'),
                ),
              ],
              selected: {_view},
              onSelectionChanged: (selection) =>
                  setState(() => _view = selection.first),
            ),
          ],
          const SizedBox(height: 14),
          if (preview != null && overlay != null && _view == _SpoilageView.both)
            Row(
              children: [
                Expanded(child: _image(preview, aspect, false, 'Original')),
                const SizedBox(width: 10),
                Expanded(child: _image(overlay, aspect, true, 'Spoilage map')),
              ],
            )
          else if (preview != null && _view == _SpoilageView.photo)
            _image(preview, aspect, false, null)
          else if (overlay != null)
            _image(overlay, aspect, true, null),
          const SizedBox(height: 10),
          Text(
            map.legend,
            style: const TextStyle(color: AppTheme.muted, height: 1.5),
          ),
          const SizedBox(height: 8),
          _row('Damaged-looking area', switch (map.affectedAreaPercent) {
            final area? => _percent(area / 100),
            null => 'Not estimated',
          }),
          if (!colourOnly) ...[
            _row('Spoilage score', _percent(map.baselineScore, 0)),
            _row('Strongest glow', _percent(map.peakEvidence, 0)),
          ],
          ...map.regions.indexed.map(
            (entry) => _row(
              'Spot ${entry.$1 + 1} · ${_percent(entry.$2.areaPercent / 100)} of the item',
              colourOnly ? '' : 'glow ${_percent(entry.$2.modelEvidence, 0)}',
            ),
          ),
          Material(
            type: MaterialType.transparency,
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: const Text('How to read this map'),
              children: [
                if (!colourOnly)
                  const Text(
                    'We hide one part of the photo at a time and check it again. '
                    'If the item looks less spoiled with a spot hidden, that spot glows. '
                    'The brighter the glow, the more it counted.',
                    style: TextStyle(height: 1.6),
                  ),
                ...map.notes.map(
                  (note) => Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      note,
                      style: const TextStyle(
                        color: AppTheme.muted,
                        height: 1.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _image(
    Uint8List bytes,
    double aspect,
    bool overlay,
    String? caption,
  ) => Column(
    children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: AspectRatio(
          aspectRatio: aspect,
          child: Image.memory(
            bytes,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            semanticLabel: overlay
                ? 'Photo with glowing areas where the app sees signs of spoilage, and tinted outlines around darker, greyer or wrinkled spots'
                : 'Uploaded produce without overlay',
          ),
        ),
      ),
      if (caption != null) ...[
        const SizedBox(height: 6),
        Text(
          caption,
          style: const TextStyle(color: AppTheme.muted, fontSize: 12),
        ),
      ],
    ],
  );

  Widget _row(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        Expanded(
          child: Text(label, style: const TextStyle(color: AppTheme.muted)),
        ),
        const SizedBox(width: 12),
        Text(value, textAlign: TextAlign.right),
      ],
    ),
  );
}
