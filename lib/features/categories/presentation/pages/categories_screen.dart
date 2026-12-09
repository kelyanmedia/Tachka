import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_palette.dart';
import '../../../../core/widgets/native_glass.dart';
import '../../../../core/widgets/page_loading_shimmer.dart';
import '../../data/models/app_category.dart';
import '../../../brands/data/models/app_brand.dart';
import '../../../brands/presentation/brand_catalog.dart';
import '../../../brands/presentation/providers/brands_provider.dart';
import '../../../home/presentation/models/home_models.dart';
import '../../../main/presentation/widgets/main_bottom_nav.dart';
import '../providers/categories_provider.dart';
import '../widgets/brand_grid_card.dart';
import '../widgets/categories_app_bar.dart';
import '../widgets/category_grid_card.dart';

class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key, this.showBackButton = true});

  final bool showBackButton;

  static const gridSpacing = 12.0;
  static const gridPadding = 16.0;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  var _showBrands = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final categoriesAsync = ref.watch(categoriesProvider);
    final brandsAsync = ref.watch(brandsProvider);

    final gridBottom = widget.showBackButton
        ? CategoriesScreen.gridPadding
        : MainBottomNav.overlayExtent(context);

    return Scaffold(
      backgroundColor: context.scaffoldFill,
      body: Column(
        children: [
          CategoriesAppBar(
            title: 'home.nav_catalog'.tr(),
            showBackButton: widget.showBackButton,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              CategoriesScreen.gridPadding,
              0,
              CategoriesScreen.gridPadding,
              12,
            ),
            child: GlassSegmentedControl(
              labels: ['home.categories'.tr(), 'home.brands'.tr()],
              selectedIndex: _showBrands ? 1 : 0,
              onChanged: (index) => setState(() => _showBrands = index == 1),
            ),
          ),
          Expanded(
            child: _showBrands
                ? _brandsBody(palette, brandsAsync, gridBottom)
                : _categoriesBody(
                    palette,
                    categoriesAsync,
                    brandsAsync.asData?.value ?? const <AppBrand>[],
                    gridBottom,
                  ),
          ),
        ],
      ),
    );
  }

  Widget _categoriesBody(
    AppPalette palette,
    AsyncValue<List<AppCategory>> categoriesAsync,
    List<AppBrand> brands,
    double gridBottom,
  ) {
    return categoriesAsync.when(
      skipLoadingOnReload: true,
      loading: () => PageLoadingShimmer.categoryGrid(
        padding: EdgeInsets.fromLTRB(
          CategoriesScreen.gridPadding,
          0,
          CategoriesScreen.gridPadding,
          gridBottom,
        ),
      ),
      error: (_, _) => Center(
        child: IconButton(
          onPressed: () => ref.invalidate(categoriesProvider),
          icon: Icon(Icons.refresh_rounded, color: palette.title),
        ),
      ),
      data: (categories) {
        final items = mapCategoriesToHomeItems(categories);
        final razliv = findRazlivBrand(brands);
        final showRazliv =
            razliv != null && !items.any(isRazlivCategoryItem);
        if (items.isEmpty && !showRazliv) {
          return _emptyLabel(palette, 'home.categories'.tr());
        }
        return _grid(
          itemCount: items.length + (showRazliv ? 1 : 0),
          gridBottom: gridBottom,
          itemBuilder: (context, index) {
            if (index < items.length) {
              return CategoryGridCard(category: items[index]);
            }
            final brand = razliv!;
            return CategoryGridCard(
              category: HomeCategoryItem(
                id: brand.routeId,
                labelKey: '',
                name: brand.name,
                imagePath: brand.logoUrl,
                isNetworkImage: brand.logoUrl.isNotEmpty,
              ),
              onTap: () => openBrandProducts(context, brand),
            );
          },
        );
      },
    );
  }

  Widget _brandsBody(
    AppPalette palette,
    AsyncValue<List<AppBrand>> brandsAsync,
    double gridBottom,
  ) {
    return brandsAsync.when(
      skipLoadingOnReload: true,
      loading: () => PageLoadingShimmer.categoryGrid(
        padding: EdgeInsets.fromLTRB(
          CategoriesScreen.gridPadding,
          0,
          CategoriesScreen.gridPadding,
          gridBottom,
        ),
      ),
      error: (_, _) => Center(
        child: IconButton(
          onPressed: () => ref.invalidate(brandsProvider),
          icon: Icon(Icons.refresh_rounded, color: palette.title),
        ),
      ),
      data: (brands) {
        final visible = brandsWithoutRazliv(brands);
        if (visible.isEmpty) {
          return _emptyLabel(palette, 'home.brands'.tr());
        }
        return _grid(
          itemCount: visible.length,
          gridBottom: gridBottom,
          itemBuilder: (context, index) {
            return BrandGridCard(brand: visible[index]);
          },
        );
      },
    );
  }

  Widget _emptyLabel(AppPalette palette, String label) {
    return Center(
      child: Text(
        label,
        textHeightBehavior: CategoriesScreen._textHeightBehavior,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: palette.backIcon,
        ),
      ),
    );
  }

  Widget _grid({
    required int itemCount,
    required double gridBottom,
    required Widget Function(BuildContext context, int index) itemBuilder,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cellWidth =
            (constraints.maxWidth -
                CategoriesScreen.gridPadding * 2 -
                CategoriesScreen.gridSpacing * 2) /
            3;
        return GridView.builder(
          addAutomaticKeepAlives: false,
          cacheExtent: 280,
          physics: const ClampingScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            CategoriesScreen.gridPadding,
            0,
            CategoriesScreen.gridPadding,
            gridBottom,
          ),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: CategoriesScreen.gridSpacing,
            mainAxisSpacing: CategoriesScreen.gridSpacing,
            childAspectRatio: CategoryGridCard.catalogAspectRatio(cellWidth),
          ),
          itemCount: itemCount,
          itemBuilder: itemBuilder,
        );
      },
    );
  }
}
