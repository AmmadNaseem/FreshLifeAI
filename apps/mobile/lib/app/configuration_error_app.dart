import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';

/// Shown instead of the app when the build is missing its `.env` values, so a
/// misconfigured run explains itself instead of staying on the splash screen.
class ConfigurationErrorApp extends StatelessWidget {
  const ConfigurationErrorApp({super.key, required this.problems});

  final List<String> problems;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.theme,
    home: _ConfigurationErrorScreen(problems: problems),
  );
}

class _ConfigurationErrorScreen extends StatelessWidget {
  const _ConfigurationErrorScreen({required this.problems});

  final List<String> problems;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Icon(
              Icons.settings_suggest_outlined,
              size: 48,
              color: theme.colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              'This build is missing its settings',
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            const Text(
              'Run scripts/export_client_config.py, then build or run the app '
              'with --dart-define-from-file=.env from apps/mobile.',
            ),
            const SizedBox(height: 16),
            for (final problem in problems)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text('• $problem'),
              ),
          ],
        ),
      ),
    );
  }
}
