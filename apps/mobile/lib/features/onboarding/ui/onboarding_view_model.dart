import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../app/app_session.dart';

part 'onboarding_view_model.freezed.dart';

@freezed
abstract class OnboardingState with _$OnboardingState {
  const OnboardingState._();

  const factory OnboardingState({
    @Default(0) int step,
    @Default(false) bool saving,
    String? error,
  }) = _OnboardingState;

  static const pageCount = 3;
  bool get lastPage => step == pageCount - 1;
}

final onboardingViewModelProvider =
    NotifierProvider.autoDispose<OnboardingViewModel, OnboardingState>(
      OnboardingViewModel.new,
    );

class OnboardingViewModel extends Notifier<OnboardingState> {
  @override
  OnboardingState build() => const OnboardingState();

  /// Moves to the next page; on the last page, saves that the welcome flow
  /// is complete.
  Future<void> next() async {
    if (!state.lastPage) {
      state = state.copyWith(step: state.step + 1);
      return;
    }
    state = state.copyWith(saving: true, error: null);
    try {
      await ref.read(appSessionProvider.notifier).finishWelcome();
    } on Exception {
      if (ref.mounted) {
        state = state.copyWith(
          error: 'Could not save your preference. Please retry.',
        );
      }
    } finally {
      if (ref.mounted) state = state.copyWith(saving: false);
    }
  }
}
