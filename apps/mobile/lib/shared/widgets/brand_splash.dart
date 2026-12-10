import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/client_config_repository.dart';
import '../../core/theme/app_theme.dart';

/// Continues the native launch branding while local preferences initialize.
class BrandSplash extends ConsumerWidget {
  const BrandSplash({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    backgroundColor: AppTheme.background,
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 220,
                height: 220,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [Color(0xff214d32), AppTheme.background],
                  ),
                ),
                child: Image.asset(
                  'assets/branding/freshlife-mark.png',
                  semanticLabel:
                      'FreshLife AI leaf and intelligence scanner logo',
                ),
              ),
              const SizedBox(height: 24),
              Text(
                ref.watch(clientConfigProvider.select((c) => c.appName)),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'FRESH INTELLIGENCE',
                style: TextStyle(
                  color: AppTheme.lime,
                  letterSpacing: 3,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 36),
              const SizedBox(
                width: 100,
                child: LinearProgressIndicator(
                  semanticsLabel: 'Preparing FreshLife',
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
