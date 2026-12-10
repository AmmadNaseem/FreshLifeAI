import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/client_config_repository.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/studio_card.dart';
import 'onboarding_view_model.dart';

class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  static const titles = [
    'Fresh starts here.',
    'A closer look.\nA smarter choice.',
    'Meet your\nproduce co-pilot.',
  ];
  static const subtitles = [
    'Scan • assess • compare\nMake more of every fresh find.',
    'Capture one fruit or vegetable. Understand its visible quality and find practical storage guidance.',
    'Measured image quality, adaptive tools, and verified predictions — with a clear next step when the result is uncertain.',
  ];
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final onboarding = ref.watch(onboardingViewModelProvider);
    final step = onboarding.step;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 580),
            child: ListView(
              padding: const EdgeInsets.all(28),
              children: [
                const SizedBox(height: 20),
                Row(
                  children: [
                    const Icon(Icons.eco, color: AppTheme.lime),
                    const SizedBox(width: 10),
                    Text(
                      ref.watch(clientConfigProvider.select((c) => c.appName)),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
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
                        if (step == 2)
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
                  titles[step],
                  style: const TextStyle(
                    fontSize: 38,
                    height: 1.1,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -1.5,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  subtitles[step],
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
                      width: index == step ? 30 : 7,
                      decoration: BoxDecoration(
                        color: index == step ? AppTheme.lime : AppTheme.border,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                if (onboarding.error case final error?)
                  Text(
                    error,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                FilledButton.icon(
                  onPressed: onboarding.saving
                      ? null
                      : ref.read(onboardingViewModelProvider.notifier).next,
                  icon: const Icon(Icons.arrow_forward),
                  label: Text(
                    step == 2
                        ? 'Start exploring'
                        : step == 0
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
}
