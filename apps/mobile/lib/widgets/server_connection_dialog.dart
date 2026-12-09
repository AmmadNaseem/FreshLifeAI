import 'package:flutter/material.dart';

import '../services/api_client.dart';

class ServerConnectionDialog extends StatefulWidget {
  final String currentUrl;
  final Future<String> Function(String) onApply;
  const ServerConnectionDialog({
    super.key,
    required this.currentUrl,
    required this.onApply,
  });
  @override
  State<ServerConnectionDialog> createState() => _ServerConnectionDialogState();
}

class _ServerConnectionDialogState extends State<ServerConnectionDialog> {
  late final _address = TextEditingController(text: widget.currentUrl);
  bool _busy = false;
  String? _error;

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final status = await widget.onApply(
        ApiClient.normalizeUrl(_address.text),
      );
      if (mounted) Navigator.pop(context, status);
    } on ApiFailure catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on Exception {
      if (mounted) {
        setState(
          () => _error = 'Connection settings could not be saved. Try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Server connection'),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Choose how this device reaches your FreshLife API.'),
          const SizedBox(height: 18),
          TextField(
            controller: _address,
            enabled: !_busy,
            autocorrect: false,
            keyboardType: TextInputType.url,
            decoration: const InputDecoration(
              labelText: 'API server address',
              hintText: 'http://192.168.1.7:8000',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              ActionChip(
                label: const Text('USB / localhost'),
                onPressed: _busy
                    ? null
                    : () => _address.text = 'http://127.0.0.1:8000',
              ),
              ActionChip(
                label: const Text('Android emulator'),
                onPressed: _busy
                    ? null
                    : () => _address.text = 'http://10.0.2.2:8000',
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'USB: connect the phone and run adb reverse tcp:8000 tcp:8000.\nWi-Fi: use your computer’s LAN address, not localhost.',
            style: TextStyle(fontSize: 12, height: 1.8),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 15),
              child: Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: _busy ? null : () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: _busy ? null : _save,
        child: Text(_busy ? 'Connecting…' : 'Test & save'),
      ),
    ],
  );
  @override
  void dispose() {
    _address.dispose();
    super.dispose();
  }
}
