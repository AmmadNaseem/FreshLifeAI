import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/configuration_error_app.dart';
import 'core/config/app_config.dart';
import 'core/config/client_config.dart';

export 'app/app.dart' show FreshLifeApp;

void main() {
  final problems = AppConfig.problems(ClientConfig.bootstrap.problems);
  if (problems.isNotEmpty) {
    debugPrint(
      'FreshLife mobile configuration is incomplete: ${problems.join('; ')}. '
      'Run scripts/export_client_config.py, then start Flutter with '
      '--dart-define-from-file=.env (see apps/mobile/.env.example).',
    );
    runApp(ConfigurationErrorApp(problems: problems));
    return;
  }
  runApp(const ProviderScope(child: FreshLifeApp()));
}
