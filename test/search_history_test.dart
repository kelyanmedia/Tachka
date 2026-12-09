import 'package:carpro_uz/features/search/data/search_history_queries.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('add puts the latest query first and drops duplicates', () {
    final first = SearchHistoryQueries.add(const [], 'Glade');
    final second = SearchHistoryQueries.add(first, 'PPF');
    final again = SearchHistoryQueries.add(second, 'glade');

    expect(again, ['glade', 'PPF']);
  });

  test('add ignores short queries', () {
    expect(SearchHistoryQueries.add(const ['PPF'], 'a'), ['PPF']);
    expect(SearchHistoryQueries.add(const ['PPF'], '  '), ['PPF']);
  });

  test('add caps the list', () {
    var queries = <String>[];
    for (var i = 0; i < 20; i++) {
      queries = SearchHistoryQueries.add(queries, 'query $i');
    }
    expect(queries.length, SearchHistoryQueries.maxItems);
    expect(queries.first, 'query 19');
    expect(queries.contains('query 0'), isFalse);
  });

  test('remove drops a query case-insensitively', () {
    expect(
      SearchHistoryQueries.remove(const ['Glade', 'PPF'], 'glade'),
      ['PPF'],
    );
  });
}
