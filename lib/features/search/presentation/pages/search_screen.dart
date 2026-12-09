import 'dart:async';
import '../../../../core/widgets/app_back_arrow.dart';
import '../../../../core/widgets/page_loading_shimmer.dart';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/widgets/product_grid_layout.dart';
import '../../../categories/presentation/models/category_filter_state.dart';
import '../../../categories/presentation/widgets/active_filter_chips.dart';
import '../../../categories/presentation/widgets/category_detail_search_bar.dart';
import '../../../home/presentation/models/home_models.dart';
import '../../../home/presentation/widgets/home_product_card.dart';
import '../../../products/data/models/products_page_result.dart';
import '../../../products/presentation/mappers/product_mapper.dart';
import '../../../products/presentation/providers/catalog_filters_provider.dart';
import '../../../products/presentation/providers/category_products_provider.dart';
import '../../../products/presentation/utils/volume_product_filter.dart';
import '../../data/search_history_queries.dart';
import '../providers/search_history_provider.dart';
import '../providers/search_products_provider.dart';
import '../widgets/search_history_panel.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({
    super.key,
    this.initialQuery = '',
  });

  final String initialQuery;

  static const headerBorderRadius = 24.0;
  static const horizontalPadding = 16.0;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late final TextEditingController _searchController;
  late final ScrollController _scrollController;
  late final FocusNode _searchFocusNode;
  String _searchQuery = '';
  String _debouncedSearchQuery = '';
  Timer? _searchDebounce;
  List<HomeProductItem> _loadedProducts = const [];
  int _currentPage = 1;
  bool _hasMore = false;
  bool _isLoadingMore = false;
  CategoryFilterState _filter = CategoryFilterState.initial;
  bool _priceFilterApplied = false;

  SearchProductsQuery get _productsQuery => SearchProductsQuery(
        search: _debouncedSearchQuery,
        filter: _filter,
        applyPriceFilter: _priceFilterApplied,
      );

  @override
  void initState() {
    super.initState();
    _searchQuery = widget.initialQuery;
    _debouncedSearchQuery = widget.initialQuery.trim();
    _searchController = TextEditingController(text: widget.initialQuery);
    _scrollController = ScrollController()..addListener(_onProductsScroll);
    _searchFocusNode = FocusNode();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _resetPagination() {
    _loadedProducts = const [];
    _currentPage = 1;
    _hasMore = false;
    _isLoadingMore = false;
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  void _onProductsScroll() {
    if (!_scrollController.hasClients || _isLoadingMore || !_hasMore) {
      return;
    }

    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 240) {
      _loadNextPage();
    }
  }

  Future<void> _loadNextPage() async {
    if (_isLoadingMore || !_hasMore || _debouncedSearchQuery.isEmpty) {
      return;
    }

    final productsQuery = _productsQuery;
    setState(() => _isLoadingMore = true);

    try {
      final result = await ref.read(productsRepositoryProvider).fetchProducts(
            productsQuery.toProductsQuery(page: _currentPage + 1),
          );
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
    } catch (error) {
      if (mounted) {
        setState(() => _isLoadingMore = false);
        final message = error is ApiException
            ? error.message
            : 'auth.request_failed'.tr();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      }
    }
  }

  void _onSearchChanged(String value) {
    setState(() => _searchQuery = value);
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      final trimmed = _searchQuery.trim();
      setState(() {
        _debouncedSearchQuery = trimmed;
        _resetPagination();
      });
      _rememberQuery(trimmed);
    });
  }

  void _onSearchSubmitted(String value) {
    _searchDebounce?.cancel();
    final trimmed = value.trim();
    setState(() {
      _searchQuery = value;
      _debouncedSearchQuery = trimmed;
      _resetPagination();
    });
    _rememberQuery(trimmed);
  }

  void _applyHistoryQuery(String query) {
    _searchDebounce?.cancel();
    _searchController.value = TextEditingValue(
      text: query,
      selection: TextSelection.collapsed(offset: query.length),
    );
    setState(() {
      _searchQuery = query;
      _debouncedSearchQuery = query.trim();
      _resetPagination();
    });
    _rememberQuery(query);
    _searchFocusNode.unfocus();
  }

  void _rememberQuery(String query) {
    if (query.trim().length < SearchHistoryQueries.minQueryLength) return;
    ref.read(searchHistoryProvider.notifier).add(query);
  }

  Future<void> _openFilter() async {
    FocusScope.of(context).unfocus();
    final result = await context.push<CategoryFilterState>(
      RouteNames.filter,
      extra: CategoryFilterArgs(
        initialFilter: _filter,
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
          (product) => mapAppProductToHomeItem(
            product,
            languageCode: languageCode,
          ),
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
      return;
    }

    if (_loadedProducts.length == mapped.length &&
        _currentPage == result.meta.currentPage &&
        _hasMore == result.meta.hasMore) {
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
      });
    });
  }

  Widget _buildProductsGrid(
    AppPalette palette,
    List<HomeProductItem> products, {
    required bool showLoadMoreIndicator,
  }) {
    if (products.isEmpty) {
      return Center(
        child: Text(
          'home.search_empty'.tr(),
          textHeightBehavior: SearchScreen._textHeightBehavior,
          style: TextStyle(
            fontSize: 16,
            color: palette.backIcon,
          ),
        ),
      );
    }

    return CustomScrollView(
      controller: _scrollController,
      cacheExtent: 280,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            SearchScreen.horizontalPadding,
            0,
            SearchScreen.horizontalPadding,
            24,
          ),
          sliver: SliverGrid(
            gridDelegate: ProductGridLayout.delegate(context),
            delegate: SliverChildBuilderDelegate(
              (context, index) => HomeProductCard(
                product: products[index],
                expanded: true,
              ),
              childCount: products.length,
              addAutomaticKeepAlives: false,
            ),
          ),
        ),
        if (showLoadMoreIndicator)
          const SliverToBoxAdapter(
            child: SizedBox(
              width: double.infinity,
              height: 72,
              child: Center(
                child: PageLoadingShimmer.loadMore(),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildIdleState() {
    final history = ref.watch(searchHistoryProvider).value ?? const [];
    return SearchHistoryPanel(
      queries: history,
      onSelect: _applyHistoryQuery,
      onRemove: (query) =>
          ref.read(searchHistoryProvider.notifier).remove(query),
      onClear: () => ref.read(searchHistoryProvider.notifier).clear(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final topPadding = MediaQuery.paddingOf(context).top;
    final productsQuery = _productsQuery;
    final productsAsync = _debouncedSearchQuery.isEmpty
        ? null
        : ref.watch(searchProductsProvider(productsQuery));

    return Scaffold(
      backgroundColor: context.scaffoldFill,
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(4, topPadding + 4, 16, 10),
            child: Row(
              children: [
                AppBackButton(
                  onPressed: () => context.pop(),
                ),
                Expanded(
                  child: Text(
                    'home.search'.tr(),
                    textHeightBehavior: SearchScreen._textHeightBehavior,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0,
                      height: 1,
                      color: palette.title,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              SearchScreen.horizontalPadding,
              12,
              SearchScreen.horizontalPadding,
              0,
            ),
            child: CategoryDetailSearchBar(
              controller: _searchController,
              focusNode: _searchFocusNode,
              onChanged: _onSearchChanged,
              onSubmitted: _onSearchSubmitted,
              onFilterTap: _openFilter,
              showSort: false,
            ),
          ),
          const SizedBox(height: 12),
          ActiveFilterChips(
            filter: _filter,
            onChanged: _onActiveFiltersChanged,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          ),
          Expanded(
            child: productsAsync == null
                ? _buildIdleState()
                : productsAsync.when(
                    loading: () => _loadedProducts.isEmpty
                        ? const PageLoadingShimmer.productGrid()
                        : _buildProductsGrid(
                            palette,
                            _loadedProducts,
                            showLoadMoreIndicator: _isLoadingMore,
                          ),
                    error: (_, __) => _loadedProducts.isEmpty
                        ? Center(
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 32),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'home.search_empty'.tr(),
                                    textAlign: TextAlign.center,
                                    textHeightBehavior:
                                        SearchScreen._textHeightBehavior,
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: palette.backIcon,
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () => ref.invalidate(
                                      searchProductsProvider(productsQuery),
                                    ),
                                    icon: Icon(
                                      Icons.refresh_rounded,
                                      color: palette.title,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : _buildProductsGrid(
                            palette,
                            _loadedProducts,
                            showLoadMoreIndicator: _isLoadingMore,
                          ),
                    data: (ProductsPageResult result) {
                      _syncFirstPageResult(context, result);

                      return _buildProductsGrid(
                        palette,
                        _displayProducts(context, result),
                        showLoadMoreIndicator: _isLoadingMore,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
