import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/app_config.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/studio_card.dart';
import 'connection_view_model.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});
  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late final _address = TextEditingController(
    text: ref.read(connectionViewModelProvider).address,
  );

  Future<void> _connect() async {
    FocusScope.of(context).unfocus();
    await ref.read(connectionViewModelProvider.notifier).connect(_address.text);
  }

  @override
  Widget build(BuildContext context) {
    final connection = ref.watch(connectionViewModelProvider);
    final busy = connection.busy;
    return ListView(
      padding: const EdgeInsets.all(22),
      children: [
        const SectionHeading(
          eyebrow: 'Your workspace',
          title: 'Make the connection.',
          subtitle: 'One server. All your produce insights. Update the address whenever your testing setup changes.',
        ),
        const SizedBox(height: 24),
        StudioCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Row(
                children: [
                  Icon(Icons.hub_outlined, color: AppTheme.lime),
                  SizedBox(width: 12),
                  Text(
                    'Server connection',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                connection.status,
                style: const TextStyle(color: AppTheme.muted),
              ),
              const SizedBox(height: 22),
              TextField(
                controller: _address,
                enabled: !busy,
                autocorrect: false,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                  labelText: 'Server IP address or URL',
                  hintText: 'http://<laptop-ip>:<port>',
                  prefixIcon: Icon(Icons.link),
                ),
                onSubmitted: busy ? null : (_) => _connect(),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: ActionChip(
                  label: const Text('Use configured default'),
                  avatar: const Icon(Icons.wifi_tethering, size: 18),
                  onPressed: busy
                      ? null
                      : () => _address.text = AppConfig.apiBaseUrl,
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: busy ? null : _connect,
                icon: const Icon(Icons.bolt_outlined),
                label: Text(busy ? 'Connecting…' : 'Test & save'),
              ),
              if (busy)
                const Padding(
                  padding: EdgeInsets.only(top: 14),
                  child: LinearProgressIndicator(),
                ),
              if (connection.message case final message?)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      message,
                      style: TextStyle(
                        color: connection.success
                            ? AppTheme.lime
                            : Theme.of(context).colorScheme.error,
                        height: 1.6,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const StudioCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Go cable-free',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              SizedBox(height: 12),
              Text(
                '1. Start the backend on your laptop.\n2. Join the laptop hotspot on your phone.\n3. Enter its server address above.\n4. Test & save, then scan or upload.',
                style: TextStyle(color: AppTheme.muted, height: 1.9),
              ),
              SizedBox(height: 12),
              Text(
                'If Android warns that the hotspot has no Internet, choose Stay connected.',
                style: TextStyle(height: 1.6),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        StudioCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Intelligence & privacy',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              if (connection.health?.plannerProvider case final provider?)
                Text(
                  'Configured planner: $provider\n',
                  style: const TextStyle(color: AppTheme.lime),
                ),
              const Text(
                'Gemini / Groq credentials stay on the backend. Photos are processed in memory. Reports are saved on this device. Visible appearance cannot establish food safety.',
                style: TextStyle(color: AppTheme.muted, height: 1.7),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  @override
  void dispose() {
    _address.dispose();
    super.dispose();
  }
}
