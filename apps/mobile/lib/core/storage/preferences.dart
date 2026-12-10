import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Lazily resolves the platform key-value store, so repositories stay testable
/// with `SharedPreferences.setMockInitialValues`.
typedef PreferencesLoader = Future<SharedPreferences> Function();

final preferencesProvider = Provider<PreferencesLoader>(
  (ref) => SharedPreferences.getInstance,
);

/// Keys shared by the repositories that own each value.
abstract final class PreferenceKeys {
  static const serverAddress = 'api-base-url';
  static const hotspotMigrated = 'hotspot-default-migrated';
  static const onboardingComplete = 'onboarding-complete';
  static const reports = 'reports';
  static const clientConfig = 'client-config';
}
