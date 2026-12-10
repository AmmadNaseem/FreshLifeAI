import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import '../controllers/freshlife_controller.dart';
import '../core/config/app_config.dart';
import '../core/theme/app_theme.dart';
import '../models/assessment.dart';
import '../services/api_client.dart';
import '../widgets/result_report.dart';
import '../widgets/scan_overlay.dart';
import '../widgets/studio_card.dart';

class AnalysisScreen extends StatefulWidget {
  final XFile photo;
  final FreshLifeController controller;
  const AnalysisScreen({
    super.key,
    required this.photo,
    required this.controller,
  });
  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen> {
  Uint8List? _preview;
  Assessment? _report;
  String? _error;
  bool _notProduce = false;
  bool _busy = true;
  @override
  void initState() {
    super.initState();
    _analyze();
  }

  Future<void> _analyze() async {
    setState(() {
      _busy = true;
      _error = null;
      _notProduce = false;
    });
    try {
      final bytes = await widget.photo.readAsBytes();
      if (bytes.isEmpty || bytes.length > AppConfig.maxUploadBytes) {
        throw const ApiFailure(
          'Choose a nonempty photo within the configured upload limit.',
        );
      }
      if (!mounted) return;
      setState(() => _preview = bytes);
      final report = await widget.controller.api.assess(widget.photo);
      if (!mounted) return;
      setState(() => _report = report);
      await widget.controller.remember([report]);
    } on ApiFailure catch (error) {
      if (mounted) {
        setState(() {
          _error = error.message;
          _notProduce = error.notProduce;
        });
      }
    } on Exception {
      if (mounted) {
        setState(
          () => _error =
              'The photo could not be processed. Check Settings or try another image.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(_busy ? 'Analyzing produce' : 'Your quality report'),
    ),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 650),
          child: ListView(
            padding: const EdgeInsets.all(22),
            children: [
              SectionHeading(
                eyebrow: _busy
                    ? 'Vision studio / analyzing'
                    : 'Vision studio / complete',
                title: _busy
                    ? 'A closer look, naturally.'
                    : 'Fresh insight. Clear next steps.',
                subtitle: _busy
                    ? 'Uploading your photo and running quality checks, adaptive planning, classification, and verification.'
                    : 'Measured from your photo. Saved to your history.',
              ),
              const SizedBox(height: 22),
              if (_preview case final bytes?)
                ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: SizedBox(
                    height: 270,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.memory(
                          bytes,
                          fit: BoxFit.cover,
                          semanticLabel: 'Uploaded produce',
                        ),
                        if (_busy)
                          const ScanOverlay(label: 'ANALYSIS IN PROGRESS'),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 18),
              if (_busy)
                const StudioCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.smart_toy_outlined, color: AppTheme.lime),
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
              if (_error case final error?)
                StudioCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Icon(
                        _notProduce
                            ? Icons.no_food_outlined
                            : Icons.cloud_off_outlined,
                        color: AppTheme.lime,
                        size: 40,
                      ),
                      const SizedBox(height: 15),
                      Semantics(
                        liveRegion: true,
                        child: Text(error, style: const TextStyle(height: 1.6)),
                      ),
                      const SizedBox(height: 18),
                      if (_notProduce) ...[
                        FilledButton.icon(
                          onPressed: () =>
                              Navigator.pop(context, ImageSource.camera),
                          icon: const Icon(Icons.photo_camera_outlined),
                          label: const Text('Take another photo'),
                        ),
                        TextButton(
                          onPressed: () =>
                              Navigator.pop(context, ImageSource.gallery),
                          child: const Text('Choose from gallery'),
                        ),
                      ] else ...[
                        FilledButton(
                          onPressed: _analyze,
                          child: const Text('Retry upload'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Back to workspace'),
                        ),
                      ],
                    ],
                  ),
                ),
              if (_report case final report?)
                ResultReport(
                  report: report,
                  onRetake: () => Navigator.pop(context, ImageSource.camera),
                  onGallery: () => Navigator.pop(context, ImageSource.gallery),
                ),
              if (widget.controller.warning case final warning?)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Text(
                    warning,
                    style: const TextStyle(color: AppTheme.muted),
                  ),
                ),
              const SizedBox(height: 22),
              if (!_busy && _report != null)
                FilledButton.icon(
                  onPressed: () => Navigator.pop(context),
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
