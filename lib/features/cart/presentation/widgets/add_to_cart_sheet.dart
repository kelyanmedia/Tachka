import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/images/network_image_cache.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../app/router/app_navigator.dart';
import '../../../../app/theme/app_assets.dart';
import '../../../../app/theme/app_bottom_sheet_theme.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../auth/presentation/providers/auth_session_provider.dart';
import '../../../categories/presentation/widgets/category_name_chip.dart';
import '../../../home/presentation/models/home_models.dart';
import '../../../home/presentation/widgets/product_image_backdrop.dart';
import '../../../products/presentation/mappers/product_mapper.dart';
import '../../../products/presentation/providers/product_detail_provider.dart';
import '../actions/require_cart_auth.dart';
import '../providers/cart_provider.dart';
import 'cart_added_toast.dart';

class AddToCartSheet extends ConsumerStatefulWidget {
  const AddToCartSheet({
    super.key,
    required this.product,
  });

  final HomeProductItem product;

  static const borderRadius = AppBottomSheetTheme.borderRadius;

  static Future<void> show(HomeProductItem product) async {
    final context = rootNavigatorKey.currentContext;
    if (context == null) return;

    final isGuest = ProviderScope.containerOf(context, listen: false)
        .read(authSessionProvider)
        .isGuest;
    if (isGuest) {
      await openLoginForGuest(context);
      return;
    }

    if (!context.mounted) return;
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddToCartSheet(product: product),
    );
  }

  @override
  ConsumerState<AddToCartSheet> createState() => _AddToCartSheetState();
}

class _AddToCartSheetState extends ConsumerState<AddToCartSheet> {
  static const _priceColor = Color(0xFFC09360);
  static const _actionRadius = 24.0;
  static const _actionHeight = 56.0;
  static const _productImageWidth = 110.0;
  static const _productImageHeight = 104.0;
  static const _productImageRadius = 24.0;
  static const _quantityWidth = 155.0;
  static const _quantityPadding = EdgeInsets.fromLTRB(16, 4, 16, 4);
  static const _addButtonIconSize = 20.0;
  static const _addButtonContentGap = 12.0;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  int _selectedVolumeIndex = 0;
  int _quantity = 1;
  bool _isAdding = false;

  @override
  void initState() {
    super.initState();
    refreshCachedProductDetail(ref, widget.product.id);
  }

