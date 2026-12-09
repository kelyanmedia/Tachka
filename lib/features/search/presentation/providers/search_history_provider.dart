import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/search_history_queries.dart';

const _searchHistoryKey = 'search_history';

final searchHistoryProvider =
    AsyncNotifierProvider<SearchHistoryNotifier, List<String>>(
  SearchHistoryNotifier.new,
);

class SearchHistoryNotifier extends AsyncNotifier<List<String>> {
  @override
  Future<List<String>> build() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_searchHistoryKey) ?? const [];
  }

  Future<void> add(String query) async {
    final current = state.value ?? const [];
    final next = SearchHistoryQueries.add(current, query);
    if (listEquals(current, next)) return;
    state = AsyncData(next);
    await _persist(next);
  }

  Future<void> remove(String query) async {
    final current = state.value ?? const [];
    final next = SearchHistoryQueries.remove(current, query);
    if (listEquals(current, next)) return;
    state = AsyncData(next);
    await _persist(next);
  }

  Future<void> clear() async {
    if ((state.value ?? const []).isEmpty) return;
    state = const AsyncData([]);
    await _persist(const []);
  }

  Future<void> _persist(List<String> queries) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_searchHistoryKey, queries);
  }
}
