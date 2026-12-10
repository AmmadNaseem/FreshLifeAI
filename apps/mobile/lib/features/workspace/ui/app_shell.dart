import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/client_config_repository.dart';
import '../../../core/theme/app_theme.dart';
import 'workspace_view_model.dart';

/// Workspace frame: app bar, error banner and the Home / Compare / History /
/// Settings tabs.
class AppShell extends ConsumerWidget {
  final StatefulNavigationShell navigationShell;
  const AppShell({super.key, required this.navigationShell});

  static const settingsTab = 3;

  void _go(WidgetRef ref, int index) {
    ref.read(workspaceViewModelProvider.notifier).dismissError();
    navigationShell.goBranch(index);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workspace = ref.watch(workspaceViewModelProvider);
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.eco, color: AppTheme.lime),
            const SizedBox(width: 9),
            Text(
              ref.watch(clientConfigProvider.select((c) => c.appName)),
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => _go(ref, settingsTab),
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
                if (workspace.error case final message?)
                  MaterialBanner(
                    content: Text(message),
                    actions: [
                      TextButton(
                        onPressed: ref
                            .read(workspaceViewModelProvider.notifier)
                            .dismissError,
                        child: const Text('Dismiss'),
                      ),
                    ],
                  ),
                Expanded(child: navigationShell),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: workspace.picking
            ? null
            : (index) => _go(ref, index),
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
  }
}
