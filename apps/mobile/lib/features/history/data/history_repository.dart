import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/client_config_repository.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/preferences.dart';
import '../../assessment/domain/assessment.dart';

final historyRepositoryProvider = Provider<HistoryRepository>((ref) {
  final repository = HistoryRepository(
    ref.watch(preferencesProvider),
    () => ref.read(clientConfigProvider).historyLimit,
  );
  ref.onDispose(repository.dispose);
  return repository;
});

/// Source of truth for the reports saved on this device, newest first.
class HistoryRepository {
  HistoryRepository(this._preferences, this._limit);
  final PreferencesLoader _preferences;

  /// How many reports to keep; read on each save so runtime changes apply.
  final int Function() _limit;
  final _changes = StreamController<List<Assessment>>.broadcast();
  List<Assessment> _reports = const [];

  List<Assessment> get reports => _reports;

  /// Emits the current reports, then every change.
  Stream<List<Assessment>> watch() async* {
    yield _reports;
    yield* _changes.stream;
  }

  Future<void> load() async {
    final saved =
        (await _preferences()).getStringList(PreferenceKeys.reports) ?? [];
    _publish([for (final item in saved) ?_decode(item)]);
  }

  /// Adds [values] to the top of the history and saves it.
  ///
  /// The reports stay visible for this session even when saving fails; the
  /// returned message then explains what happened.
  Future<String?> remember(List<Assessment> values) async {
    _publish([...values, ..._reports].take(_limit()).toList());
    try {
      await _persist(_reports);
      return null;
    } on ApiFailure catch (error) {
      return error.message;
    } on PlatformException {
      return 'Report ready; local history is unavailable.';
    }
  }

  Future<void> clear() async {
    await _persist(const []);
    _publish(const []);
  }

  Future<void> _persist(List<Assessment> reports) async {
    final saved = await (await _preferences()).setStringList(
      PreferenceKeys.reports,
      reports.map((report) => jsonEncode(report.toJson())).toList(),
    );
    if (!saved) {
      throw const ApiFailure(
        'The report is ready, but history could not be saved.',
      );
    }
  }

  static Assessment? _decode(String item) {
    try {
      return Assessment.fromJson(jsonDecode(item) as Map<String, dynamic>);
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }

  void _publish(List<Assessment> reports) {
    _reports = List.unmodifiable(reports);
    if (!_changes.isClosed) _changes.add(_reports);
  }

  void dispose() => _changes.close();
}

/// The saved reports, kept in sync with [HistoryRepository].
final historyProvider = StreamProvider<List<Assessment>>(
  (ref) => ref.watch(historyRepositoryProvider).watch(),
);
