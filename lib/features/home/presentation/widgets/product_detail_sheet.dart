import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/images/network_image_cache.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/widgets/app_back_arrow.dart';
import '../../../../core/widgets/common_effect_surface.dart';
import '../../../../core/widgets/tap_area.dart';
import '../../../../core/widgets/page_loading_shimmer.dart';
import '../../../../core/widgets/app_filter_chip.dart';
import '../../../../app/router/app_navigator.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_assets.dart';
import '../../../cart/presentation/actions/require_cart_auth.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../../cart/presentation/widgets/cart_added_toast.dart';
import '../../../cart/data/models/remote_cart_item.dart';
import '../../../cart/presentation/providers/remote_cart_provider.dart';
import '../../../products/presentation/mappers/product_mapper.dart';
import '../../../products/presentation/providers/product_detail_provider.dart';
import '../../../products/presentation/providers/product_reviews_provider.dart';
import '../../../products/presentation/providers/product_videos_provider.dart';
import '../../../products/data/models/product_video.dart';
import '../../../products/presentation/providers/related_products_provider.dart';
import '../providers/home_products_provider.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../categories/presentation/widgets/category_name_chip.dart';
import '../../../auth/presentation/theme/auth_theme.dart';
import '../../../auth/presentation/widgets/circle_widget_surface.dart';
import '../../../auth/presentation/widgets/like_icon.dart';
import '../../../loyalty/data/models/loyalty_tier.dart';
import '../../../loyalty/presentation/providers/loyalty_tiers_provider.dart';
import '../../../user_status/data/models/user_status.dart';
import '../../../user_status/presentation/providers/user_status_provider.dart';
import '../../../wishlist/presentation/providers/wishlist_provider.dart';
import '../../../wishlist/presentation/widgets/product_favorite_button.dart';
import '../models/home_models.dart';
import 'product_detail_product_section.dart';
import 'product_image_backdrop.dart';
import 'product_image_viewer_sheet.dart';
import 'product_video_review.dart';
import '../../../../app/theme/app_bottom_sheet_theme.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_primary_button.dart';

enum _ProductDetailTab { specs, howToApply, reviews }

enum _PendingCartAction { addToCart }

class ProductDetailSheet extends ConsumerStatefulWidget {
  const ProductDetailSheet({
    super.key,
    required this.product,
  });

  final HomeProductItem product;

  static const imageHeight = 440.0;

  static Future<void> show(HomeProductItem product) {
    final context = rootNavigatorKey.currentContext;
    if (context == null) return Future.value();

    return context.push(
      RouteNames.productDetailPath(product.id),
      extra: product,
    );
  }

  @override
  ConsumerState<ProductDetailSheet> createState() =>
      _ProductDetailSheetState();
}

class _ProductDetailSheetState extends ConsumerState<ProductDetailSheet> {
  static const _sectionSpacing = 8.0;
  static const _blockSpacing = 20.0;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  late final PageController _pageController;
  late final ScrollController _scrollController;
  int _currentImageIndex = 0;
  int _selectedVolumeIndex = 0;
  _ProductDetailTab _selectedTab = _ProductDetailTab.specs;
  _PendingCartAction? _pendingCartAction;
  bool _cartQtyBusy = false;
  String? _tonePath;
  bool? _imageIsLight;
  final Map<String, bool> _imageToneCache = {};

  bool get _isCartBusy => _pendingCartAction != null;

  void _trackImageTone(String? path) {
    if (path == _tonePath) return;
    _tonePath = path;
    if (path == null) {
      _imageIsLight = null;
      return;
    }
    final cached = _imageToneCache[path];
    if (cached != null) {
      _imageIsLight = cached;
      return;
    }
    _imageIsLight = null;
    final requested = path;
    final isRemote =
        path.startsWith('http://') || path.startsWith('https://');
    final bundle = isRemote ? null : DefaultAssetBundle.of(context);
    _imageLooksLight(requested, bundle).then((light) {
      _imageToneCache[requested] = light;
      if (!mounted || _tonePath != requested) return;
      setState(() => _imageIsLight = light);
    });
  }

  Future<bool> _imageLooksLight(String path, AssetBundle? bundle) async {
    try {
      final bytes = bundle == null
          ? await (await AppImageCacheManager.instance.getSingleFile(path))
              .readAsBytes()
          : (await bundle.load(path)).buffer.asUint8List();
      final codec = await ui.instantiateImageCodec(bytes, targetWidth: 32);
      final frame = await codec.getNextFrame();
      final image = frame.image;
      try {
        final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
        if (data == null || image.width == 0 || image.height == 0) return true;
        final pixels = data.buffer.asUint8List();
        final sampleW = (image.width * 0.4).ceil().clamp(1, image.width);
        final sampleH = (image.height * 0.28).ceil().clamp(1, image.height);
        var sum = 0.0;
        var count = 0;
        for (var y = 0; y < sampleH; y++) {
          for (var x = 0; x < sampleW; x++) {
            final i = (y * image.width + x) * 4;
            if (pixels[i + 3] < 16) continue;
            sum += (0.2126 * pixels[i] +
                    0.7152 * pixels[i + 1] +
                    0.0722 * pixels[i + 2]) /
                255;
            count++;
          }
        }
        if (count == 0) return true;
        return sum / count >= 0.55;
      } finally {
        image.dispose();
        codec.dispose();
      }
    } catch (_) {
      return true;
    }
  }

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _scrollController = ScrollController();
    refreshCachedProductDetail(ref, widget.product.id);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _onShare(HomeProductItem product) {
    final name = '${product.title} ${product.subtitle}'.trim();
    final url = AppConfig.productWebUrl(product.id);
    final text = name.isEmpty ? url : '$name\n$url';
    final box = context.findRenderObject() as RenderBox?;
    return Share.share(
      text,
      subject: name.isEmpty ? null : name,
      sharePositionOrigin: box == null
          ? null
          : box.localToGlobal(Offset.zero) & box.size,
    );
  }

