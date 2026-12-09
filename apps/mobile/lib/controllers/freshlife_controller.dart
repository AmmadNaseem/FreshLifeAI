import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../core/config/app_config.dart';
import '../models/assessment.dart';
import '../repositories/preferences_repository.dart';
import '../services/api_client.dart';

class FreshLifeController extends ChangeNotifier {
  final ApiClient api;
  final PreferencesRepository preferences;
  final ApiClient Function(String) _connectionClientFactory;
  final List<Assessment> reports = [];
  bool ready = false;
  bool welcomeComplete = false;
  String? warning;
  String connectionStatus = 'Connection not tested';
  Map<String, dynamic>? serverHealth;
  bool _disposed = false;
  FreshLifeController({
    ApiClient? api,
    PreferencesRepository? preferences,
    ApiClient Function(String)? connectionClientFactory,
  }) : api = api ?? ApiClient(),
       _connectionClientFactory =
           connectionClientFactory ??
           ((address) => ApiClient(
             baseUrl: address,
             timeout: AppConfig.connectionTimeout,
           )),
       preferences = preferences ?? PreferencesRepository();

  void _changed() {
    if (!_disposed) notifyListeners();
  }

  Future<void> initialize() async {
    try {
      api.setBaseUrl(await preferences.serverAddress());
      welcomeComplete =
          !AppConfig.onboardingEnabled ||
          await preferences.onboardingComplete();
      reports.addAll(await preferences.history());
    } on Exception {
      warning =
          'Some saved preferences could not be loaded. Review Settings before scanning.';
    } finally {
      ready = true;
      _changed();
    }
  }

  Future<void> finishWelcome() async {
    await preferences.finishOnboarding();
    welcomeComplete = true;
    _changed();
  }

  Future<String> connect(String address) async {
    final normalized = ApiClient.normalizeUrl(address);
    final probe = _connectionClientFactory(normalized);
    try {
      final health = await probe.health();
      await preferences.saveServer(normalized);
      api.setBaseUrl(normalized);
      serverHealth = health;
      connectionStatus = health['model_ready'] == true
          ? 'Connected · model ready'
          : 'Connected · model unavailable';
      _changed();
      return connectionStatus;
    } finally {
      probe.close();
    }
  }

  Future<void> remember(List<Assessment> values) async {
    reports.insertAll(0, values);
    if (reports.length > AppConfig.historyLimit) {
      reports.removeRange(AppConfig.historyLimit, reports.length);
    }
    try {
      await preferences.saveHistory(reports);
    } on ApiFailure catch (error) {
      warning = error.message;
    } on PlatformException {
      warning = 'Report ready; local history is unavailable.';
    }
    _changed();
  }

  Future<void> clearHistory() async {
    await preferences.saveHistory([]);
    reports.clear();
    _changed();
  }

  @override
  void dispose() {
    _disposed = true;
    api.close();
    super.dispose();
  }
}
