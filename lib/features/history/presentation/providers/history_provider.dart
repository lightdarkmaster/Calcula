import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../database/app_database.dart';
import '../../../../shared/models/calculation_entry.dart';

class HistoryState {
  final List<CalculationEntry> entries;
  final bool isLoading;
  final String query;
  final String modeFilter; // all | standard | scientific
  final bool newestFirst;

  const HistoryState({
    this.entries = const [],
    this.isLoading = false,
    this.query = '',
    this.modeFilter = 'all',
    this.newestFirst = true,
  });

  HistoryState copyWith({
    List<CalculationEntry>? entries,
    bool? isLoading,
    String? query,
    String? modeFilter,
    bool? newestFirst,
  }) {
    return HistoryState(
      entries: entries ?? this.entries,
      isLoading: isLoading ?? this.isLoading,
      query: query ?? this.query,
      modeFilter: modeFilter ?? this.modeFilter,
      newestFirst: newestFirst ?? this.newestFirst,
    );
  }
}

final historyProvider = NotifierProvider<HistoryNotifier, HistoryState>(
  HistoryNotifier.new,
);

class HistoryNotifier extends Notifier<HistoryState> {
  @override
  HistoryState build() {
    // lazy; screen will trigger load
    return const HistoryState();
  }

  Future<void> load() async {
    state = state.copyWith(isLoading: true);
    try {
      final entries = await AppDatabase.instance.getHistory(
        mode: state.modeFilter,
        query: state.query,
        newestFirst: state.newestFirst,
      );
      state = state.copyWith(entries: entries, isLoading: false);
    } catch (_) {
      state = state.copyWith(isLoading: false, entries: []);
    }
  }

  Future<void> setQuery(String query) async {
    state = state.copyWith(query: query);
    await load();
  }

  Future<void> setModeFilter(String mode) async {
    state = state.copyWith(modeFilter: mode);
    await load();
  }

  Future<void> toggleSort() async {
    state = state.copyWith(newestFirst: !state.newestFirst);
    await load();
  }

  Future<void> deleteEntry(int id) async {
    await AppDatabase.instance.deleteHistory(id);
    await load();
  }

  Future<void> clearAll() async {
    await AppDatabase.instance.clearHistory();
    await load();
  }
}
