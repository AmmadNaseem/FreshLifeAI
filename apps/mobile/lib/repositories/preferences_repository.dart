import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/config/app_config.dart';
import '../models/assessment.dart';
import '../services/api_client.dart';

class PreferencesRepository {
  Future<String> serverAddress() async {
    final prefs = await SharedPreferences.getInstance();
    var saved = prefs.getString('api-base-url');
    if (prefs.getBool('hotspot-default-migrated') != true) {
      if (saved == 'http://127.0.0.1:8000' || saved == 'http://10.0.2.2:8000') {
        saved = AppConfig.apiBaseUrl;
        await saveServer(saved);
      }
      await prefs.setBool('hotspot-default-migrated', true);
    }
    return saved ?? AppConfig.apiBaseUrl;
  }

  Future<void> saveServer(String address) async {
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setString('api-base-url', address)) {
      throw const ApiFailure(
        'Connection works, but the address could not be saved.',
      );
    }
  }

  Future<bool> onboardingComplete() async =>
      (await SharedPreferences.getInstance()).getBool('onboarding-complete') ??
      false;
  Future<void> finishOnboarding() async {
    if (!await (await SharedPreferences.getInstance()).setBool(
      'onboarding-complete',
      true,
    )) {
      throw const ApiFailure(
        'Your welcome preference could not be saved. Please retry.',
      );
    }
  }

  Future<List<Assessment>> history() async {
    final saved =
        (await SharedPreferences.getInstance()).getStringList('reports') ?? [];
    return saved
        .map((item) => Assessment(jsonDecode(item) as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveHistory(List<Assessment> reports) async {
    final saved = await (await SharedPreferences.getInstance()).setStringList(
      'reports',
      reports
          .take(AppConfig.historyLimit)
          .map((report) => jsonEncode(report.data))
          .toList(),
    );
    if (!saved) {
      throw const ApiFailure(
        'The report is ready, but history could not be saved.',
      );
    }
  }
}
