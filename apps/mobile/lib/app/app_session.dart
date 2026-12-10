import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../core/config/client_config_repository.dart';
import '../features/connection/data/server_repository.dart';
import '../features/history/data/history_repository.dart';
import '../features/onboarding/data/onboarding_repository.dart';

part 'app_session.freezed.dart';

@freezed
abstract class AppSession with _$AppSession {
  const factory AppSession({
    @Default(false) bool ready,
    @Default(false) bool welcomeComplete,

    /// A non-blocking notice, such as saved data that could not be loaded.
    String? warning,
  }) = _AppSession;
}

final appSessionProvider = NotifierProvider<AppSessionViewModel, AppSession>(
  AppSessionViewModel.new,
);

/// App start-up and the state that decides which top-level screen shows:
/// splash, welcome flow or workspace.
class AppSessionViewModel extends Notifier<AppSession> {
  Future<void>? _initializing;

  @override
  AppSession build() {
    Future.microtask(initialize);
    return const AppSession();
  }

  /// Restores the server address, welcome flag and saved history. Safe to
  /// call more than once.
  Future<void> initialize() => _initializing ??= _initialize();

  Future<void> _initialize() async {
    var welcomeComplete = false;
    String? warning;
    try {
      await ref.read(serverRepositoryProvider).restore();
      final config = ref.read(clientConfigProvider.notifier);
      await config.restore();
      // Newer server settings apply as soon as they arrive; start-up does not
      // wait for the network.
      unawaited(config.refresh());
      welcomeComplete =
          !ref.read(clientConfigProvider).onboardingEnabled ||
          await ref.read(onboardingRepositoryProvider).isComplete();
      await ref.read(historyRepositoryProvider).load();
    } on Exception {
      warning = 'Some saved preferences could not be loaded. Review Settings before scanning.';
    }
    if (!ref.mounted) return;
    state = state.copyWith(
      ready: true,
      welcomeComplete: welcomeComplete,
      warning: warning ?? state.warning,
    );
  }

  Future<void> finishWelcome() async {
    await ref.read(onboardingRepositoryProvider).complete();
    if (ref.mounted) state = state.copyWith(welcomeComplete: true);
  }

  void warn(String message) => state = state.copyWith(warning: message);
}
