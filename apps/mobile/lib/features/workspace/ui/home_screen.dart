import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/scan_overlay.dart';
import '../../../shared/widgets/studio_card.dart';
import '../../capture/ui/photo_capture.dart';
import '../../connection/ui/connection_view_model.dart';
import '../../history/data/history_repository.dart';
import 'workspace_view_model.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  WorkspaceViewModel get _workspace =>
      ref.read(workspaceViewModelProvider.notifier);

  @override
  void initState() {
    super.initState();
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      _recoverLostPhoto();
    }
  }

  Future<void> _recoverLostPhoto() async {
    final photo = await _workspace.recoverLostPhoto();
    if (photo != null && mounted) await _openPhoto(photo);
  }

  /// Analyzes [photo]; the analysis screen may ask for another photo.
  Future<void> _openPhoto(XFile photo) async {
    final nextSource = await context.push<ImageSource>(
      Routes.analysis,
      extra: photo,
    );
    if (nextSource != null && mounted) await _pick(nextSource);
  }

  Future<void> _pick(ImageSource source) async {
    final photo = await _workspace.pick(
      () => capturePhoto(context, ref, source),
    );
    if (photo != null && mounted) await _openPhoto(photo);
  }

  void _goTab(String location) {
    _workspace.dismissError();
    context.go(location);
  }

  @override
  Widget build(BuildContext context) {
    final connection = ref.watch(connectionViewModelProvider);
    final reportCount = ref.watch(historyProvider).value?.length ?? 0;
    final picking = ref.watch(
      workspaceViewModelProvider.select((workspace) => workspace.picking),
    );
    return ListView(
      padding: const EdgeInsets.all(22),
      children: [
        const SectionHeading(
          eyebrow: 'FreshLife / vision studio',
          title: 'Good food.\nBetter decisions.',
          subtitle: 'Your produce, seen in a new light. Scan, understand, and store it smarter.',
        ),
        const SizedBox(height: 24),
        ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: SizedBox(
            height: 245,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  'test_assets/produce.jpg',
                  fit: BoxFit.cover,
                  semanticLabel: 'Example banana, ready to scan',
                ),
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.black12, Color(0xcc071c18)],
                    ),
                  ),
                ),
                const ScanOverlay(active: false, label: 'A FRESH PERSPECTIVE'),
                const Positioned(
                  bottom: 24,
                  left: 24,
                  right: 24,
                  child: Text(
                    'One photo.\nA little more clarity.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      height: 1.1,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            Expanded(
              child: _action(
                picking,
                Icons.camera_alt_outlined,
                'Camera',
                'Scan produce',
                () => _pick(ImageSource.camera),
                true,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _action(
                picking,
                Icons.photo_outlined,
                'Gallery',
                'Upload an image',
                () => _pick(ImageSource.gallery),
                false,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _action(
                picking,
                Icons.balance_outlined,
                'Compare',
                'Two fresh perspectives',
                () => _goTab(Routes.compare),
                false,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _action(
                picking,
                Icons.history,
                'My history',
                '$reportCount saved reports',
                () => _goTab(Routes.history),
                false,
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        StudioCard(
          child: Row(
            children: [
              const Icon(Icons.wifi_tethering, color: AppTheme.lime),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      connection.address,
                      style: const TextStyle(fontSize: 12),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      connection.status,
                      style: const TextStyle(
                        color: AppTheme.muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => _goTab(Routes.settings),
                child: const Text('Connect'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'A thoughtful workflow',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => context.push(Routes.courseLab),
          icon: const Icon(Icons.science_outlined),
          label: const Text('Explore classical vision techniques'),
        ),
        const SizedBox(height: 12),
        const Text(
          'Image quality → adaptive tools → produce & freshness → verification → storage guidance',
          style: TextStyle(color: AppTheme.muted, height: 1.8),
        ),
        const SizedBox(height: 18),
        const Text(
          'Visible appearance is a guide, not a food safety test. An uncertain result asks for a clearer photo.',
          style: TextStyle(color: AppTheme.muted, fontSize: 12, height: 1.6),
        ),
      ],
    );
  }

  Widget _action(
    bool picking,
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
    bool primary,
  ) => Material(
    color: primary ? AppTheme.lime : AppTheme.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(22),
      side: BorderSide(color: primary ? AppTheme.lime : AppTheme.border),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: picking ? null : onTap,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              size: 30,
              color: primary ? AppTheme.background : AppTheme.lime,
            ),
            const SizedBox(height: 18),
            Text(
              title,
              style: TextStyle(
                color: primary ? AppTheme.background : Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 17,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              subtitle,
              style: TextStyle(
                color: primary ? const Color(0xff36502a) : AppTheme.muted,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