  Future<void> _onAddToCart() async {
    if (_isCartBusy) return;
    setState(() => _pendingCartAction = _PendingCartAction.addToCart);

    final allowed = await requireCartAuth(context, ref, closeModal: true);
    if (!allowed || !mounted) {
      if (mounted) setState(() => _pendingCartAction = null);
      return;
    }

    final product = _resolvedProduct(ref);
    final volumeOptions = product.volumeLabels.isNotEmpty
        ? product.volumeLabels
        : product.volumes
            .map((volume) => '${volume} ${'home.ml'.tr()}')
            .toList();
    final selectedVolumeIndex = volumeOptions.isEmpty
        ? 0
        : _selectedVolumeIndex.clamp(0, volumeOptions.length - 1);

    try {
      await addProductToCart(
        ref,
        product: product,
        quantity: 1,
        volumeIndex: selectedVolumeIndex,
      );
      if (!mounted) return;
      Navigator.of(context).pop();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showCartAddedToast();
      });
    } on CartAuthRequiredException {
      if (!mounted) return;
      await openLoginForGuest(context, closeModal: true);
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('auth.request_failed'.tr())),
      );
    } finally {
      if (mounted) {
        setState(() => _pendingCartAction = null);
      }
    }
  }

  HomeProductItem _resolvedProduct(WidgetRef ref) {
    final detailAsync = ref.watch(productDetailProvider(widget.product.id));
    final videosAsync = ref.watch(productVideosProvider(widget.product.id));
    final videos = videosAsync.maybeWhen(
      data: (value) => value,
      orElse: () => const <ProductVideo>[],
    );

    return detailAsync.maybeWhen(
      data: (appProduct) => mapAppProductToHomeItem(
        appProduct,
        languageCode: context.locale.languageCode,
        videosOverride: videos.isNotEmpty ? videos : null,
      ),
      orElse: () {
        if (videos.isEmpty) return widget.product;
        final first = videos.first;
        return HomeProductItem(
          id: widget.product.id,
          productId: widget.product.productId,
          title: widget.product.title,
          subtitle: widget.product.subtitle,
          price: widget.product.price,
          oldPrice: widget.product.oldPrice,
          imagePaths: widget.product.imagePaths,
          volumes: widget.product.volumes,
          volumeLabels: widget.product.volumeLabels,
          variantIds: widget.product.variantIds,
          availableCount: widget.product.availableCount,
          hasStockInfo: widget.product.hasStockInfo,
          availabilityValue: widget.product.availabilityValue,
          availabilityLabel: widget.product.availabilityLabel,
          silverPrice: widget.product.silverPrice,
          goldPrice: widget.product.goldPrice,
          purchasedCount: widget.product.purchasedCount,
          article: widget.product.article,
          brand: widget.product.brand,
          productTypeKey: widget.product.productTypeKey,
          releaseFormKey: widget.product.releaseFormKey,
          howToApplyKey: widget.product.howToApplyKey,
          howToApply: widget.product.howToApply,
          description: widget.product.description,
          specificationItems: widget.product.specificationItems,
          reviews: widget.product.reviews,
          reviewsCount: widget.product.reviewsCount,
          rating: widget.product.rating,
          usePlaceholderContent: widget.product.usePlaceholderContent,
          videoUrl: first.url,
          videoThumbnailPath: first.thumbnailUrl.isNotEmpty
              ? first.thumbnailUrl
              : (widget.product.imagePaths.isNotEmpty
                  ? widget.product.imagePaths.first
                  : null),
        );
      },
    );
  }

  bool _isNetworkImage(String path) {
    return path.startsWith('http://') || path.startsWith('https://');
  }

  Widget _buildProductImage(String path) {
    if (_isNetworkImage(path)) {
      final cacheWidth = NetworkImageCache.pixels(
        context,
        MediaQuery.sizeOf(context).width,
        cap: 720,
      );
      return SizedBox.expand(
        child: CachedNetworkImage(
          imageUrl: path,
          fit: BoxFit.contain,
          alignment: Alignment.center,
          memCacheWidth: cacheWidth,
          placeholder: (_, __) => const SizedBox.shrink(),
          errorWidget: (_, __, ___) => const SizedBox.shrink(),
        ),
      );
    }

    return SizedBox.expand(
      child: Image.asset(
        path,
        fit: BoxFit.contain,
        alignment: Alignment.center,
        errorBuilder: (_, _, _) => const SizedBox.shrink(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final detailAsync = ref.watch(productDetailProvider(widget.product.id));
    final product = _resolvedProduct(ref);
    ref.watch(productReviewsProvider(widget.product.id));

    final detail = detailAsync.asData?.value;
    List<HomeProductItem> relatedProducts = const [];
    List<HomeProductItem> recommendedProducts = const [];
    if (detail != null && !product.usePlaceholderContent) {
      relatedProducts = ref
              .watch(
                relatedProductsProvider(
                  RelatedProductsQuery(
                    categorySlug: detail.category.slug,
                    categoryId: detail.category.id,
                    excludeProductId: widget.product.id,
                  ),
                ),
              )
              .asData
              ?.value ??
          const [];
      final excluded = <String>{
        widget.product.id,
        for (final item in relatedProducts) item.id,
      };
      recommendedProducts = _productsExcept(
        ref
                .watch(
                  homeProductSectionProvider(
                    HomeProductSectionFilter.recommendations,
                  ),
                )
                .asData
                ?.value ??
            const [],
        excluded,
      );
      if (recommendedProducts.isEmpty) {
        recommendedProducts = _productsExcept(
          ref
                  .watch(
                    homeProductSectionProvider(
                      HomeProductSectionFilter.bestsellers,
                    ),
                  )
                  .asData
                  ?.value ??
              const [],
          excluded,
        );
      }
    }

    final images = product.imagePaths;
    final showIndicator = images.length > 1;
    final volumeOptions = product.volumeLabels.isNotEmpty
        ? product.displayVolumeLabels
        : product.volumes
            .map((volume) => '${volume} ${'home.ml'.tr()}')
            .toList();
    final selectedVolumeIndex = volumeOptions.isEmpty
        ? 0
        : _selectedVolumeIndex.clamp(0, volumeOptions.length - 1);

    final topPadding = MediaQuery.paddingOf(context).top;
    final productTitle = '${product.title} ${product.subtitle}'.trim();
    final currentImage = images.isEmpty
        ? null
        : images[_currentImageIndex.clamp(0, images.length - 1)];
    _trackImageTone(currentImage);

    return Scaffold(
      backgroundColor: context.scaffoldFill,
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: CustomScrollView(
                  controller: _scrollController,
                  slivers: [
                    SliverPersistentHeader(
                      delegate: _ProductImageHeaderDelegate(
                        height: ProductDetailSheet.imageHeight,
                        pageController: _pageController,
                        images: images,
                        currentImageIndex: _currentImageIndex,
                        showIndicator: showIndicator,
                        onPageChanged: (index) {
                          setState(() => _currentImageIndex = index);
                        },
                        onImageTap: images.isEmpty
                            ? null
                            : (index) => ProductImageViewerSheet.show(
                                  context: context,
                                  images: images,
                                  initialIndex: index,
                                  heroScope: 'product-${product.id}',
                                ),
                        imageBuilder: _buildProductImage,
                        heroScope: 'product-${product.id}',
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                    const SizedBox(height: _sectionSpacing),
                    _ProductTitleCard(title: productTitle),
                    const SizedBox(height: _sectionSpacing),
                    _SectionCard(
                      child: _ProductTariffPrice(
                        startPrice: product.price,
                        silverPrice: product.silverPrice,
                        goldPrice: product.goldPrice,
                      ),
                    ),
                    const SizedBox(height: _sectionSpacing),
                    _SectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (volumeOptions.isNotEmpty) ...[
                            Text(
                              'home.volume'.tr(),
                              textHeightBehavior: _textHeightBehavior,
                              style: AppTextStyles.h4.copyWith(
                                color: isDark
                                    ? context.palette.title
                                    : AppColors.black,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: List.generate(volumeOptions.length,
                                  (index) {
                                return CategoryNameChip(
                                  label: volumeOptions[index],
                                  isSelected: index == selectedVolumeIndex,
                                  hugContent: true,
                                  onTap: () => setState(
                                    () => _selectedVolumeIndex = index,
                                  ),
                                );
                              }),
                            ),
                            const SizedBox(height: _blockSpacing),
                          ],
                          _ProductStatsRow(
                            remaining: product.availableCount,
                            purchased: product.purchasedCount,
                            productId: product.productId,
                            productKey: product.id,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: _sectionSpacing),
                    _SectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            height: AppFilterChip.height,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: _ProductDetailTab.values.length,
                              separatorBuilder: (context, index) =>
                                  const SizedBox(width: AppFilterChip.chipGap),
                              itemBuilder: (context, index) {
                                final tab = _ProductDetailTab.values[index];
                                return AppFilterChip(
                                  label: switch (tab) {
                                    _ProductDetailTab.specs =>
                                      'product.tab_specs'.tr(),
                                    _ProductDetailTab.howToApply =>
                                      'product.tab_how_to'.tr(),
                                    _ProductDetailTab.reviews =>
                                      'product.tab_reviews'.tr(),
                                  },
                                  isSelected: _selectedTab == tab,
                                  onTap: () =>
                                      setState(() => _selectedTab = tab),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: _blockSpacing),
                          _buildTabContent(product),
                          if (product.hasVideoReview) ...[
                            const SizedBox(height: _blockSpacing),
                            ProductVideoReview(
                              videoUrl: product.videoReviewUrl,
                              thumbnailPath: product.videoReviewThumbnail,
                              useHorizontalMargin: false,
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (relatedProducts.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
                        child: ProductDetailProductSection(
                          titleKey: 'product.bought_together',
                          products: relatedProducts,
                        ),
                      ),
                    if (recommendedProducts.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                        child: ProductDetailProductSection(
                          titleKey: 'product.similar_products',
                          products: recommendedProducts,
                        ),
                      ),
                    const SizedBox(height: _sectionSpacing),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            DecoratedBox(
              decoration: BoxDecoration(
                color: AppBottomSheetTheme.cardBackgroundColor(context),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(12),
                ),
              ),
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 16, 16, bottomPadding + 16),
                child: _buildAddToCartButton(context),
              ),
            ),
            ],
          ),
          ListenableBuilder(
            listenable: _scrollController,
            builder: (context, _) {
              final offset = _scrollController.hasClients
                  ? _scrollController.offset
                  : 0.0;
              final t = (offset / ProductDetailSheet.imageHeight).clamp(
                0.0,
                1.0,
              );
              final reveal = Curves.easeOutCubic.transform(
                ((t - 0.72) / 0.28).clamp(0.0, 1.0),
              );
              final onImage = _imageIsLight == false
                  ? AppColors.white
                  : AppColors.black;
              return _DetailPinnedBar(
                reveal: reveal,
                title: productTitle,
                topPadding: topPadding,
                backColor: Color.lerp(
                  onImage,
                  context.palette.backIcon,
                  reveal,
                )!,
                actions: _ProductDetailOverlay(
                  product: product,
                  onBack: () => context.pop(),
                  onShare: () => _onShare(product),
                  showBack: false,
                ),
              );
            },
          ),
              if (_isCartBusy)
                Positioned.fill(
                  child: ColoredBox(
                    color: Colors.black.withValues(alpha: 0.28),
                    child: const Center(
                      child: SizedBox(
                        width: 36,
                        height: 36,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          color: Color(0xFFC09360),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
    );
  }

  RemoteCartItem? _cartLineForSelection(HomeProductItem product) {
    final cart = ref.watch(remoteCartProvider).asData?.value;
    if (cart == null) return null;

    final productId = product.productId ?? int.tryParse(product.id);
    if (productId == null || productId <= 0) return null;

    final volumeOptions = product.volumeLabels.isNotEmpty
        ? product.volumeLabels
        : product.volumes;
    final selectedIndex = volumeOptions.isEmpty
        ? 0
        : _selectedVolumeIndex.clamp(0, volumeOptions.length - 1);
    final variantId = product.variantIdForIndex(selectedIndex);

    if (variantId != null && variantId > 0) {
      for (final item in cart.items) {
        if (item.productId == productId && item.productVariantId == variantId) {
          return item;
        }
      }
      return null;
    }

    return remoteCartLineForProduct(cart, product);
  }

  Future<void> _changeCartQuantity(int itemId, int quantity) async {
    if (_cartQtyBusy || _isCartBusy) return;
    setState(() => _cartQtyBusy = true);
    try {
      await updateRemoteCartItemQuantity(
        ref,
        itemId: itemId,
        quantity: quantity,
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('auth.request_failed'.tr())),
      );
    } finally {
      if (mounted) setState(() => _cartQtyBusy = false);
    }
  }

  Widget _buildAddToCartButton(BuildContext context) {
    final product = _resolvedProduct(ref);
    final line = _cartLineForSelection(product);
    if (line != null && line.quantity > 0) {
      return _DetailCartQuantityButton(
        quantity: line.quantity,
        enabled: !_cartQtyBusy && !_isCartBusy,
        onMinus: () => _changeCartQuantity(line.id, line.quantity - 1),
        onPlus: () => _changeCartQuantity(line.id, line.quantity + 1),
        onGo: () => context.go(RouteNames.cart),
      );
    }

    const radius = 28.0;
    const contentGap = 12.0;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // Dark mode primary actions use Gradient 600 with black text, like
    // AppPrimaryButton — white on gold was too faint there.
    final foreground = isDark ? AppPalette.primaryButtonTextColor : Colors.white;

    return SizedBox(
      height: 56,
      width: double.infinity,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _isCartBusy ? () {} : _onAddToCart,
          borderRadius: BorderRadius.circular(radius),
          child: Ink(
            decoration: BoxDecoration(
              color: isDark ? null : AppColors.brand100,
              gradient: isDark ? AppPalette.gradient600 : null,
              borderRadius: BorderRadius.circular(radius),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    'product.add_to_cart_full'.tr(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    textHeightBehavior: _textHeightBehavior,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0,
                      height: 1,
                      color: foreground,
                    ),
                  ),
                ),
                const SizedBox(width: contentGap),
                SvgPicture.asset(
                  ResIcons.homeCart,
                  width: 20,
                  height: 20,
                  fit: BoxFit.contain,
                  colorFilter: ColorFilter.mode(foreground, BlendMode.srcIn),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabContent(HomeProductItem product) {
    switch (_selectedTab) {
      case _ProductDetailTab.specs:
        // The API can send the same attribute twice (e.g. brand from the
        // product card and again from Billz). Show each label/value once.
        final seen = <String>{};
        final rows = <_SpecEntry>[];
        for (final spec in product.specs) {
          final value = (spec.valueKey?.tr() ?? spec.value ?? '').trim();
          if (value.isEmpty) continue;
          final label = (spec.labelKey.isNotEmpty
                  ? spec.labelKey.tr()
                  : spec.resolveLabel())
              .trim();
          final key = '${label.toLowerCase()}|${value.toLowerCase()}';
          if (!seen.add(key)) continue;
          rows.add(_SpecEntry(label: label, value: value));
        }
        if (rows.isEmpty) return const SizedBox.shrink();
        return _SpecsTable(rows: rows);
      case _ProductDetailTab.howToApply:
        final howToApply = product.howToApplyContent;
        if (howToApply.trim().isEmpty) {
          return const _UnavailableHint(
            messageKey: 'product.how_to_unavailable',
          );
        }
        return Text(
          howToApply,
          textHeightBehavior: _textHeightBehavior,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            letterSpacing: 0,
            height: 1.4,
            color: AppBottomSheetTheme.bodyTextColor(context),
          ),
        );
      case _ProductDetailTab.reviews:
        return _ProductReviewsTab(product: product);
    }
  }
}

class _ProductDetailOverlay extends ConsumerWidget {
  const _ProductDetailOverlay({
    required this.product,
    required this.onBack,
    required this.onShare,
    this.showBack = true,
  });

  final HomeProductItem product;
  final VoidCallback onBack;
  final VoidCallback onShare;
  final bool showBack;

  static const _shareIconSize = 20.0;
  static const _actionIconSize = 24.0;

  Widget _shareIcon(Color tint) {
    return SizedBox(
      width: _shareIconSize,
      height: _shareIconSize,
      child: SvgPicture.asset(
        ResIcons.share,
        width: _shareIconSize,
        height: _shareIconSize,
        fit: BoxFit.contain,
        colorFilter: ColorFilter.mode(tint, BlendMode.srcIn),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLiked = ref.watch(isProductInWishlistProvider(product.id));
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // Common effect: base white icons in dark; black in light.
    final iconTint = isDark ? AppColors.white : AppColors.black;

    return Row(
      mainAxisSize: showBack ? MainAxisSize.max : MainAxisSize.min,
      children: [
        if (showBack) ...[
          AppBackButton(
            onPressed: onBack,
          ),
          const Spacer(),
        ],
        CircleWidgetSurface(
          variant: CircleWidgetVariant.glass,
          showBorder: false,
          onTap: onShare,
          child: _shareIcon(iconTint),
        ),
        const SizedBox(width: AuthTheme.circleWidgetGap),
        CircleWidgetSurface(
          variant: CircleWidgetVariant.glass,
          showBorder: false,
          onTap: () => ProductFavoriteButton.toggleWithFeedback(
            context: context,
            ref: ref,
            product: product,
          ),
          child: LikeIcon(
            isLiked: isLiked,
            color: iconTint,
            size: _actionIconSize,
            useFigmaFrame: false,
          ),
        ),
      ],
    );
  }
}

class _DetailCartQuantityButton extends StatelessWidget {
  const _DetailCartQuantityButton({
    required this.quantity,
    required this.enabled,
    required this.onMinus,
    required this.onPlus,
    required this.onGo,
  });

  final int quantity;
  final bool enabled;
  final VoidCallback onMinus;
  final VoidCallback onPlus;
  final VoidCallback onGo;

  static const _buttonHeight = 56.0;
  static const _buttonRadius = 28.0;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final iconColor = isDark ? AppColors.white : AppColors.black;
    final goForeground =
        isDark ? AppPalette.primaryButtonTextColor : Colors.white;

    return SizedBox(
      height: _buttonHeight,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: SizedBox(
              height: _buttonHeight,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(_buttonRadius),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (isDark) ...[
                      const Opacity(
                        opacity: CommonEffectSurface.darkFillOpacity,
                        child: ColoredBox(color: Colors.black),
                      ),
                      const CustomPaint(
                        painter: CommonDarkRimPainter(
                          borderRadius: _buttonRadius,
                        ),
                      ),
                    ] else
                      DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(_buttonRadius),
                          border: Border.all(color: AppColors.grey200),
                        ),
                      ),
                    Row(
                      children: [
                        Expanded(
                          child: TapArea(
                            onTap: enabled ? onMinus : null,
                            child: Icon(
                              Icons.remove,
                              size: 20,
                              color: iconColor,
                            ),
                          ),
                        ),
                        Text(
                          '$quantity',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            height: 1,
                            color: iconColor,
                          ),
                        ),
                        Expanded(
                          child: TapArea(
                            onTap: enabled ? onPlus : null,
                            child: Icon(Icons.add, size: 20, color: iconColor),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SizedBox(
              height: _buttonHeight,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onGo,
                  borderRadius: BorderRadius.circular(_buttonRadius),
                  child: Ink(
                    decoration: BoxDecoration(
                      color: isDark ? null : AppColors.brand100,
                      gradient: isDark ? AppPalette.gradient600 : null,
                      borderRadius: BorderRadius.circular(_buttonRadius),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SvgPicture.asset(
                          ResIcons.homeCart,
                          width: 20,
                          height: 20,
                          fit: BoxFit.contain,
                          colorFilter: ColorFilter.mode(
                            goForeground,
                            BlendMode.srcIn,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Flexible(
                          child: Text(
                            'product.go_to_cart'.tr(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              height: 1,
                              color: goForeground,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UnavailableHint extends StatelessWidget {
  const _UnavailableHint({
    required this.messageKey,
  });

  final String messageKey;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 32,
            color: palette.subtitle,
          ),
          const SizedBox(height: 8),
          Text(
            messageKey.tr(),
            textAlign: TextAlign.center,
            textHeightBehavior: _textHeightBehavior,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              height: 1.4,
              color: palette.subtitle,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductReviewsTab extends ConsumerStatefulWidget {
  const _ProductReviewsTab({required this.product});

  final HomeProductItem product;

  @override
  ConsumerState<_ProductReviewsTab> createState() => _ProductReviewsTabState();
}

class _ProductReviewsTabState extends ConsumerState<_ProductReviewsTab> {
  static const _previewLimit = 3;

  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    if (product.usePlaceholderContent) {
      return _buildList(
        reviews: product.displayReviews,
        hasMore: false,
        isLoadingMore: false,
        onSeeMore: () => setState(() => _expanded = true),
      );
    }

    final reviewsAsync = ref.watch(productReviewsProvider(product.id));

    if (reviewsAsync.isLoading && !reviewsAsync.hasValue) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: SizedBox(
          height: 220,
          child: PageLoadingShimmer.list(
            itemCount: 2,
            itemHeight: 88,
            padding: EdgeInsets.zero,
          ),
        ),
      );
    }

    if (reviewsAsync.hasError && !reviewsAsync.hasValue) {
      return _ProductReviewsEmptyState(
        onRetry: () => ref.invalidate(productReviewsProvider(product.id)),
      );
    }

    final result = reviewsAsync.asData?.value;
    if (result == null || result.reviews.isEmpty) {
      return const _UnavailableHint(messageKey: 'product.no_reviews');
    }

    final reviews = result.reviews
        .map(mapAppProductReviewToItem)
        .toList(growable: false);

    return _buildList(
      reviews: reviews,
      hasMore: result.hasMore,
      isLoadingMore: result.isLoadingMore,
      onSeeMore: () async {
        if (!_expanded) {
          setState(() => _expanded = true);
        }
        if (result.hasMore) {
          final ok = await ref
              .read(productReviewsProvider(product.id).notifier)
              .loadMore();
          if (!ok && context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('auth.request_failed'.tr())),
            );
          }
        }
      },
    );
  }

  Widget _buildList({
    required List<ProductReviewItem> reviews,
    required bool hasMore,
    required bool isLoadingMore,
    required VoidCallback onSeeMore,
  }) {
    if (reviews.isEmpty) {
      return const _UnavailableHint(messageKey: 'product.no_reviews');
    }

    final showAll = _expanded || reviews.length <= _previewLimit;
    final visible =
        showAll ? reviews : reviews.take(_previewLimit).toList(growable: false);
    final showSeeMore = (!showAll && reviews.length > _previewLimit) || hasMore;

    return Column(
      children: [
        _ProductReviewsList(
          reviews: visible,
        ),
        if (visible.isNotEmpty) const SizedBox(height: 16),
        _reviewsExtras(
          product: widget.product,
          showSeeMoreButton: showSeeMore,
          isLoadingMore: isLoadingMore,
          onSeeMore: onSeeMore,
        ),
      ],
    );
  }

  Widget _reviewsExtras({
    required HomeProductItem product,
    required bool showSeeMoreButton,
    required bool isLoadingMore,
    required VoidCallback? onSeeMore,
  }) {
    return Column(
      children: [
        if (showSeeMoreButton) ...[
          AppPrimaryButton(
            label: isLoadingMore ? null : 'product.review_see_more'.tr(),
            onPressed: isLoadingMore ? null : onSeeMore,
            enabled: !isLoadingMore,
            height: 48,
            fontSize: 16,
            child: isLoadingMore
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : null,
          ),
        ],
      ],
    );
  }
}

class _ProductReviewsEmptyState extends StatelessWidget {
  const _ProductReviewsEmptyState({
    this.onRetry,
  });

  final VoidCallback? onRetry;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: 40,
            color: palette.subtitle,
          ),
          const SizedBox(height: 12),
          Text(
            'product.reviews_unavailable_title'.tr(),
            textAlign: TextAlign.center,
            textHeightBehavior: _textHeightBehavior,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              height: 1.3,
              color: AppBottomSheetTheme.bodyTextColor(context),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'product.reviews_unavailable_subtitle'.tr(),
            textAlign: TextAlign.center,
            textHeightBehavior: _textHeightBehavior,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              height: 1.4,
              color: palette.subtitle,
            ),
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 16),
            TextButton(
              onPressed: onRetry,
              child: Text('product.reviews_retry'.tr()),
            ),
          ],
        ],
      ),
    );
  }
}

class _ProductReviewsList extends StatelessWidget {
  const _ProductReviewsList({
    required this.reviews,
  });

  final List<ProductReviewItem> reviews;

  @override
  Widget build(BuildContext context) {
    if (reviews.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        for (var i = 0; i < reviews.length; i++) ...[
          if (i > 0) const SizedBox(height: 8),
          _ProductReviewCard(review: reviews[i]),
        ],
      ],
    );
  }
}

class _ProductReviewCard extends StatelessWidget {
  const _ProductReviewCard({
    required this.review,
  });

  final ProductReviewItem review;

  static const _accentColor = Color(0xFFC09360);
  static const _cardRadius = 30.0;
  static const _purchaseBadgeColor = Color(0xFF34C759);

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppBottomSheetTheme.cardBackgroundColor(context),
        borderRadius: BorderRadius.circular(_cardRadius),
        border: Border.all(
          color: AppBottomSheetTheme.reviewCardBorderColor(context),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor:
                    AppBottomSheetTheme.reviewAvatarBackground(context),
                backgroundImage: _avatarImage(review.authorAvatarUrl),
                child: _avatarImage(review.authorAvatarUrl) == null
                    ? Icon(
                        Icons.person,
                        size: 22,
                        color: AppBottomSheetTheme.reviewAvatarIconColor(context),
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.authorName.isNotEmpty
                          ? review.authorName
                          : 'product.reviewer'.tr(),
                      textHeightBehavior: _textHeightBehavior,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0,
                        height: 1.2,
                        color: palette.title,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          review.rating.toStringAsFixed(1),
                          textHeightBehavior: _textHeightBehavior,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0,
                            height: 1,
                            color: AppBottomSheetTheme.bodyTextColor(context),
                          ),
                        ),
                        const SizedBox(width: 6),
                        ...List.generate(5, (index) {
                          final isFilled = index < review.rating;
                          return Padding(
                            padding: EdgeInsets.only(left: index == 0 ? 0 : 2),
                            child: Icon(
                              Icons.star_rounded,
                              size: 16,
                              color: isFilled
                                  ? _accentColor
                                  : context.palette.border,
                            ),
                          );
                        }),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            review.usesTranslationKey
                ? review.displayText.tr()
                : review.displayText,
            textHeightBehavior: _textHeightBehavior,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w400,
              letterSpacing: 0,
              height: 1.4,
              color: AppBottomSheetTheme.bodyTextColor(context),
            ),
          ),
          if (review.imagePaths.isNotEmpty) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                for (var i = 0; i < review.imagePaths.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => ProductImageViewerSheet.show(
                      context: context,
                      images: review.imagePaths,
                      initialIndex: i,
                      heroScope: 'review-${identityHashCode(review)}',
                    ),
                    child: Hero(
                      tag: ProductImageViewerSheet.heroTag(
                        'review-${identityHashCode(review)}',
                        review.imagePaths[i],
                        i,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: _buildReviewImage(context, review.imagePaths[i]),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
          if (review.verifiedPurchase) ...[
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppBottomSheetTheme.reviewPurchaseBadgeBackground(
                    context,
                  ),
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.check_circle,
                      size: 16,
                      color: _purchaseBadgeColor,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'product.review_purchased'.tr(),
                      textHeightBehavior: _textHeightBehavior,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        letterSpacing: 0,
                        height: 1,
                        color: _purchaseBadgeColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  ImageProvider? _avatarImage(String? url) {
    final trimmed = url?.trim() ?? '';
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return CachedNetworkImageProvider(trimmed);
    }
    return null;
  }

  Widget _buildReviewImage(BuildContext context, String path) {
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return CachedNetworkImage(
        imageUrl: path,
        width: 131,
        height: 97,
        fit: BoxFit.cover,
        memCacheWidth: NetworkImageCache.pixels(context, 131),
        maxWidthDiskCache: NetworkImageCache.pixels(context, 131),
        placeholder: (_, __) => Image.asset(
          ResImages.product1,
          width: 131,
          height: 97,
          fit: BoxFit.cover,
        ),
        errorWidget: (_, __, ___) => Image.asset(
          ResImages.product1,
          width: 131,
          height: 97,
          fit: BoxFit.cover,
        ),
      );
    }

    return Image.asset(
      path,
      width: 131,
      height: 97,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => Image.asset(
        ResImages.product1,
        width: 131,
        height: 97,
        fit: BoxFit.cover,
      ),
    );
  }
}

class _ProductTariffPrice extends ConsumerStatefulWidget {
  const _ProductTariffPrice({
    required this.startPrice,
    this.silverPrice,
    this.goldPrice,
  });

  final int startPrice;
  final int? silverPrice;
  final int? goldPrice;

  static const _tiers = [
    UserStatusKind.start,
    UserStatusKind.silver,
    UserStatusKind.gold,
  ];

  @override
  ConsumerState<_ProductTariffPrice> createState() =>
      _ProductTariffPriceState();
}

class _ProductTariffPriceState extends ConsumerState<_ProductTariffPrice> {
  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  late final PageController _controller;
  late int _currentIndex;
  bool _userSwiped = false;

  @override
  void initState() {
    super.initState();
    _currentIndex = _pageIndexFor(
      ref.read(userStatusProvider).asData?.value?.kind,
    );
    _controller = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  int _pageIndexFor(UserStatusKind? kind) {
    return switch (kind) {
      UserStatusKind.silver => 1,
      UserStatusKind.gold => 2,
      _ => 0,
    };
  }

  int _priceFor(UserStatusKind kind, List<LoyaltyTier> tiers) {
    final explicit = switch (kind) {
      UserStatusKind.silver => widget.silverPrice,
      UserStatusKind.gold => widget.goldPrice,
      _ => widget.startPrice,
    };
    if (explicit != null && explicit > 0) return explicit;

    final percent = _discountPercent(kind, tiers);
    if (percent <= 0) return widget.startPrice;
    return (widget.startPrice * (1 - percent / 100)).round();
  }

  double _discountPercent(UserStatusKind kind, List<LoyaltyTier> tiers) {
    for (final tier in tiers) {
      if (tier.kind == kind) return tier.discountPercent;
    }
    return 0;
  }

  String _tierName(UserStatusKind kind, List<LoyaltyTier> tiers) {
    for (final tier in tiers) {
      if (tier.kind == kind && tier.name.trim().isNotEmpty) {
        return tier.name.trim();
      }
    }

    return switch (kind) {
      UserStatusKind.silver => 'home.status_silver'.tr(),
      UserStatusKind.gold => 'home.status_gold'.tr(),
      _ => 'home.status_start'.tr(),
    };
  }

  String _subtitle({
    required UserStatusKind kind,
    required UserStatusKind userKind,
    required List<LoyaltyTier> tiers,
  }) {
    final name = _tierName(kind, tiers);
    final isCurrent = kind == userKind ||
        (kind == UserStatusKind.start &&
            (userKind == UserStatusKind.unknown));
    if (!isCurrent) return name;
    return '$name · ${'product.your_tariff'.tr()}';
  }

  static String _formatPrice(int value) {
    final text = value.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < text.length; i++) {
      if (i > 0 && (text.length - i) % 3 == 0) {
        buffer.write(' ');
      }
      buffer.write(text[i]);
    }
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tiers =
        ref.watch(loyaltyTiersProvider).asData?.value ?? const <LoyaltyTier>[];
    final userKind = ref.watch(userStatusProvider).asData?.value?.kind ??
        UserStatusKind.start;

    ref.listen(userStatusProvider, (previous, next) {
      if (_userSwiped) return;
      final kind = next.asData?.value?.kind;
      if (kind == null || kind == UserStatusKind.unknown) return;
      final target = _pageIndexFor(kind);
      if (!_controller.hasClients || target == _currentIndex) return;
      _controller.animateToPage(
        target,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
      );
    });

    return Column(
      children: [
        SizedBox(
          height: 68,
          child: PageView.builder(
            controller: _controller,
            itemCount: _ProductTariffPrice._tiers.length,
            onPageChanged: (index) {
              setState(() {
                _currentIndex = index;
                _userSwiped = true;
              });
            },
            itemBuilder: (context, index) {
              final kind = _ProductTariffPrice._tiers[index];
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${_formatPrice(_priceFor(kind, tiers))} UZS',
                    textAlign: TextAlign.center,
                    textHeightBehavior: _textHeightBehavior,
                    style: AppTextStyles.h4.copyWith(
                      color: AppColors.brand100,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _subtitle(
                      kind: kind,
                      userKind: userKind,
                      tiers: tiers,
                    ),
                    textAlign: TextAlign.center,
                    textHeightBehavior: _textHeightBehavior,
                    style: AppTextStyles.caption.copyWith(
                      color: palette.subtitle,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        _ProductImageDots(
          count: _ProductTariffPrice._tiers.length,
          activeIndex: _currentIndex,
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.child});

  final Widget child;

  static const cardRadius = 30.0;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppBottomSheetTheme.cardBackgroundColor(context),
        borderRadius: BorderRadius.circular(cardRadius),
      ),
      child: child,
    );
  }
}

/// Product hero — image + title in one card, no border between them.
class _ProductTitleCard extends StatelessWidget {
  const _ProductTitleCard({required this.title});

  final String title;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context) {
    if (title.isEmpty) return const SizedBox.shrink();

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppBottomSheetTheme.cardBackgroundColor(context),
        borderRadius: BorderRadius.circular(_SectionCard.cardRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          title,
          textHeightBehavior: _textHeightBehavior,
          style: AppTextStyles.h4.copyWith(color: context.palette.title),
        ),
      ),
    );
  }
}

class _ProductImageHeaderDelegate extends SliverPersistentHeaderDelegate {
  _ProductImageHeaderDelegate({
    required this.height,
    required this.pageController,
    required this.images,
    required this.currentImageIndex,
    required this.showIndicator,
    required this.onPageChanged,
    required this.onImageTap,
    required this.imageBuilder,
    required this.heroScope,
  });

  final double height;
  final PageController pageController;
  final List<String> images;
  final int currentImageIndex;
  final bool showIndicator;
  final ValueChanged<int> onPageChanged;
  final void Function(int index)? onImageTap;
  final Widget Function(String path) imageBuilder;
  final String heroScope;

  @override
  double get maxExtent => height;

  @override
  double get minExtent => 0;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final remaining = height - shrinkOffset;
    if (remaining < 1) return const SizedBox.shrink();

    final t = (shrinkOffset / height).clamp(0.0, 1.0);
    final fade = 1 -
        Curves.easeOutCubic.transform(((t - 0.72) / 0.28).clamp(0.0, 1.0));

    return ClipRRect(
      borderRadius: BorderRadius.circular(_SectionCard.cardRadius),
      child: Opacity(
        opacity: fade,
        child: Stack(
          fit: StackFit.expand,
          children: [
            PageView.builder(
              controller: pageController,
              itemCount: images.isEmpty ? 1 : images.length,
              onPageChanged: onPageChanged,
              itemBuilder: (context, index) {
                final path = images.isEmpty ? '' : images[index];
                final image = images.isEmpty
                    ? const SizedBox.shrink()
                    : Hero(
                        tag: ProductImageViewerSheet.heroTag(
                          heroScope,
                          path,
                          index,
                        ),
                        child: imageBuilder(path),
                      );
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onImageTap == null ? null : () => onImageTap!(index),
                  child: ProductImageBackdrop(child: image),
                );
              },
            ),
            if (showIndicator)
              Positioned(
                left: 0,
                right: 0,
                bottom: 12,
                child: Center(
                  child: _ProductImageDots(
                    count: images.length,
                    activeIndex: currentImageIndex,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _ProductImageHeaderDelegate oldDelegate) {
    return oldDelegate.currentImageIndex != currentImageIndex ||
        oldDelegate.showIndicator != showIndicator ||
        oldDelegate.images.length != images.length ||
        oldDelegate.height != height;
  }
}

class _DetailPinnedBar extends StatelessWidget {
  const _DetailPinnedBar({
    required this.reveal,
    required this.title,
    required this.topPadding,
    required this.backColor,
    required this.actions,
  });

  final double reveal;
  final String title;
  final double topPadding;
  final Color backColor;
  final Widget actions;

  static const _barContentHeight = 56.0;
  static const _barBottomGap = 8.0;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context) {
    final barColor = context.palette.background;

    return SizedBox(
      width: double.infinity,
      height: topPadding + _barContentHeight + _barBottomGap,
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: ColoredBox(
                color: barColor.withValues(alpha: reveal),
              ),
            ),
          ),
          Positioned(
            top: topPadding,
            left: 16,
            right: 16,
            height: _barContentHeight,
            child: Row(
              children: [
                AppBackButton(
                  onPressed: () => context.pop(),
                  color: backColor,
                ),
                Expanded(
                  child: IgnorePointer(
                    ignoring: reveal < 0.05,
                    child: Opacity(
                      opacity: reveal,
                      child: Transform.translate(
                        offset: Offset(0, (1 - reveal) * 10),
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textHeightBehavior: _textHeightBehavior,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            height: 1.1,
                            color: context.palette.title,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                actions,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductStatsRow extends ConsumerWidget {
  const _ProductStatsRow({
    required this.remaining,
    required this.purchased,
    required this.productId,
    required this.productKey,
  });

  final int remaining;
  final int purchased;
  final int? productId;
  final String productKey;

  int _inCartCount(WidgetRef ref) {
    final id = productId;
    final remote = ref.watch(remoteCartProvider).asData?.value;
    if (id != null && id > 0 && remote != null) {
      return remote.items
          .where((item) => item.productId == id)
          .fold(0, (sum, item) => sum + item.quantity);
    }

    return ref.watch(cartItemsProvider).where((item) {
      if (item.productId == productKey) return true;
      return id != null && item.productId == '$id';
    }).fold(0, (sum, item) => sum + item.quantity);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final isDark = AppBottomSheetTheme.isDark(context);
    final inCart = _inCartCount(ref);

    const remainingAccent = Color(0xFF34C759);
    const cartAccent = Color(0xFF6B8AFF);
    const boughtAccent = Color(0xFFFF6B6B);
    final remainingColor = isDark ? remainingAccent : const Color(0xFF2E9E44);
    final cartColor = isDark ? cartAccent : const Color(0xFF4C6EF5);
    final textColor = isDark ? AppColors.grey300 : palette.subtitle;

    return Row(
      children: [
        Expanded(
          child: _StatItem(
            icon: Icon(
              Icons.check_rounded,
              size: 20,
              color: remainingColor,
            ),
            accent: remainingColor,
            label: 'product.remaining'.tr(),
            value: 'product.pcs_count'.tr(namedArgs: {'count': '$remaining'}),
            textColor: textColor,
          ),
        ),
        Expanded(
          child: _StatItem(
            icon: SvgPicture.asset(
              ResIcons.statsBasket,
              width: 20,
              height: 18,
              colorFilter: ColorFilter.mode(cartColor, BlendMode.srcIn),
            ),
            accent: cartColor,
            label: 'product.in_cart_label'.tr(),
            value: 'product.pcs_count'.tr(namedArgs: {'count': '$inCart'}),
            textColor: textColor,
          ),
        ),
        Expanded(
          child: _StatItem(
            icon: SvgPicture.asset(
              ResIcons.boughtUsers,
              width: 20,
              height: 16,
              colorFilter: const ColorFilter.mode(
                boughtAccent,
                BlendMode.srcIn,
              ),
            ),
            accent: boughtAccent,
            label: 'product.bought'.tr(),
            value: 'product.pcs_count'.tr(namedArgs: {'count': '$purchased'}),
            textColor: textColor,
          ),
        ),
      ],
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.icon,
    required this.accent,
    required this.label,
    required this.value,
    required this.textColor,
  });

  final Widget icon;
  final Color accent;
  final String label;
  final String value;
  final Color textColor;

  static const iconSize = 36.0;
  static const iconRadius = 10.0;
  static const iconTextGap = 8.0;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context) {
    final isDark = AppBottomSheetTheme.isDark(context);

    return Row(
      children: [
        Container(
          width: iconSize,
          height: iconSize,
          decoration: BoxDecoration(
            color: accent.withValues(alpha: isDark ? 0.22 : 0.12),
            borderRadius: BorderRadius.circular(iconRadius),
          ),
          alignment: Alignment.center,
          child: icon,
        ),
        const SizedBox(width: iconTextGap),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textHeightBehavior: _textHeightBehavior,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0,
                  height: 1.2,
                  color: textColor,
                ),
              ),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textHeightBehavior: _textHeightBehavior,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0,
                  height: 1.2,
                  color: textColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProductImageDots extends StatelessWidget {
  const _ProductImageDots({
    required this.count,
    required this.activeIndex,
  });

  final int count;
  final int activeIndex;

  @override
  Widget build(BuildContext context) {
    final isDark = AppBottomSheetTheme.isDark(context);
    final activeColor = isDark ? Colors.white : Colors.black;
    final inactiveColor = isDark
        ? Colors.white.withValues(alpha: 0.28)
        : Colors.black.withValues(alpha: 0.18);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(count, (index) {
        final isActive = index == activeIndex;
        return Padding(
          padding: EdgeInsets.only(left: index == 0 ? 0 : 6),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            width: isActive ? 18 : 8,
            height: 6,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(100),
              color: isActive ? activeColor : inactiveColor,
            ),
          ),
        );
      }),
    );
  }
}

/// One characteristic: `Label ········ Value` when it fits on one line,
/// otherwise the label above and the value below, wrapped (never cut off).
/// Very long values show the first lines and a «Подробнее» link.
class _SpecEntry {
  const _SpecEntry({required this.label, required this.value});

  final String label;
  final String value;
}

/// Product characteristics as a two-column table: a fixed label column on
/// the left, the value on the right. Both wrap — nothing is cut off. Values
/// longer than [_SpecValueState.collapsedMaxLines] lines fold behind
/// «Подробнее».
class _SpecsTable extends StatelessWidget {
  const _SpecsTable({required this.rows});

  final List<_SpecEntry> rows;

  static const _radius = 16.0;
  static const _rowPadding = EdgeInsets.symmetric(horizontal: 14, vertical: 12);
  static const _columnGap = 12.0;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final lineColor = isDark
        ? Colors.white.withValues(alpha: 0.10)
        : AppColors.grey200;
    final stripeColor = isDark
        ? Colors.white.withValues(alpha: 0.04)
        : AppColors.grey100.withValues(alpha: 0.6);

    return LayoutBuilder(
      builder: (context, constraints) {
        final innerWidth = constraints.maxWidth - _rowPadding.horizontal;
        // ~40% for the label keeps short values on one line while long
        // labels («Форма выпуска», «Поверхности») still fit in 1–2 lines.
        final labelWidth = (innerWidth * 0.4).clamp(96.0, 170.0);
        final valueWidth = innerWidth - labelWidth - _columnGap;

        return DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(_radius),
            border: Border.all(color: lineColor),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(_radius - 1),
            child: Column(
              children: [
                for (var i = 0; i < rows.length; i++)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: i.isOdd ? stripeColor : null,
                      border: i == 0
                          ? null
                          : Border(top: BorderSide(color: lineColor)),
                    ),
                    child: Padding(
                      padding: _rowPadding,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: labelWidth,
                            child: Text(
                              rows[i].label,
                              style: AppTextStyles.caption.copyWith(
                                height: 1.35,
                                color: context.palette.subtitle,
                              ),
                            ),
                          ),
                          const SizedBox(width: _columnGap),
                          Expanded(
                            child: _SpecValue(
                              value: rows[i].value,
                              maxWidth: valueWidth,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SpecValue extends StatefulWidget {
  const _SpecValue({required this.value, required this.maxWidth});

  final String value;
  final double maxWidth;

  @override
  State<_SpecValue> createState() => _SpecValueState();
}

class _SpecValueState extends State<_SpecValue> {
  static const collapsedMaxLines = 4;

  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final style = DefaultTextStyle.of(context).style.merge(
          AppTextStyles.caption.copyWith(
            height: 1.35,
            fontWeight: FontWeight.w500,
            color: context.palette.title,
          ),
        );

    // Measure with the user's font size so the fold matches what is drawn.
    final painter = TextPainter(
      text: TextSpan(text: widget.value, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: collapsedMaxLines,
    )..layout(maxWidth: widget.maxWidth.clamp(1.0, double.infinity));
    final isLong = painter.didExceedMaxLines;
    painter.dispose();
    final collapsed = isLong && !_expanded;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: Text(
            widget.value,
            maxLines: collapsed ? collapsedMaxLines : null,
            overflow: collapsed ? TextOverflow.ellipsis : null,
            style: style,
          ),
        ),
        if (isLong)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                (_expanded ? 'product.spec_less' : 'product.spec_more').tr(),
                style: style.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AuthTheme.linkColor(context),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

List<HomeProductItem> _productsExcept(
  List<HomeProductItem> items,
  Set<String> excluded,
) {
  return [
    for (final item in items)
      if (item.id.isNotEmpty && !excluded.contains(item.id)) item,
  ];
}
