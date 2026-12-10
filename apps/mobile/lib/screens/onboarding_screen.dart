import 'package:material_ui/material_ui.dart';
import '../core/config/app_config.dart';
import '../core/theme/app_theme.dart';
import '../widgets/studio_card.dart';

class OnboardingScreen extends StatefulWidget {
  final Future<void> Function() onComplete;
  const OnboardingScreen({super.key, required this.onComplete});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _step = 0;
  bool _saving = false;
  String? _error;
  static const _titles = [
    'Fresh starts here.',
    'A closer look.\nA smarter choice.',
    'Meet your\nproduce co-pilot.',
  ];
  static const _subtitles = [
    'Scan • assess • compare\nMake more of every fresh find.',
    'Capture one fruit or vegetable. Understand its visible quality and find practical storage guidance.',
    'Measured image quality, adaptive tools, and verified predictions — with a clear next step when the result is uncertain.',
  ];
  Future<void> _next() async {
    if (_step < 2) {
      setState(() => _step++);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onComplete();
    } on Exception {
      if (mounted) {
        setState(
          () => _error = 'Could not save your preference. Please retry.',
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 580),
          child: ListView(
            padding: const EdgeInsets.all(28),
            children: [
              const SizedBox(height: 20),
              const Row(
                children: [
                  Icon(Icons.eco, color: AppTheme.lime),
                  SizedBox(width: 10),
                  Text(
                    AppConfig.appName,
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 35),
              StudioCard(
                padding: EdgeInsets.zero,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Image.asset(
                        'test_assets/produce.jpg',
                        height: 260,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        semanticLabel: 'Fresh produce',
                      ),
                      Container(
                        height: 260,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.transparent, AppTheme.background],
                          ),
                        ),
                      ),
                      if (_step == 2)
                        const Icon(
                          Icons.smart_toy_outlined,
                          size: 110,
                          color: AppTheme.lime,
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 30),
              Text(
                _titles[_step],
                style: const TextStyle(
                  fontSize: 38,
                  height: 1.1,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -1.5,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                _subtitles[_step],
                style: const TextStyle(
                  color: AppTheme.muted,
                  fontSize: 16,
                  height: 1.7,
                ),
              ),
              const SizedBox(height: 30),
              Row(
                children: List.generate(
                  3,
                  (index) => Container(
                    margin: const EdgeInsets.only(right: 7),
                    height: 6,
                    width: index == _step ? 30 : 7,
                    decoration: BoxDecoration(
                      color: index == _step ? AppTheme.lime : AppTheme.border,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              if (_error != null)
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              FilledButton.icon(
                onPressed: _saving ? null : _next,
                icon: const Icon(Icons.arrow_forward),
                label: Text(
                  _step == 2
                      ? 'Start exploring'
                      : _step == 0
                      ? 'Get started'
                      : 'Next',
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
