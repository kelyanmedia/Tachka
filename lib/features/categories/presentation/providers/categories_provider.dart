import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_provider.dart';
import '../../../home/presentation/models/home_models.dart';
import '../../data/categories_api.dart';
import '../../data/categories_repository.dart';
import '../../data/models/app_category.dart';
import '../category_local_images.dart';

final categoriesApiProvider = Provider<CategoriesApi>((ref) {
  return CategoriesApi(ref.watch(dioProvider));
});

final categoriesRepositoryProvider = Provider<CategoriesRepository>((ref) {
  return CategoriesRepository(ref.watch(categoriesApiProvider));
});

final categoriesProvider = FutureProvider<List<AppCategory>>((ref) async {
  return ref.read(categoriesRepositoryProvider).fetchCategories();
});

final homeCategoriesProvider = Provider<AsyncValue<List<HomeCategoryItem>>>((ref) {
  return ref.watch(categoriesProvider).whenData(homePageCategories);
});

List<HomeCategoryItem> mapCategoriesToHomeItems(List<AppCategory> categories) {
  return AppCategory.flatten(categories).map(_toHomeCategoryItem).toList();
}

List<HomeCategoryItem> homePageCategories(List<AppCategory> categories) {
  return AppCategory.flatten(categories).map(_toHomeCategoryItem).toList();
}

HomeCategoryItem? findCategoryByRouteId(
  String routeId,
  List<AppCategory> categories,
) {
  final category = findAppCategoryByRouteId(routeId, categories);
  return category == null ? null : _toHomeCategoryItem(category);
}

AppCategory? findAppCategoryByRouteId(
  String routeId,
  List<AppCategory> categories,
) {
  for (final category in AppCategory.flatten(categories)) {
    if (category.routeId == routeId || '${category.id}' == routeId) {
      return category;
    }
  }

  return null;
}

HomeCategoryItem _toHomeCategoryItem(AppCategory category) {
  if (category.imageUrl.isNotEmpty) {
    return HomeCategoryItem(
      id: category.routeId,
      labelKey: '',
      titleText: category.name,
      imagePath: category.imageUrl,
      isNetworkImage: true,
    );
  }

  final localImage = localCategoryImageFor(
    slug: category.slug,
    name: category.name,
    description: category.description,
  );

  return HomeCategoryItem(
    id: category.routeId,
    labelKey: '',
    titleText: category.name,
    imagePath: localImage ?? '',
  );
}