  String _formatPrice(int value) {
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

  bool _isNetworkImage(String path) {
    return path.startsWith('http://') || path.startsWith('https://');
  }

  HomeProductItem _resolvedProduct() {
    final detailAsync = ref.watch(productDetailProvider(widget.product.id));
    return detailAsync.maybeWhen(
      data: (appProduct) => mapAppProductToHomeItem(
        appProduct,
        languageCode: context.locale.languageCode,
      ),
      orElse: () => widget.product,
    );
  }

  Widget _buildProductImage(String path) {
    Widget image;
    if (_isNetworkImage(path)) {
      image = CachedNetworkImage(
        imageUrl: path,
        width: _productImageWidth,
        height: _productImageHeight,
        fit: BoxFit.contain,
        memCacheWidth: NetworkImageCache.pixels(context, _productImageWidth),
        maxWidthDiskCache: NetworkImageCache.pixels(context, _productImageWidth),
        placeholder: (_, _) => const SizedBox.shrink(),
        errorWidget: (_, _, _) => const SizedBox.shrink(),
      );
    } else {
      image = Image.asset(
        path,
        width: _productImageWidth,
        height: _productImageHeight,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => const SizedBox.shrink(),
      );
    }

    return SizedBox(
      width: _productImageWidth,
      height: _productImageHeight,
      child: ProductImageBackdrop(
        backgroundColor: Colors.transparent,
        logoSize: 48,
        child: image,
      ),
    );
  }

  void _decrementQuantity() {
    if (_quantity <= 1) return;
    setState(() => _quantity--);
  }

  void _incrementQuantity() {
    setState(() => _quantity++);
  }

  Future<void> _onAddToCart(HomeProductItem product) async {
    if (_isAdding) return;
    setState(() => _isAdding = true);

    final allowed = await requireCartAuth(context, ref, closeModal: true);
    if (!allowed || !mounted) {
      if (mounted) setState(() => _isAdding = false);
      return;
    }

    try {
      await addProductToCart(
        ref,
        product: product,
        quantity: _quantity,
        volumeIndex: _selectedVolumeIndex,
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
        setState(() => _isAdding = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final detailAsync = ref.watch(productDetailProvider(widget.product.id));
    final product = _resolvedProduct();
    final volumeOptions = product.volumeLabels.isNotEmpty
        ? product.volumeLabels
        : product.volumes
            .map((volume) => '$volume ${'home.ml'.tr()}')
            .toList();
    final selectedVolumeIndex = volumeOptions.isEmpty
        ? 0
        : _selectedVolumeIndex.clamp(0, volumeOptions.length - 1);
    final canSubmit = !detailAsync.isLoading && !_isAdding;

    return SizedBox(
      width: double.infinity,
      child: DecoratedBox(
        decoration: AppBottomSheetTheme.sheetDecoration(context),
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 20, 16, bottomPadding + 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(_productImageRadius),
                    child: product.imagePaths.isNotEmpty
                        ? _buildProductImage(product.imagePaths.first)
                        : const SizedBox(
                            width: _productImageWidth,
                            height: _productImageHeight,
                            child: ProductImageBackdrop(
                              backgroundColor: Colors.transparent,
                              logoSize: 48,
                              child: SizedBox.shrink(),
                            ),
                          ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textHeightBehavior: _textHeightBehavior,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0,
                            height: 1.2,
                            color: palette.title,
                          ),
                        ),
                        if (product.subtitle.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            product.subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textHeightBehavior: _textHeightBehavior,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              letterSpacing: 0,
                              height: 1.2,
                              color: palette.title,
                            ),
                          ),
                        ],
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${_formatPrice(product.price)} UZS',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textHeightBehavior: _textHeightBehavior,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  letterSpacing: 0,
                                  height: 1,
                                  color: AppBottomSheetTheme.isDark(context)
                                      ? palette.price
                                      : _priceColor,
                                ),
                              ),
                            ),
                            if (product.oldPrice > product.price) ...[
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _formatPrice(product.oldPrice),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textHeightBehavior: _textHeightBehavior,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w400,
                                    letterSpacing: -0.24,
                                    height: 1,
                                    decoration: TextDecoration.lineThrough,
                                    decorationColor: palette.subtitle,
                                    color: palette.subtitle,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (detailAsync.isLoading) ...[
                const SizedBox(height: 20),
                const Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              ] else ...[
                if (volumeOptions.length > 1) ...[
                  const SizedBox(height: 20),
                  Text(
                    'home.volume'.tr(),
                    textHeightBehavior: _textHeightBehavior,
                    style: AppTextStyles.h4.copyWith(
                      color: AppBottomSheetTheme.isDark(context)
                          ? context.palette.title
                          : AppColors.black,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: List.generate(volumeOptions.length, (index) {
                      return CategoryNameChip(
                        label: volumeOptions[index],
                        isSelected: index == selectedVolumeIndex,
                        hugContent: true,
                        onTap: () {
                          if (index == _selectedVolumeIndex) return;
                          setState(() {
                            _selectedVolumeIndex = index;
                            _quantity = 1;
                          });
                        },
                      );
                    }),
                  ),
                ],
                const SizedBox(height: 20),
                Row(
                  children: [
                    Container(
                      width: _quantityWidth,
                      height: _actionHeight,
                      padding: _quantityPadding,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: AppBottomSheetTheme.isDark(context)
                              ? AppBottomSheetTheme.quantityBorderColor
                              : AppColors.grey200,
                          width: 1,
                        ),
                        borderRadius: BorderRadius.circular(_actionRadius),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _QuantityButton(
                            icon: Icons.remove,
                            onTap: _decrementQuantity,
                            iconColor: AppBottomSheetTheme.isDark(context)
                                ? AppBottomSheetTheme.quantityIconColor
                                : palette.title,
                          ),
                          Text(
                            '$_quantity',
                            textAlign: TextAlign.center,
                            textHeightBehavior: _textHeightBehavior,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0,
                              height: 1,
                              color: AppBottomSheetTheme.isDark(context)
                                  ? AppBottomSheetTheme.quantityTextColor
                                  : palette.title,
                            ),
                          ),
                          _QuantityButton(
                            icon: Icons.add,
                            onTap: _incrementQuantity,
                            iconColor: AppBottomSheetTheme.isDark(context)
                                ? AppBottomSheetTheme.quantityIconColor
                                : palette.title,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: _actionHeight,
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: canSubmit
                                ? () => _onAddToCart(product)
                                : () {},
                            borderRadius:
                                BorderRadius.circular(_actionRadius),
                            child: Ink(
                              decoration: BoxDecoration(
                                color: _priceColor,
                                borderRadius:
                                    BorderRadius.circular(_actionRadius),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 10,
                                ),
                                child: _isAdding
                                    ? const Center(
                                        child: SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        ),
                                      )
                                    : Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Flexible(
                                            child: Text(
                                              'home.add_to_cart'.tr(),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              textAlign: TextAlign.center,
                                              textHeightBehavior:
                                                  _textHeightBehavior,
                                              style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w400,
                                                letterSpacing: 0,
                                                height: 1,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(
                                            width: _addButtonContentGap,
                                          ),
                                          SvgPicture.asset(
                                            ResIcons.homeCart,
                                            width: _addButtonIconSize,
                                            height: _addButtonIconSize,
                                            fit: BoxFit.contain,
                                            color: Colors.white,
                                          ),
                                        ],
                                      ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _QuantityButton extends StatelessWidget {
  const _QuantityButton({
    required this.icon,
    required this.onTap,
    required this.iconColor,
  });

  final IconData icon;
  final VoidCallback onTap;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(
        _AddToCartSheetState._actionRadius,
      ),
      child: Icon(icon, size: 20, color: iconColor),
    );
  }
}
