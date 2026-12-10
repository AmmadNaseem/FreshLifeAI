import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/config/client_config_repository.dart';
import '../core/theme/app_theme.dart';
import 'router.dart';

class FreshLifeApp extends ConsumerWidget {
  const FreshLifeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    title: ref.watch(clientConfigProvider.select((config) => config.appName)),
    debugShowCheckedModeBanner: false,
    theme: AppTheme.theme,
    routerConfig: ref.watch(routerProvider),
  );
}
