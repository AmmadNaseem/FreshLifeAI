import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/assessment.dart';
import '../services/api_client.dart';
import 'live_camera_screen.dart';
import '../widgets/scan_overlay.dart';
import '../widgets/server_connection_dialog.dart';

class ProduceScreen extends StatefulWidget {
  final ApiClient? api;
  const ProduceScreen({super.key, this.api});

  @override
  State<ProduceScreen> createState() => _ProduceScreenState();
}

class _ProduceScreenState extends State<ProduceScreen> {
  late final ApiClient _api;
  final _picker = ImagePicker();
  final List<XFile?> _images = [null, null];
  final List<Uint8List?> _previews = [null, null];
  final List<Assessment> _history = [];
  Assessment? _result;
  Map<String, dynamic>? _comparison;
  String? _error;
  bool _busy = false;
  int _page = 0;
  late final Future<void> _settingsReady;
  final _resultKey = GlobalKey();
  String _connectionStatus = 'Choose Connect to test the server.';

  @override
  void initState() {
    super.initState();
    _api = widget.api ?? ApiClient();
    _settingsReady = _loadConnection();
    _loadHistory();
    _recoverImage();
  }

  Future<void> _loadConnection() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString('api-base-url');
      if (saved != null) _api.setBaseUrl(saved);
      if (mounted) setState(() {});
    } on ApiFailure catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on PlatformException {
      if (mounted) {
        setState(
          () => _error =
              'Server settings could not be loaded. Using the default connection.',
        );
      }
    }
  }

  Future<void> _configureServer() async {
    await _settingsReady;
    if (!mounted) return;
    final status = await showDialog<String>(
      context: context,
      builder: (context) => ServerConnectionDialog(
        currentUrl: _api.baseUrl,
        onApply: (address) async {
          final probe = ApiClient(
            baseUrl: address,
            timeout: const Duration(seconds: 10),
          );
          try {
            final health = await probe.health();
            final prefs = await SharedPreferences.getInstance();
            final saved = await prefs.setString('api-base-url', address);
            if (!saved) {
              throw const ApiFailure(
                'Connection works, but settings could not be saved.',
              );
            }
            _api.setBaseUrl(address);
            return health['model_ready'] == true
                ? 'Connected — classifier ready.'
                : 'Connected — classifier not installed on the server.';
          } finally {
            probe.close();
          }
        },
      ),
    );
    if (mounted && status != null) {
      setState(() {
        _connectionStatus = status;
        _error = null;
      });
    }
  }

  void _showReport() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _resultKey.currentContext;
      if (mounted && target != null) {
        Scrollable.ensureVisible(
          target,
          duration: const Duration(milliseconds: 250),
        );
      }
    });
  }

  Future<void> _loadHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getStringList('reports') ?? [];
      final reports = saved
          .map((item) => Assessment(jsonDecode(item) as Map<String, dynamic>))
          .toList();
      if (mounted) setState(() => _history.addAll(reports));
    } on FormatException {
      if (mounted) setState(() => _error = 'Saved history could not be read.');
    } on PlatformException {
      if (mounted) {
        setState(() => _error = 'Local history is unavailable on this device.');
      }
    }
  }

  Future<void> _recoverImage() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      final response = await _picker.retrieveLostData();
      if (response.files?.isNotEmpty ?? false) {
        await _setImage(response.files!.first, 0);
      }
    } on PlatformException {
      if (mounted) {
        setState(
          () => _error =
              'Camera recovery failed. Please choose your photo again.',
        );
      }
    }
  }

  Future<void> _setImage(XFile image, int index) async {
    final bytes = await image.readAsBytes();
    if (!mounted) return;
    if (bytes.isEmpty || bytes.length > 10 * 1024 * 1024) {
      setState(() => _error = 'Choose a nonempty image under 10 MB.');
      return;
    }
    setState(() {
      _images[index] = image;
      _previews[index] = bytes;
      _result = null;
      _comparison = null;
      _error = null;
    });
    if (_page == 0) await _analyze();
  }

  Future<void> _pick(ImageSource source, int index) async {
    try {
      if (!mounted) return;
      XFile? image;
      if (source == ImageSource.camera) {
        image = await Navigator.of(context).push<XFile>(
          MaterialPageRoute(builder: (context) => const LiveCameraScreen()),
        );
      } else {
        image = await _picker.pickImage(
          source: ImageSource.gallery,
          maxWidth: 2500,
          imageQuality: 92,
        );
      }
      if (!mounted) return;
      if (image != null) await _setImage(image, index);
    } on PlatformException {
      if (mounted) {
        setState(
          () => _error =
              'Camera or photo access is unavailable. Check device permissions.',
        );
      }
    } on Exception {
      if (mounted) {
        setState(
          () => _error =
              'The photo could not be read. Please choose another image.',
        );
      }
    }
  }

  Future<void> _saveReports(List<Assessment> reports) async {
    _history.insertAll(0, reports);
    if (_history.length > 30) _history.removeRange(30, _history.length);
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = await prefs.setStringList(
        'reports',
        _history.map((report) => jsonEncode(report.data)).toList(),
      );
      if (!saved && mounted) {
        setState(
          () => _error =
              'Analysis completed, but local history could not be saved.',
        );
      }
    } on PlatformException {
      if (mounted) {
        setState(
          () =>
              _error = 'Analysis completed, but local history is unavailable.',
        );
      }
    }
  }

  Future<void> _analyze() async {
    final first = _images[0];
    final second = _images[1];
    if (first == null || _busy || (_page == 1 && second == null)) return;
    final comparing = _page == 1;
    setState(() {
      _busy = true;
      _error = null;
      _result = null;
      _comparison = null;
    });
    try {
      await _settingsReady;
      if (comparing && second != null) {
        final comparison = await _api.compare(first, second);
        if (!mounted) return;
        setState(() => _comparison = comparison);
        await _saveReports([
          Assessment(comparison['first'] as Map<String, dynamic>),
          Assessment(comparison['second'] as Map<String, dynamic>),
        ]);
      } else {
        final result = await _api.assess(first);
        if (!mounted) return;
        setState(() => _result = result);
        await _saveReports([result]);
      }
    } on ApiFailure catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on FormatException {
      if (mounted) {
        setState(
          () => _error =
              'The result could not be read. Check the API server version.',
        );
      }
    } on Exception {
      if (mounted) {
        setState(
          () => _error =
              'The photo could not be processed. Try another image or check Server connection.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        if (_result != null || _comparison != null) _showReport();
      }
    }
  }

  Future<void> _clearHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('reports');
      if (mounted) setState(_history.clear);
    } on PlatformException {
      if (mounted) {
        setState(
          () => _error = 'History could not be cleared. Please try again.',
        );
      }
    }
  }

  Widget _imagePicker(int index) => Card(
    child: Padding(
      padding: const EdgeInsets.all(22),
      child: Column(
        children: [
          if (_previews[index] case final bytes?)
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                height: 240,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.memory(
                      bytes,
                      fit: BoxFit.cover,
                      semanticLabel: 'Selected produce',
                    ),
                    if (_busy) const ScanOverlay(label: 'ANALYZING PHOTO'),
                  ],
                ),
              ),
            )
          else
            const Padding(
              padding: EdgeInsets.all(28),
              child: Icon(
                Icons.add_photo_alternate_outlined,
                size: 68,
                color: Color(0xff709052),
              ),
            ),
          const SizedBox(height: 16),
          Text(
            _page == 1
                ? 'Item ${index == 0 ? 'A' : 'B'}'
                : 'A photo is all it takes',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            _page == 0
                ? 'Choose a photo or capture one to analyze automatically.'
                : 'Choose two photos, then tap Compare produce.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              FilledButton.icon(
                onPressed: _busy
                    ? null
                    : () => _pick(ImageSource.camera, index),
                icon: const Icon(Icons.camera_alt_outlined),
                label: const Text('Camera'),
              ),
              OutlinedButton.icon(
                onPressed: _busy
                    ? null
                    : () => _pick(ImageSource.gallery, index),
                icon: const Icon(Icons.photo_outlined),
                label: const Text('Gallery'),
              ),
            ],
          ),
        ],
      ),
    ),
  );

  Widget _report(Assessment report) => Card(
    child: Padding(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.eco_outlined),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  report.produce,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Chip(label: Text(report.status.replaceAll('_', ' '))),
          if (report.status != 'verified')
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Text(
                report.notes.isNotEmpty
                    ? report.notes.first
                    : 'A reliable assessment is not available. Please try a clearer image.',
              ),
            ),
          if (report.prediction != null) ...[
            Text(
              '${report.freshness} · ${(report.confidence * 100).toStringAsFixed(1)}% model confidence',
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: report.confidence,
              borderRadius: BorderRadius.circular(8),
            ),
          ],
          if (report.storage case final storage?) ...[
            const SizedBox(height: 20),
            const Text(
              'Store smarter',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(storage),
          ],
          const SizedBox(height: 16),
          ExpansionTile(
            title: const Text('Analysis steps & limitations'),
            tilePadding: EdgeInsets.zero,
            children: [
              Text(report.stages.join(' → ')),
              ...report.notes.map(
                (note) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Text(note),
                ),
              ),
            ],
          ),
          TextButton.icon(
            onPressed: () async {
              await Clipboard.setData(
                ClipboardData(
                  text: const JsonEncoder.withIndent('  ').convert(report.data),
                ),
              );
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Report JSON copied.')),
                );
              }
            },
            icon: const Icon(Icons.copy_outlined),
            label: const Text('Copy report JSON'),
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      actions: [
        IconButton(
          onPressed: _busy ? null : _configureServer,
          tooltip: 'Server connection',
          icon: const Icon(Icons.settings_ethernet),
        ),
      ],
      title: const Row(
        children: [
          Icon(Icons.eco, color: Color(0xff4c7c38)),
          SizedBox(width: 8),
          Text('FreshLife AI', style: TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    ),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 650),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                _page == 2
                    ? 'Your fresh perspective, saved.'
                    : _page == 1
                    ? 'Choose the fresher one.'
                    : 'Fresh food. Less guesswork.',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: const Color(0xff21563f),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                _page == 2
                    ? 'Reports are stored only on this device.'
                    : 'Understand visible quality. Make more of your produce.',
              ),
              const SizedBox(height: 15),
              Card(
                child: ListTile(
                  dense: true,
                  leading: const Icon(Icons.dns_outlined),
                  title: Text(
                    _api.baseUrl,
                    style: const TextStyle(fontSize: 12),
                  ),
                  subtitle: Text(
                    _connectionStatus,
                    style: const TextStyle(fontSize: 10),
                  ),
                  trailing: TextButton(
                    onPressed: _busy ? null : _configureServer,
                    child: const Text('Connect'),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (_error case final message?)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(
                    message,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              if (_page == 2) ...[
                if (_history.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(40),
                    child: Text('Your first assessment is a fresh start.'),
                  ),
                ..._history.map(
                  (report) => Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _report(report),
                  ),
                ),
                if (_history.isNotEmpty)
                  TextButton(
                    onPressed: _clearHistory,
                    child: const Text('Clear local history'),
                  ),
              ] else ...[
                _imagePicker(0),
                if (_page == 1) ...[
                  const SizedBox(height: 16),
                  _imagePicker(1),
                ],
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed:
                      _busy ||
                          _images[0] == null ||
                          (_page == 1 && _images[1] == null)
                      ? null
                      : _analyze,
                  icon: const Icon(Icons.auto_awesome_outlined),
                  label: Text(
                    _busy
                        ? 'Analyzing…'
                        : _page == 1
                        ? 'Compare produce'
                        : 'Analyze produce',
                  ),
                ),
                if (_busy)
                  const Padding(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      children: [
                        LinearProgressIndicator(),
                        SizedBox(height: 12),
                        Text(
                          'Checking quality, selecting tools and verifying predictions…',
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 22),
                if (_page == 0 && _result != null)
                  KeyedSubtree(key: _resultKey, child: _report(_result!)),
                if (_page == 1 && _comparison != null) ...[
                  Text(
                    'Comparison: ${_comparison!['preferred']}',
                    key: _resultKey,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  Text(_comparison!['reason'] as String),
                  const SizedBox(height: 16),
                  _report(
                    Assessment(_comparison!['first'] as Map<String, dynamic>),
                  ),
                  const SizedBox(height: 16),
                  _report(
                    Assessment(_comparison!['second'] as Map<String, dynamic>),
                  ),
                ],
                const SizedBox(height: 22),
                const Text(
                  'Supported: banana, bitter melon, cucumber, eggplant, orange, papaya, pineapple and tomato.',
                  style: TextStyle(color: Color(0xff6c7a60)),
                ),
              ],
              const SizedBox(height: 28),
              const Text(
                'Visible quality assessment, not a food safety guarantee. Photos are processed in memory and not retained by the API.',
                style: TextStyle(fontSize: 12, color: Color(0xff7e8974)),
              ),
            ],
          ),
        ),
      ),
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: _page,
      onDestinationSelected: _busy
          ? null
          : (page) => setState(() {
              _page = page;
              _error = null;
            }),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.center_focus_strong_outlined),
          label: 'Analyze',
        ),
        NavigationDestination(
          icon: Icon(Icons.balance_outlined),
          label: 'Compare',
        ),
        NavigationDestination(icon: Icon(Icons.history), label: 'History'),
      ],
    ),
  );

  @override
  void dispose() {
    _api.close();
    super.dispose();
  }
}
