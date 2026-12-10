import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import '../core/config/app_config.dart';
import '../core/theme/app_theme.dart';
import '../services/api_client.dart';
import '../widgets/studio_card.dart';
import 'live_camera_screen.dart';

class CourseLabScreen extends StatefulWidget {
  final ApiClient api;
  const CourseLabScreen({super.key, required this.api});
  @override
  State<CourseLabScreen> createState() => _CourseLabScreenState();
}

class _CourseLabScreenState extends State<CourseLabScreen> {
  final _frames = <XFile?>[null, null];
  bool _busy = false;
  String? _error;
  Map<String, dynamic>? _result;

  Future<void> _pick(int index, ImageSource source) async {
    if (_busy) return;
    try {
      final future = source == ImageSource.camera
          ? Navigator.push<XFile>(
              context,
              MaterialPageRoute(builder: (_) => const LiveCameraScreen()),
            )
          : ImagePicker().pickImage(
              source: source,
              maxWidth: AppConfig.photoMaxWidth.toDouble(),
              imageQuality: AppConfig.photoQuality,
            );
      final photo = await future;
      if (photo != null && mounted) {
        setState(() {
          _frames[index] = photo;
          _result = null;
          _error = null;
        });
      }
    } on Exception {
      if (mounted) {
        setState(
          () => _error =
              'The image could not be opened. Check device permissions.',
        );
      }
    }
  }

  Future<void> _run() async {
    final first = _frames[0];
    if (first == null || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
      _result = null;
    });
    try {
      final result = await widget.api.courseLab(first, _frames[1]);
      if (mounted) setState(() => _result = result);
    } on ApiFailure catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on Exception {
      if (mounted) {
        setState(
          () => _error =
              'Visual outputs could not be loaded. Check the backend version.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _technique(Map<String, dynamic> item) {
    final encoded = item['image'] as String?;
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: StudioCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item['title'] as String,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              'Purpose: ${item['purpose']}',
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
                    semanticLabel: item['title'] as String,
                  ),
                ),
              ),
            Text(
              item['interpretation'] as String,
              style: const TextStyle(color: AppTheme.muted, height: 1.6),
            ),
            if (item['status'] != 'complete')
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  (item['status'] as String).replaceAll('_', ' '),
                  style: const TextStyle(color: AppTheme.lime),
                ),
              ),
            for (final entry
                in (item['metrics'] as Map<String, dynamic>).entries)
              Text(
                '${entry.key.replaceAll('_', ' ')}: ${entry.value}',
                style: const TextStyle(height: 1.6),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Classical vision lab')),
    body: ListView(
      padding: const EdgeInsets.all(22),
      children: [
        const SectionHeading(
          eyebrow: 'From class to camera',
          title: 'See the techniques.',
          subtitle:
              'Real visual outputs with their purpose and limitations. These demonstrations do not change the trained freshness classifier.',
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
                  if (_frames[index] != null) Text(_frames[index]!.name),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _busy
                            ? null
                            : () => _pick(index, ImageSource.camera),
                        icon: const Icon(Icons.camera_alt_outlined),
                        label: const Text('Camera'),
                      ),
                      OutlinedButton.icon(
                        onPressed: _busy
                            ? null
                            : () => _pick(index, ImageSource.gallery),
                        icon: const Icon(Icons.photo_outlined),
                        label: const Text('Gallery'),
                      ),
                      if (index == 1 && _frames[1] != null)
                        TextButton(
                          onPressed: _busy
                              ? null
                              : () => setState(() {
                                  _frames[1] = null;
                                  _result = null;
                                }),
                          child: const Text('Remove later frame'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        FilledButton(
          onPressed: _busy || _frames[0] == null ? null : _run,
          child: Text(_busy ? 'Computing outputs…' : 'Explore techniques'),
        ),
        if (_busy)
          const Padding(
            padding: EdgeInsets.all(20),
            child: LinearProgressIndicator(),
          ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Semantics(
              liveRegion: true,
              child: Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          ),
        if (_result case final result?) ...[
          const SizedBox(height: 22),
          ...(result['techniques'] as List<dynamic>).map(
            (item) => _technique(item as Map<String, dynamic>),
          ),
          ...(result['notes'] as List<dynamic>).map(
            (note) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                note as String,
                style: const TextStyle(color: AppTheme.muted, height: 1.6),
              ),
            ),
          ),
        ],
      ],
    ),
  );
}
