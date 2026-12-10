import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import '../controllers/freshlife_controller.dart';
import '../core/config/app_config.dart';
import '../core/theme/app_theme.dart';
import '../services/api_client.dart';
import '../widgets/result_report.dart';
import '../widgets/scan_overlay.dart';
import '../widgets/studio_card.dart';
import '../widgets/brand_splash.dart';
import 'analysis_screen.dart';
import 'course_lab_screen.dart';
import 'comparison_screen.dart';
import 'live_camera_screen.dart';
import 'onboarding_screen.dart';
import 'settings_screen.dart';

class ProduceScreen extends StatefulWidget {
  final ApiClient? api;
  const ProduceScreen({super.key, this.api});
  @override
  State<ProduceScreen> createState() => _ProduceScreenState();
}

class _ProduceScreenState extends State<ProduceScreen> {
  late final FreshLifeController _controller = FreshLifeController(
    api: widget.api,
  );
  final _picker = ImagePicker();
  int _page = 0;
  bool _picking = false;
  String? _error;
  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    await _controller.initialize();
    if (!mounted || kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return;
    }
    try {
      final lost = await _picker.retrieveLostData();
      final files = lost.files;
      if (mounted && files != null && files.isNotEmpty) {
        await _openPhoto(files.first);
      }
    } on Exception {
      if (mounted) {
        setState(
          () => _error =
              'Choose your photo again to recover the interrupted upload.',
        );
      }
    }
  }

  Future<void> _openPhoto(XFile photo) async {
    final nextSource = await Navigator.push<ImageSource>(
      context,
      MaterialPageRoute(
        builder: (_) => AnalysisScreen(photo: photo, controller: _controller),
      ),
    );
    if (nextSource != null && mounted) await _pick(nextSource);
  }

  Future<void> _pick(ImageSource source) async {
    if (_picking) return;
    setState(() {
      _picking = true;
      _error = null;
    });
    XFile? image;
    try {
      image = source == ImageSource.camera
          ? await Navigator.push<XFile>(
              context,
              MaterialPageRoute(builder: (_) => const LiveCameraScreen()),
            )
          : await _picker.pickImage(
              source: source,
              maxWidth: AppConfig.photoMaxWidth.toDouble(),
              imageQuality: AppConfig.photoQuality,
            );
    } on Exception {
      if (mounted) {
        setState(
          () => _error =
              'Camera or gallery could not open. Check device permissions.',
        );
      }
    } finally {
      if (mounted) setState(() => _picking = false);
    }
    if (image != null && mounted) await _openPhoto(image);
  }

  void _go(int index) => setState(() {
    _page = index;
    _error = null;
  });

  Widget _home() => ListView(
    padding: const EdgeInsets.all(22),
    children: [
      const SectionHeading(
        eyebrow: 'FreshLife / vision studio',
        title: 'Good food.\nBetter decisions.',
        subtitle:
            'Your produce, seen in a new light. Scan, understand, and store it smarter.',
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
              Icons.balance_outlined,
              'Compare',
              'Two fresh perspectives',
              () => _go(1),
              false,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _action(
              Icons.history,
              'My history',
              '${_controller.reports.length} saved reports',
              () => _go(2),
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
                    _controller.api.baseUrl,
                    style: const TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    _controller.connectionStatus,
                    style: const TextStyle(color: AppTheme.muted, fontSize: 12),
                  ),
                ],
              ),
            ),
            TextButton(onPressed: () => _go(3), child: const Text('Connect')),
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
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CourseLabScreen(api: _controller.api),
          ),
        ),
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

  Widget _action(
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
      onTap: _picking ? null : onTap,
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

  Widget _history() => ListView(
    padding: const EdgeInsets.all(22),
    children: [
      const SectionHeading(
        eyebrow: 'Your collection',
        title: 'Fresh insights, saved.',
        subtitle: 'Revisit your quality reports. History stays on this device.',
      ),
      const SizedBox(height: 24),
      if (_controller.reports.isEmpty)
        const StudioCard(
          child: Column(
            children: [
              Icon(Icons.inventory_2_outlined, size: 50, color: AppTheme.lime),
              SizedBox(height: 18),
              Text('Your first scan is a fresh start.'),
            ],
          ),
        ),
      ..._controller.reports.map(
        (report) => Padding(
          padding: const EdgeInsets.only(bottom: 18),
          child: ResultReport(report: report),
        ),
      ),
      if (_controller.reports.isNotEmpty)
        TextButton.icon(
          onPressed: () async {
            try {
              await _controller.clearHistory();
            } on Exception {
              if (mounted) {
                setState(
                  () => _error = 'History could not be cleared. Please retry.',
                );
              }
            }
          },
          icon: const Icon(Icons.delete_outline),
          label: const Text('Clear local history'),
        ),
    ],
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _controller,
    builder: (context, _) {
      if (!_controller.ready) {
        return const BrandSplash();
      }
      if (!_controller.welcomeComplete) {
        return OnboardingScreen(onComplete: _controller.finishWelcome);
      }
      return Scaffold(
        appBar: AppBar(
          title: const Row(
            children: [
              Icon(Icons.eco, color: AppTheme.lime),
              SizedBox(width: 9),
              Text(
                AppConfig.appName,
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
              ),
            ],
          ),
          actions: [
            IconButton(
              onPressed: () => _go(3),
              tooltip: 'Settings',
              icon: const Icon(Icons.tune),
            ),
          ],
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: Column(
                children: [
                  if (_error case final message?)
                    MaterialBanner(
                      content: Text(message),
                      actions: [
                        TextButton(
                          onPressed: () => setState(() => _error = null),
                          child: const Text('Dismiss'),
                        ),
                      ],
                    ),
                  Expanded(
                    child: switch (_page) {
                      1 => ComparisonScreen(controller: _controller),
                      2 => _history(),
                      3 => SettingsScreen(controller: _controller),
                      _ => _home(),
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _page,
          onDestinationSelected: _picking ? null : _go,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.grid_view_outlined),
              selectedIcon: Icon(Icons.grid_view_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.balance_outlined),
              label: 'Compare',
            ),
            NavigationDestination(
              icon: Icon(Icons.history_outlined),
              label: 'History',
            ),
            NavigationDestination(icon: Icon(Icons.tune), label: 'Settings'),
          ],
        ),
      );
    },
  );
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
