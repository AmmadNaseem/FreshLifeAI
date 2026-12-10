import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import '../controllers/freshlife_controller.dart';
import '../core/config/app_config.dart';
import '../core/theme/app_theme.dart';
import '../models/assessment.dart';
import '../services/api_client.dart';
import '../widgets/result_report.dart';
import '../widgets/studio_card.dart';
import 'live_camera_screen.dart';

class ComparisonScreen extends StatefulWidget {
  final FreshLifeController controller;
  const ComparisonScreen({super.key, required this.controller});
  @override
  State<ComparisonScreen> createState() => _ComparisonScreenState();
}

class _ComparisonScreenState extends State<ComparisonScreen> {
  final _photos = <XFile?>[null, null];
  final _previews = <Uint8List?>[null, null];
  bool _busy = false;
  String? _error;
  Map<String, dynamic>? _comparison;

  Future<void> _pick(int index, ImageSource source) async {
    if (!mounted) return;
    try {
      final photo = source == ImageSource.camera
          ? Navigator.push<XFile>(
              context,
              MaterialPageRoute(builder: (_) => const LiveCameraScreen()),
            )
          : ImagePicker().pickImage(
              source: source,
              maxWidth: AppConfig.photoMaxWidth.toDouble(),
              imageQuality: AppConfig.photoQuality,
            );
      final image = await photo;
      if (image == null || !mounted) return;
      final bytes = await image.readAsBytes();
      if (bytes.isEmpty || bytes.length > AppConfig.maxUploadBytes) {
        throw const ApiFailure(
          'Choose a photo within the configured upload limit.',
        );
      }
      if (mounted) {
        setState(() {
          _photos[index] = image;
          _previews[index] = bytes;
          _comparison = null;
          _error = null;
        });
      }
    } on ApiFailure catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on Exception {
      if (mounted) {
        setState(() => _error = 'The photo could not be opened. Please retry.');
      }
    }
  }

  Future<void> _compare() async {
    final first = _photos[0];
    final second = _photos[1];
    if (first == null || second == null || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await widget.controller.api.compare(first, second);
      if (!mounted) return;
      setState(() => _comparison = result);
      await widget.controller.remember([
        Assessment(result['first'] as Map<String, dynamic>),
        Assessment(result['second'] as Map<String, dynamic>),
      ]);
    } on ApiFailure catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on Exception {
      if (mounted) {
        setState(
          () => _error = 'Comparison failed. Check your connection and retry.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(22),
    children: [
      const SectionHeading(
        eyebrow: 'Side by side',
        title: 'Choose the fresher one.',
        subtitle:
            'Compare two items of the same produce category. Let measured quality guide your choice.',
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
                    if (_previews[index] case final bytes?)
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
                          onPressed: _busy
                              ? null
                              : () => _pick(index, ImageSource.camera),
                          tooltip: 'Camera item ${index + 1}',
                          icon: const Icon(Icons.camera_alt_outlined),
                        ),
                        IconButton(
                          onPressed: _busy
                              ? null
                              : () => _pick(index, ImageSource.gallery),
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
        onPressed: _busy || _photos.any((p) => p == null) ? null : _compare,
        icon: const Icon(Icons.balance_outlined),
        label: Text(_busy ? 'Comparing…' : 'Compare produce'),
      ),
      if (_busy)
        const Padding(
          padding: EdgeInsets.all(20),
          child: LinearProgressIndicator(),
        ),
      if (_error != null)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Text(
            _error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
      if (_comparison case final result?) ...[
        const SizedBox(height: 20),
        StudioCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                switch (result['preferred']) {
                  'first' => 'Item A is preferred',
                  'second' => 'Item B is preferred',
                  'tie' => 'Same predicted freshness',
                  _ => 'No reliable comparison',
                },
                style: const TextStyle(
                  color: AppTheme.lime,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                result['reason'] as String,
                style: const TextStyle(height: 1.6),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        ResultReport(
          report: Assessment(result['first'] as Map<String, dynamic>),
        ),
        const SizedBox(height: 20),
        ResultReport(
          report: Assessment(result['second'] as Map<String, dynamic>),
        ),
      ],
    ],
  );
}
