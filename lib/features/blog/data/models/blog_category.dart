class BlogCategoryItem {
  const BlogCategoryItem({
    required this.slug,
    required this.label,
  });

  final String slug;
  final String label;

  factory BlogCategoryItem.fromJson(Map<String, dynamic> json) {
    return BlogCategoryItem(
      slug: json['slug'] as String? ?? '',
      label: json['label'] as String? ?? '',
    );
  }

  static List<BlogCategoryItem> listFromResponse(Map<String, dynamic> json) {
    final data = json['data'];
    if (data is! List) return const [];

    return data
        .whereType<Map<String, dynamic>>()
        .map(BlogCategoryItem.fromJson)
        .where((item) => item.slug.isNotEmpty)
        .toList();
  }
}
