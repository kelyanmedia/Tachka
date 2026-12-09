import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/widgets/page_loading_shimmer.dart';
import '../../../../core/widgets/product_grid_layout.dart';
import '../../../main/presentation/widgets/main_bottom_nav.dart';
import '../../../brands/presentation/providers/brands_provider.dart';
import '../../../home/presentation/models/home_models.dart';
import '../../../home/presentation/providers/home_products_provider.dart';
import '../../../home/presentation/widgets/home_product_card.dart';
import '../../../products/data/models/products_page_result.dart';
import '../../../products/presentation/mappers/product_mapper.dart';
import '../../../products/presentation/providers/category_products_provider.dart';
import '../../../products/presentation/providers/catalog_filters_provider.dart';
import '../../../products/presentation/utils/volume_product_filter.dart';
import '../../data/models/app_category.dart';
import '../extensions/category_display.dart';
import '../models/category_filter_state.dart';
import '../providers/categories_provider.dart';
import '../widgets/category_carousel_card.dart';
import '../widgets/active_filter_chips.dart';
import '../widgets/category_detail_collapsing_header.dart';
import '../widgets/category_detail_search_bar.dart';

class CategoryDetailScreen extends ConsumerStatefulWidget {
  const CategoryDetailScreen({
    super.key,
    required this.categoryId,
    this.showBackButton = true,
    this.productFeed,
    this.brandRouteId,
    this.brandTitle,
  });

  final String categoryId;
  final bool showBackButton;
  final HomeProductSectionFilter? productFeed;

  /// Brand catalog. Products are loaded by brand slug, with an empty search
  /// field, so pagination does not depend on the search input.
  final String? brandRouteId;
  final String? brandTitle;

  static const headerBorderRadius = 24.0;
  static const horizontalPadding = 16.0;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  ConsumerState<CategoryDetailScreen> createState() =>
      _CategoryDetailScreenState();
}

enum _ProductFeedTab { recommendations, bestsellers, newArrivals }

