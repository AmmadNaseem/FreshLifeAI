import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/storage/preferences.dart';

final onboardingRepositoryProvider = Provider<OnboardingRepository>(
  (ref) => OnboardingRepository(ref.watch(preferencesProvider)),
);

class OnboardingRepository {
  OnboardingRepository(this._preferences);
  final PreferencesLoader _preferences;

  Future<bool> isComplete() async =>
      (await _preferences()).getBool(PreferenceKeys.onboardingComplete) ??
      false;

  Future<void> complete() async {
    if (!await (await _preferences()).setBool(
      PreferenceKeys.onboardingComplete,
      true,
    )) {
      throw const ApiFailure(
        'Your welcome preference could not be saved. Please retry.',
      );
    }
  }
}
