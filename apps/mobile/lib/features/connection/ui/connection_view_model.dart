import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../app/app_session.dart';
import '../../../core/config/client_config_repository.dart';
import '../../../core/network/api_client.dart';
import '../data/server_repository.dart';
import '../domain/server_health.dart';

part 'connection_view_model.freezed.dart';

@freezed
abstract class ServerConnectionState with _$ServerConnectionState {
  const factory ServerConnectionState({
    required String address,
    @Default('Connection not tested') String status,
    ServerHealth? health,
    @Default(false) bool busy,

    /// Result of the last "Test & save", shown under the button.
    String? message,
    @Default(false) bool success,
  }) = _ServerConnectionState;
}

final connectionViewModelProvider =
    NotifierProvider<ConnectionViewModel, ServerConnectionState>(
      ConnectionViewModel.new,
    );

class ConnectionViewModel extends Notifier<ServerConnectionState> {
  @override
  ServerConnectionState build() {
    // The saved address is restored during start-up.
    ref.watch(appSessionProvider.select((session) => session.ready));
    return ServerConnectionState(
      address: ref.read(serverRepositoryProvider).address,
    );
  }

  Future<void> connect(String address) async {
    state = state.copyWith(busy: true, message: null, success: false);
    try {
      final health = await ref.read(serverRepositoryProvider).connect(address);
      if (!ref.mounted) return;
      // Pick up this server's app settings; the current ones stay otherwise.
      await ref.read(clientConfigProvider.notifier).refresh();
      if (!ref.mounted) return;
      final status = health.modelReady
          ? 'Connected · model ready'
          : 'Connected · model unavailable';
      state = state.copyWith(
        address: ref.read(serverRepositoryProvider).address,
        status: status,
        health: health,
        message: status,
        success: true,
      );
    } on ApiFailure catch (error) {
      if (ref.mounted) state = state.copyWith(message: error.message);
    } on Exception {
      if (ref.mounted) {
        state = state.copyWith(
          message: 'The connection could not be saved. Please retry.',
        );
      }
    } finally {
      if (ref.mounted) state = state.copyWith(busy: false);
    }
  }
}