class _CategoryDetailScreenState extends ConsumerState<CategoryDetailScreen>
    with WidgetsBindingObserver {
  late String _selectedCategoryId;
  late final TextEditingController _searchController;
  late final FocusNode _searchFocusNode;
  late final ScrollController _scrollController;
  String _searchQuery = '';
  String _debouncedSearchQuery = '';
  CategoryFilterState _filter = CategoryFilterState.initial;
  bool _priceFilterApplied = false;
  late final ValueNotifier<double> _headerCollapseT;
  int? _productsTotal;
  Timer? _searchDebounce;
  List<HomeProductItem> _loadedProducts = const [];
  int _currentPage = 1;
  bool _hasMore = false;
  bool _isLoadingMore = false;

  @override
  void initState() {
    super.initState();
    _selectedCategoryId = widget.categoryId;
    _searchController = TextEditingController();
    _searchFocusNode = FocusNode();
    _headerCollapseT = ValueNotifier<double>(0);
    _scrollController = ScrollController()..addListener(_onProductsScroll);
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.invalidate(categoryProductsProvider);
    });
    final feedSort = _sortForFeed(widget.productFeed);
    if (feedSort != null) {
      _filter = CategoryFilterState(sort: feedSort);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      ref.invalidate(categoryProductsProvider);
    }
  }

  Future<void> _refreshProducts(CategoryProductsQuery query) async {
    ref.invalidate(categoryProductsProvider(query));
    try {
      await ref.read(categoryProductsProvider(query).future);
    } catch (_) {}
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _searchDebounce?.cancel();
    _searchController.dispose();
    _searchFocusNode.dispose();
    _scrollController.dispose();
    _headerCollapseT.dispose();
    super.dispose();
  }

  void _dismissKeyboard() {
    final currentFocus = FocusManager.instance.primaryFocus;
    if (currentFocus != null && currentFocus.hasFocus) {
      currentFocus.unfocus();
    }
    if (_searchFocusNode.hasFocus) {
      _searchFocusNode.unfocus();
    }
    // iOS sometimes keeps the keyboard after unfocus alone.
    SystemChannels.textInput.invokeMethod<void>('TextInput.hide');
  }

  static String? _sortForFeed(HomeProductSectionFilter? feed) {
    return switch (feed) {
      HomeProductSectionFilter.bestsellers => 'popular',
      HomeProductSectionFilter.newArrivals => 'new',
      HomeProductSectionFilter.recommendations ||
      HomeProductSectionFilter.onPromo ||
      null => null,
    };
  }

  bool get _isProductFeed => widget.productFeed != null;

  bool get _isBrandPage {
    final brandId = widget.brandRouteId?.trim() ?? '';
    return brandId.isNotEmpty;
  }

  String _brandTitle() {
    final provided = widget.brandTitle?.trim() ?? '';
    if (provided.isNotEmpty) return provided;

    final id = widget.brandRouteId?.trim() ?? '';
    final brands = ref.watch(brandsProvider).asData?.value;
    if (brands != null) {
      for (final brand in brands) {
        if (brand.routeId == id || '${brand.id}' == id) {
          final name = brand.name.trim();
          if (name.isNotEmpty) return name;
        }
      }
    }

    return id;
  }

  CategoryProductsQuery _brandProductsQuery() {
    final brandId = widget.brandRouteId!.trim();
    final brands = <String>[
      brandId,
      for (final value in _filter.brands)
        if (value != brandId) value,
    ];

    return CategoryProductsQuery(
      categorySlug: '',
      search: _debouncedSearchQuery,
      filter: _filter.copyWith(brands: brands),
      applyPriceFilter: _priceFilterApplied,
    );
  }

  void _selectFeedTab(_ProductFeedTab tab) {
    _dismissKeyboard();
    final nextSort = switch (tab) {
      _ProductFeedTab.recommendations => null,
      _ProductFeedTab.bestsellers => 'popular',
      _ProductFeedTab.newArrivals => 'new',
    };
    if (_filter.sort == nextSort) return;

    setState(() {
      _filter = nextSort == null
          ? _filter.copyWith(clearSort: true)
          : _filter.copyWith(sort: nextSort);
      _resetPagination(jumpToTop: false);
    });
  }

  _ProductFeedTab get _feedTab {
    return switch (_filter.sort) {
      'popular' => _ProductFeedTab.bestsellers,
      'new' => _ProductFeedTab.newArrivals,
      _ => _ProductFeedTab.recommendations,
    };
  }

  void _selectCategory(String categoryId) {
    _dismissKeyboard();
    if (categoryId == _selectedCategoryId) {
      return;
    }

    setState(() {
      _selectedCategoryId = categoryId;
      _resetPagination();
    });
  }

  void _resetPagination({bool jumpToTop = true}) {
    _loadedProducts = const [];
    _currentPage = 1;
    _hasMore = false;
    _isLoadingMore = false;
    if (!jumpToTop) {
      return;
    }

    _headerCollapseT.value = 0;
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  void _updateHeaderCollapse() {
    if (!widget.showBackButton || !_scrollController.hasClients) {
      return;
    }

    final offset = _scrollController.offset;
    final next = CategoryDetailCollapsingHeader.progressForOffset(offset);

    if ((next - _headerCollapseT.value).abs() < 0.008) {
      return;
    }

    _headerCollapseT.value = next;
  }

  void _onProductsScroll() {
    if (_searchFocusNode.hasFocus) {
      _dismissKeyboard();
    }

    _updateHeaderCollapse();

    if (!_scrollController.hasClients || _isLoadingMore || !_hasMore) {
      return;
    }

    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 240) {
      _loadNextPage();
    }
  }

  Future<void> _loadNextPage() async {
    if (_isLoadingMore || !_hasMore) {
      return;
    }

    final productsQuery = _currentProductsQuery(
      ref.read(categoriesProvider).value,
    );

    setState(() => _isLoadingMore = true);

    try {
      final result = await ref
          .read(productsRepositoryProvider)
          .fetchProducts(productsQuery.toProductsQuery(page: _currentPage + 1));
      if (!mounted) {
        return;
      }

      final filtered = applyLocalCatalogFilters(
        result,
        volume: productsQuery.filter.volumeValue,
        minPrice: productsQuery.filter.minPrice,
        maxPrice: productsQuery.filter.maxPrice,
      );

      final existingIds = {for (final product in _loadedProducts) product.id};
      final appended = [
        for (final product in _mapProducts(context, filtered))
          if (existingIds.add(product.id)) product,
      ];

      setState(() {
        _loadedProducts = [..._loadedProducts, ...appended];
        _currentPage = filtered.meta.currentPage;
        _hasMore = filtered.meta.hasMore && appended.isNotEmpty;
        _isLoadingMore = false;
      });
      _scheduleLoadMoreIfNeeded();
    } catch (error) {
      if (mounted) {
        setState(() => _isLoadingMore = false);
        final message = error is ApiException
            ? error.message
            : 'auth.request_failed'.tr();
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
      }
    }
  }

  void _onSearchChanged(String value) {
    setState(() => _searchQuery = value);
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      setState(() {
        _debouncedSearchQuery = _searchQuery.trim();
        _resetPagination();
      });
    });
  }

  Future<void> _openFilter() async {
    _dismissKeyboard();
    final result = await context.push<CategoryFilterState>(
      RouteNames.filter,
      extra: CategoryFilterArgs(
        initialFilter: _filter,
        categorySlug: _selectedCategoryId,
        searchQuery: _debouncedSearchQuery,
      ),
    );
    if (result == null || !mounted) return;
    _onActiveFiltersChanged(result);
  }

  void _onActiveFiltersChanged(CategoryFilterState next) {
    setState(() {
      _filter = next;
      _priceFilterApplied = next.minPrice != null || next.maxPrice != null;
      _resetPagination();
    });
  }

  List<HomeProductItem> _mapProducts(
    BuildContext context,
    ProductsPageResult result,
  ) {
    final languageCode = context.locale.languageCode;

    return result.products
        .map(
          (product) =>
              mapAppProductToHomeItem(product, languageCode: languageCode),
        )
        .toList();
  }

  List<HomeProductItem> _displayProducts(
    BuildContext context,
    ProductsPageResult result,
  ) {
    final pageProducts = _mapProducts(context, result);
    if (_loadedProducts.length > pageProducts.length) {
      return _loadedProducts;
    }
    return pageProducts;
  }

  void _syncFirstPageResult(BuildContext context, ProductsPageResult result) {
    if (_isLoadingMore) {
      return;
    }

    final mapped = _mapProducts(context, result);
    if (_currentPage > 1 || _loadedProducts.length > mapped.length) {
      if (_productsTotal == result.meta.total) {
        return;
      }

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _isLoadingMore) {
          return;
        }
        setState(() => _productsTotal = result.meta.total);
      });
      return;
    }

    if (_loadedProducts.length == mapped.length &&
        _currentPage == result.meta.currentPage &&
        _hasMore == result.meta.hasMore &&
        _productsTotal == result.meta.total) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _isLoadingMore) {
        return;
      }

      setState(() {
        _loadedProducts = mapped;
        _currentPage = result.meta.currentPage;
        _hasMore = result.meta.hasMore;
        _productsTotal = result.meta.total;
      });
      _scheduleLoadMoreIfNeeded();
    });
  }

  void _scheduleLoadMoreIfNeeded() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          !_scrollController.hasClients ||
          _isLoadingMore ||
          !_hasMore) {
        return;
      }

      final position = _scrollController.position;
      if (!position.hasPixels || !position.hasContentDimensions) {
        return;
      }

      if (position.maxScrollExtent <= 0 ||
          position.pixels >= position.maxScrollExtent - 240) {
        _loadNextPage();
      }
    });
  }

  Widget _buildProductsGrid(
    AppPalette palette,
    List<HomeProductItem> products, {
    required bool showLoadMoreIndicator,
  }) {
    // Always shown inside the main shell, above the bottom navigation.
    final bottomPad = MainBottomNav.overlayExtent(context);
    final hasProducts = products.isNotEmpty;

    return CustomScrollView(
      controller: _scrollController,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      physics: const AlwaysScrollableScrollPhysics(),
      cacheExtent: 480,
      slivers: [
        if (!hasProducts)
          SliverFillRemaining(
            hasScrollBody: false,
            child: _CatalogEmptyHint(palette: palette),
          )
        else
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              CategoryDetailScreen.horizontalPadding,
              0,
              CategoryDetailScreen.horizontalPadding,
              showLoadMoreIndicator ? 16 : bottomPad,
            ),
            sliver: SliverGrid(
              gridDelegate: ProductGridLayout.delegate(context),
              delegate: SliverChildBuilderDelegate(
                (context, index) =>
                    HomeProductCard(product: products[index], expanded: true),
                childCount: products.length,
                addAutomaticKeepAlives: false,
              ),
            ),
          ),
        if (showLoadMoreIndicator && hasProducts)
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(bottom: bottomPad),
              child: const SizedBox(
                width: double.infinity,
                height: 72,
                child: Center(child: PageLoadingShimmer.loadMore()),
              ),
            ),
          ),
      ],
    );
  }

  CategoryProductsQuery _currentProductsQuery(List<AppCategory>? categories) {
    if (_isBrandPage) {
      return _brandProductsQuery();
    }

    if (_isProductFeed || categories == null) {
      return CategoryProductsQuery(
        categorySlug: _isProductFeed ? '' : _selectedCategoryId,
        search: _debouncedSearchQuery,
        filter: _filter,
        applyPriceFilter: _priceFilterApplied,
      );
    }

    return _buildProductsQuery(categories);
  }

  CategoryProductsQuery _buildProductsQuery(List<AppCategory> categories) {
    final pickedCategory = _filter.categories.isEmpty
        ? ''
        : _filter.categories.first.trim();
    final routeId = pickedCategory.isNotEmpty
        ? pickedCategory
        : _selectedCategoryId;
    final selectedAppCategory = findAppCategoryByRouteId(routeId, categories);
    // The list is already scoped by categorySlug. Sending categories[] as well
    // makes the API union both, so the picked category replaces the page one.
    final filter = pickedCategory.isNotEmpty
        ? _filter.copyWith(categories: const [])
        : _filter;

    return CategoryProductsQuery(
      categorySlug: selectedAppCategory?.slug ?? routeId,
      categoryId: selectedAppCategory?.id,
      relatedCategorySlugs: _relatedCategorySlugs(selectedAppCategory),
      relatedCategoryIds: _relatedCategoryIds(selectedAppCategory),
      search: _debouncedSearchQuery,
      filter: filter,
      applyPriceFilter: _priceFilterApplied,
    );
  }

  List<String> _relatedCategorySlugs(AppCategory? category) {
    if (category == null) {
      return const [];
    }

    final slugs = <String>{category.slug};
    for (final child in category.children) {
      if (child.slug.isNotEmpty) {
        slugs.add(child.slug);
      }
    }
    return slugs.toList();
  }

  List<int> _relatedCategoryIds(AppCategory? category) {
    if (category == null) {
      return const [];
    }

    final ids = <int>{category.id};
    for (final child in category.children) {
      if (child.id > 0) {
        ids.add(child.id);
      }
    }
    return ids.toList();
  }

  String? get _productsFoundLabel {
    final count = _productsTotal;
    if (count == null) return null;
    return 'catalog.products_found'.tr(namedArgs: {'count': '$count'});
  }

  List<CategoryDetailHeaderChip> _feedSortChips() {
    final feedTab = _feedTab;
    return [
      CategoryDetailHeaderChip(
        label: 'home.recommendations'.tr(),
        isSelected: feedTab == _ProductFeedTab.recommendations,
        onTap: () => _selectFeedTab(_ProductFeedTab.recommendations),
      ),
      CategoryDetailHeaderChip(
        label: 'home.best_sellers'.tr(),
        isSelected: feedTab == _ProductFeedTab.bestsellers,
        onTap: () => _selectFeedTab(_ProductFeedTab.bestsellers),
      ),
      CategoryDetailHeaderChip(
        label: 'home.new_arrivals'.tr(),
        isSelected: feedTab == _ProductFeedTab.newArrivals,
        onTap: () => _selectFeedTab(_ProductFeedTab.newArrivals),
      ),
    ];
  }

  List<Widget> _openedFeedHeader({
    required BuildContext context,
    required double topPadding,
  }) {
    final feedTab = _feedTab;
    final selectedLabel = switch (feedTab) {
      _ProductFeedTab.recommendations => 'home.recommendations'.tr(),
      _ProductFeedTab.bestsellers => 'home.best_sellers'.tr(),
      _ProductFeedTab.newArrivals => 'home.new_arrivals'.tr(),
    };

    return [
      ValueListenableBuilder<double>(
        valueListenable: _headerCollapseT,
        builder: (context, collapseT, _) {
          return CategoryDetailCollapsingHeader(
            collapseT: collapseT,
            topPadding: topPadding,
            title: selectedLabel,
            collapsedTitle: _productsFoundLabel,
            searchController: _searchController,
            searchFocusNode: _searchFocusNode,
            onSearchChanged: _onSearchChanged,
            onBack: () => context.pop(),
            onFilterTap: _openFilter,
            chips: _feedSortChips(),
          );
        },
      ),
    ];
  }

  List<Widget> _openedCategoryHeader({
    required BuildContext context,
    required double topPadding,
    required HomeCategoryItem category,
  }) {
    return [
      ValueListenableBuilder<double>(
        valueListenable: _headerCollapseT,
        builder: (context, collapseT, _) {
          return CategoryDetailCollapsingHeader(
            collapseT: collapseT,
            topPadding: topPadding,
            title: category.displayLabel(context),
            collapsedTitle: _productsFoundLabel,
            searchController: _searchController,
            searchFocusNode: _searchFocusNode,
            onSearchChanged: _onSearchChanged,
            onBack: () => context.pop(),
            onFilterTap: _openFilter,
            chips: const [],
          );
        },
      ),
    ];
  }

  Widget _listingScaffold({
    required AppPalette palette,
    required CategoryProductsQuery productsQuery,
    required List<Widget> header,
  }) {
    final productsAsync = ref.watch(categoryProductsProvider(productsQuery));

    return Scaffold(
      backgroundColor: context.scaffoldFill,
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          Column(
            children: [
              ...header,
              ActiveFilterChips(
                filter: _filter,
                onChanged: _onActiveFiltersChanged,
              ),
              const SizedBox(height: 12),
              Expanded(
                child: RefreshIndicator(
                  color: palette.accent,
                  onRefresh: () => _refreshProducts(productsQuery),
                  child: productsAsync.when(
                  skipLoadingOnReload: true,
                  skipLoadingOnRefresh: true,
                  loading: () => _loadedProducts.isEmpty
                      ? const PageLoadingShimmer.productGrid()
                      : _buildProductsGrid(
                          palette,
                          _loadedProducts,
                          showLoadMoreIndicator: _isLoadingMore,
                        ),
                  error: (_, __) => _loadedProducts.isEmpty
                      ? LayoutBuilder(
                          builder: (context, constraints) => ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: [
                              SizedBox(
                                height: constraints.maxHeight,
                                child: _CatalogEmptyHint(
                                  palette: palette,
                                  onRetry: () => ref.invalidate(
                                    categoryProductsProvider(productsQuery),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      : _buildProductsGrid(
                          palette,
                          _loadedProducts,
                          showLoadMoreIndicator: _isLoadingMore,
                        ),
                  data: (result) {
                    _syncFirstPageResult(context, result);

                    return _buildProductsGrid(
                      palette,
                      _displayProducts(context, result),
                      showLoadMoreIndicator: _isLoadingMore,
                    );
                  },
                ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final topPadding = MediaQuery.paddingOf(context).top;

    if (_isBrandPage) {
      return _listingScaffold(
        palette: palette,
        productsQuery: _brandProductsQuery(),
        header: _openedCategoryHeader(
          context: context,
          topPadding: topPadding,
          category: HomeCategoryItem(
            id: widget.brandRouteId!.trim(),
            labelKey: '',
            imagePath: '',
            name: _brandTitle(),
          ),
        ),
      );
    }

    if (_isProductFeed) {
      return _listingScaffold(
        palette: palette,
        productsQuery: _currentProductsQuery(null),
        header: _openedFeedHeader(context: context, topPadding: topPadding),
      );
    }

    final categoriesAsync = ref.watch(categoriesProvider);
    final productsQuery = _currentProductsQuery(categoriesAsync.value);

    return categoriesAsync.when(
      skipLoadingOnReload: true,
      skipLoadingOnRefresh: true,
      loading: () => Scaffold(
        backgroundColor: context.scaffoldFill,
        body: Padding(
          padding: EdgeInsets.only(
            bottom: MainBottomNav.overlayExtent(context),
          ),
          child: const PageLoadingShimmer.productGrid(),
        ),
      ),
      error: (_, __) => Scaffold(
        backgroundColor: context.scaffoldFill,
        body: Center(
          child: IconButton(
            onPressed: () => ref.invalidate(categoriesProvider),
            icon: Icon(Icons.refresh_rounded, color: palette.title),
          ),
        ),
      ),
      data: (categories) {
        final carouselCategories = mapCategoriesToHomeItems(categories);
        final category =
            findCategoryByRouteId(_selectedCategoryId, categories) ??
            (carouselCategories.isNotEmpty ? carouselCategories.first : null);

        if (category != null &&
            category.id != _selectedCategoryId &&
            findCategoryByRouteId(_selectedCategoryId, categories) == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            setState(() {
              _selectedCategoryId = category.id;
              _resetPagination();
            });
          });
        }

        if (category == null) {
          return Scaffold(body: Center(child: Text('home.categories'.tr())));
        }

        return _listingScaffold(
          palette: palette,
          productsQuery: productsQuery,
          header: [
            if (widget.showBackButton)
              ..._openedCategoryHeader(
                context: context,
                topPadding: topPadding,
                category: category,
              )
            else ...[
              Padding(
                padding: EdgeInsets.fromLTRB(
                  CategoryDetailScreen.horizontalPadding,
                  topPadding + 4,
                  CategoryDetailScreen.horizontalPadding,
                  10,
                ),
                child: Text(
                  'home.nav_catalog'.tr(),
                  textHeightBehavior: CategoryDetailScreen._textHeightBehavior,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0,
                    height: 1,
                    color: palette.title,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  CategoryDetailScreen.horizontalPadding,
                  12,
                  CategoryDetailScreen.horizontalPadding,
                  0,
                ),
                child: Column(
                  children: [
                    SizedBox(
                      height: CategoryCarouselCard.height,
                      child: NotificationListener<ScrollNotification>(
                        onNotification: (notification) {
                          if (notification is ScrollStartNotification) {
                            _dismissKeyboard();
                          }
                          return false;
                        },
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          itemCount: carouselCategories.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final item = carouselCategories[index];
                            return CategoryCarouselCard(
                              category: item,
                              isSelected: item.id == _selectedCategoryId,
                              onTap: () => _selectCategory(item.id),
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    CategoryDetailSearchBar(
                      controller: _searchController,
                      focusNode: _searchFocusNode,
                      onChanged: _onSearchChanged,
                      onFilterTap: _openFilter,
                      showSort: false,
                    ),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _CatalogEmptyHint extends StatelessWidget {
  const _CatalogEmptyHint({required this.palette, this.onRetry});

  final AppPalette palette;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'home.search_empty'.tr(),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: palette.backIcon),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 8),
              IconButton(
                onPressed: onRetry,
                icon: Icon(Icons.refresh_rounded, color: palette.title),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
