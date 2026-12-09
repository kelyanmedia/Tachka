import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/route_names.dart';
import '../../home/presentation/models/home_models.dart';
import '../data/models/app_brand.dart';

/// Brand that should be shown as a catalog category, not as a brand.
bool isRazlivLabel(String value) {
  final normalized = value.trim().toLowerCase().replaceAll('ё', 'е');
  return normalized == 'разлив' || normalized == 'razliv';
}

bool isRazlivBrand(AppBrand brand) {
  return isRazlivLabel(brand.name) || isRazlivLabel(brand.slug);
}

bool isRazlivCategoryItem(HomeCategoryItem item) {
  if (isRazlivLabel(item.id) || isRazlivLabel(item.name ?? '')) {
    return true;
  }

  final title = item.titleText;
  if (title == null || title.isEmpty) {
    return false;
  }

  return isRazlivLabel(title.resolve());
}

AppBrand? findRazlivBrand(Iterable<AppBrand> brands) {
  for (final brand in brands) {
    if (isRazlivBrand(brand)) return brand;
  }
  return null;
}

List<AppBrand> brandsWithoutRazliv(List<AppBrand> brands) {
  return brands.where((brand) => !isRazlivBrand(brand)).toList(growable: false);
}

void openBrandProducts(BuildContext context, AppBrand brand) {
  final title = brand.name.trim();
  context.push(
    RouteNames.brandPath(brand.routeId),
    extra: title.isEmpty ? null : title,
  );
}
