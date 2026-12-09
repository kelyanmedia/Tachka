import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/home_models.dart';
import '../providers/home_products_provider.dart';
import '../theme/home_layout.dart';
import 'home_loading_shimmer.dart';
import 'home_product_section.dart';

class HomeProductSections extends ConsumerWidget {
  const HomeProductSections({super.key});

  static const _sections = [
    (titleKey: 'home.best_sellers', filter: HomeProductSectionFilter.bestsellers),
    (
      titleKey: 'home.recommendations',
      filter: HomeProductSectionFilter.recommendations,
    ),
    (titleKey: 'home.new_arrivals', filter: HomeProductSectionFilter.newArrivals),
    (titleKey: 'home.limited_time', filter: HomeProductSectionFilter.onPromo),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feedAsync = ref.watch(homeFeedProvider);

    return feedAsync.when(
      skipLoadingOnReload: true,
      skipLoadingOnRefresh: true,
      loading: () => HomeLoadingShimmer.productSections(context),
      error: (_, _) => const SizedBox.shrink(),
      data: (_) {
        final children = <Widget>[];

        for (final section in _sections) {
          final products = ref.watch(homeProductSectionProvider(section.filter));
          final items = products.maybeWhen(
            data: (value) => value,
            orElse: () => const <HomeProductItem>[],
          );

          if (items.isEmpty) {
            continue;
          }

          if (children.isNotEmpty) {
            children.add(const SizedBox(height: HomeLayout.sectionSpacing));
          }

          children.add(
            HomeProductSection(
              titleKey: section.titleKey,
              products: items,
              filter: section.filter,
            ),
          );
        }

        if (children.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(children: children);
      },
    );
  }
}
