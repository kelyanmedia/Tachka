abstract final class SearchHistoryQueries {
  static const maxItems = 12;
  static const minQueryLength = 2;

  static List<String> add(List<String> current, String query) {
    final trimmed = query.trim();
    if (trimmed.length < minQueryLength) return current;

    final next = [
      trimmed,
      for (final item in current)
        if (item.toLowerCase() != trimmed.toLowerCase()) item,
    ];

    if (next.length <= maxItems) return next;
    return next.sublist(0, maxItems);
  }

  static List<String> remove(List<String> current, String query) {
    final target = query.trim().toLowerCase();
    if (target.isEmpty) return current;
    return [
      for (final item in current)
        if (item.toLowerCase() != target) item,
    ];
  }
}
