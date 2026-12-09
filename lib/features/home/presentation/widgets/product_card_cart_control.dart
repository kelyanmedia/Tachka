import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../app/theme/app_assets.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/widgets/common_effect_surface.dart';
import '../../../../core/widgets/tap_area.dart';
import '../../../cart/presentation/actions/require_cart_auth.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../../cart/presentation/providers/remote_cart_provider.dart';
import '../../../cart/presentation/widgets/add_to_cart_sheet.dart';
import '../../../cart/presentation/widgets/cart_added_toast.dart';
import '../models/home_models.dart';
import 'home_product_card.dart';

class ProductCardCartControl extends ConsumerStatefulWidget {
  const ProductCardCartControl({
    super.key,
    required this.product,
    this.title,
    this.roundAdd = false,
  });

  final HomeProductItem product;
  final Widget? title;
  final bool roundAdd;

  @override
  ConsumerState<ProductCardCartControl> createState() =>
      _ProductCardCartControlState();
}

class _ProductCardCartControlState
    extends ConsumerState<ProductCardCartControl> {
  static const _stepperRadius = 100.0;

  bool _busy = false;

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } on CartAuthRequiredException {
      if (!mounted) return;
      await openLoginForGuest(context);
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
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _onAddPressed() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final allowed = await requireCartAuth(context, ref);
      if (!allowed || !mounted) return;

      if (widget.product.hasVolumeChoice) {
        await AddToCartSheet.show(widget.product);
        return;
      }

      showCartAddedToast();
      await addProductToCart(
        ref,
        product: widget.product,
        quantity: 1,
      );
    } on CartAuthRequiredException {
      if (!mounted) return;
      await openLoginForGuest(context);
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
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _increment(int itemId, int quantity) async {
    await _run(() async {
      await updateRemoteCartItemQuantity(
        ref,
        itemId: itemId,
        quantity: quantity + 1,
      );
    });
  }

  Future<void> _decrement(int itemId, int quantity) async {
    await _run(() async {
      await updateRemoteCartItemQuantity(
        ref,
        itemId: itemId,
        quantity: quantity - 1,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final canPurchase = product.isAvailableForSale;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cart = ref.watch(remoteCartProvider).asData?.value;
    final line = product.hasVolumeChoice
        ? null
        : remoteCartLineForProduct(cart, product);
    final quantity = line?.quantity ?? 0;

    final buttonSize = widget.roundAdd ? 32.0 : HomeProductCard.addButtonSize;
    final buttonRadius = widget.roundAdd ? 16.0 : HomeProductCard.addButtonRadius;

    if (!canPurchase) {
      return _withTitle(
        _AddButton(
          canPurchase: false,
          isDark: isDark,
          size: buttonSize,
          radius: buttonRadius,
          onTap: null,
        ),
      );
    }

    if (!product.hasVolumeChoice && quantity > 0 && line != null) {
      final stepper = GestureDetector(
        onTap: () {},
        behavior: HitTestBehavior.opaque,
        child: _QuantityStepper(
          quantity: quantity,
          enabled: true,
          isDark: isDark,
          onMinus: () => _decrement(line.id, quantity),
          onPlus: () => _increment(line.id, quantity),
        ),
      );
      if (widget.roundAdd && widget.title != null) {
        return _withTitle(
          SizedBox(width: 96, height: buttonSize, child: stepper),
        );
      }
      return stepper;
    }

    return _withTitle(
      _AddButton(
        canPurchase: true,
        isDark: isDark,
        size: buttonSize,
        radius: buttonRadius,
        onTap: _busy ? null : _onAddPressed,
      ),
    );
  }

  Widget _withTitle(Widget button) {
    final title = widget.title;
    if (title == null) return button;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(child: title),
        const SizedBox(width: 8),
        button,
      ],
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({
    required this.canPurchase,
    required this.isDark,
    required this.size,
    required this.radius,
    required this.onTap,
  });

  final bool canPurchase;
  final bool isDark;
  final double size;
  final double radius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final BoxDecoration decoration;
    if (!canPurchase) {
      decoration = BoxDecoration(
        color: const Color(0xFFA0A0A0),
        borderRadius: BorderRadius.circular(radius),
      );
    } else if (isDark) {
      decoration = BoxDecoration(
        gradient: AppPalette.gradient600,
        borderRadius: BorderRadius.circular(radius),
      );
    } else {
      decoration = BoxDecoration(
        color: AppColors.brand100,
        borderRadius: BorderRadius.circular(radius),
      );
    }

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: size,
        height: size,
        decoration: decoration,
        padding: const EdgeInsets.all(HomeProductCard.addButtonPadding),
        alignment: Alignment.center,
        child: canPurchase
            ? Icon(
                Icons.add,
                color: isDark
                    ? AppPalette.primaryButtonTextColor
                    : AppColors.white,
                size: 20,
              )
            : SvgPicture.asset(
                ResIcons.basketUnavailable,
                width: 14,
                height: 17,
              ),
      ),
    );
  }
}

class _QuantityStepper extends StatelessWidget {
  const _QuantityStepper({
    required this.quantity,
    required this.enabled,
    required this.isDark,
    required this.onMinus,
    required this.onPlus,
  });

  final int quantity;
  final bool enabled;
  final bool isDark;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  @override
  Widget build(BuildContext context) {
    final iconColor = isDark ? AppColors.white : AppColors.black;
    final textColor = isDark ? AppColors.white : AppColors.black;

    return SizedBox(
      height: HomeProductCard.addButtonSize,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(
          _ProductCardCartControlState._stepperRadius,
        ),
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
                  borderRadius: _ProductCardCartControlState._stepperRadius,
                ),
              ),
            ] else
              DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(
                    _ProductCardCartControlState._stepperRadius,
                  ),
                  border: Border.all(color: AppColors.grey200),
                ),
              ),
            Row(
              children: [
                Expanded(
                  child: TapArea(
                    onTap: enabled ? onMinus : null,
                    child: Icon(Icons.remove, size: 20, color: iconColor),
                  ),
                ),
                Text(
                  '$quantity',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    height: 1,
                    color: textColor,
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
    );
  }
}
