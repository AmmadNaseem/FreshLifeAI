/// Public build configuration, exported from the backend .env allowlist.
/// Credentials must never be added to this file or the Flutter build environment.
abstract final class AppConfig {
  static const appName = String.fromEnvironment(
    'APP_NAME',
    defaultValue: 'FreshLife AI',
  );
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://192.168.137.1:8000',
  );
  static const requestTimeout = Duration(
    seconds: int.fromEnvironment('REQUEST_TIMEOUT_SECONDS', defaultValue: 90),
  );
  static const connectionTimeout = Duration(
    seconds: int.fromEnvironment(
      'CONNECTION_TIMEOUT_SECONDS',
      defaultValue: 10,
    ),
  );
  static const maxUploadBytes = int.fromEnvironment(
    'MAX_UPLOAD_BYTES',
    defaultValue: 10485760,
  );
  static const photoMaxWidth = int.fromEnvironment(
    'PHOTO_MAX_WIDTH',
    defaultValue: 2500,
  );
  static const photoQuality = int.fromEnvironment(
    'PHOTO_QUALITY',
    defaultValue: 92,
  );
  static const historyLimit = int.fromEnvironment(
    'HISTORY_LIMIT',
    defaultValue: 30,
  );
  static const onboardingEnabled = bool.fromEnvironment(
    'ONBOARDING_ENABLED',
    defaultValue: true,
  );
  static const scanDuration = Duration(
    milliseconds: int.fromEnvironment('SCAN_DURATION_MS', defaultValue: 3000),
  );
}
