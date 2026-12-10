import 'package:material_ui/material_ui.dart';

import 'screens/produce_screen.dart';
import 'core/config/app_config.dart';
import 'core/theme/app_theme.dart';

void main() => runApp(const FreshLifeApp());

class FreshLifeApp extends StatelessWidget {
  const FreshLifeApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: AppConfig.appName,
    debugShowCheckedModeBanner: false,
    theme: AppTheme.theme,
    home: const ProduceScreen(),
  );
}
