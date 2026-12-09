import 'package:carpro_uz/features/blog/data/models/blog_category.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('BlogCategoryItem.listFromResponse returns empty list for missing data', () {
    expect(BlogCategoryItem.listFromResponse({}), isEmpty);
    expect(BlogCategoryItem.listFromResponse({'data': null}), isEmpty);
  });
}
