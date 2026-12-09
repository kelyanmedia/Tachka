import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_primary_button.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/widgets/app_back_arrow.dart';
import '../../../../core/widgets/figma_effect100_surface.dart';
import '../../../../core/widgets/section_arrow_icon.dart';
import '../../../../core/widgets/tap_area.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../../cart/presentation/widgets/cart_item_card.dart';
import '../../../orders/presentation/providers/create_order_provider.dart';
import '../models/payment_result_payload.dart';
import '../widgets/checkout_price_row.dart';
import '../widgets/checkout_section_card.dart';

class PaymentCompletedScreen extends ConsumerStatefulWidget {
  const PaymentCompletedScreen({
    super.key,
    required this.payload,
  });

  final PaymentResultPayload payload;

  static const headerBorderRadius = 12.0;
  static const bottomPanelTopRadius = 40.0;
  static const bottomPanelPadding = 24.0;
  static const bottomPanelButtonRadius = 100.0;
  /// Figma button cover — Opacity/Opacity 10: `#000000` @ 10%.
  static const darkCoverFill = Color.fromRGBO(0, 0, 0, 0.10);
  static const contentPadding = 16.0;
  static const accentColor = Color(0xFFC09360);
  static const failureColor = Color(0xFFE53935);
  static const failureIconBackgroundLight = Color(0xFFFCE8E8);
  static const successIconSize = 80.0;
  static const headerToSuccessIconGap = 100.0;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  ConsumerState<PaymentCompletedScreen> createState() =>
      _PaymentCompletedScreenState();
}

class _PaymentCompletedScreenState extends ConsumerState<PaymentCompletedScreen>
    with WidgetsBindingObserver {
  PaymentResultPayload? _resolved;
  bool _checking = false;

  PaymentResultPayload get payload => _resolved ?? widget.payload;

  @override
  void initState() {
    super.initState();
    if (widget.payload.paymentId != null) {
      WidgetsBinding.instance.addObserver(this);
    }
  }

  @override
  void dispose() {
    if (widget.payload.paymentId != null) {
      WidgetsBinding.instance.removeObserver(this);
    }
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshPayment();
    }
  }

  Future<void> _refreshPayment() async {
    final id = widget.payload.paymentId;
    if (id == null || _checking || !payload.awaitingConfirmation) return;

    setState(() => _checking = true);
    try {
      final payment = await fetchOrderPayment(
        ref,
        paymentId: id,
        accessToken: widget.payload.accessToken,
      );
      if (!mounted || payment.isPending) return;

      setState(() {
        _resolved = widget.payload.copyWith(
          isSuccess: payment.isPaid,
          awaitingConfirmation: false,
          paymentStatus: payment.statusLabel,
          paymentMethod: payment.providerLabel.trim().isNotEmpty
              ? payment.providerLabel
              : widget.payload.paymentMethod,
        );
      });
    } catch (_) {
      // Stay on the pending screen so the user can return from the bank again.
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final topPadding = MediaQuery.paddingOf(context).top;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final isPending = payload.awaitingConfirmation;
    final isSuccess = payload.isSuccess && !isPending;

    return Scaffold(
        backgroundColor: context.scaffoldFill,
        body: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(4, topPadding + 4, 16, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  AppBackButton(
                    onPressed: () => context.pop(),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'payment.title'.tr(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textHeightBehavior: PaymentCompletedScreen._textHeightBehavior,
                      style: AppTextStyles.h4.copyWith(
                        color: palette.title,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(
                  top: PaymentCompletedScreen.headerToSuccessIconGap,
                  bottom: 24,
                ),
                child: Column(
                  children: [
                    Container(
                      width: PaymentCompletedScreen.successIconSize,
                      height: PaymentCompletedScreen.successIconSize,
                      decoration: BoxDecoration(
                        color: isPending
                            ? (isDark
                                ? AppColors.grey800
                                : AppColors.grey100)
                            : isSuccess
                            ? (isDark
                                ? AppPalette.gradient600Start
                                : PaymentCompletedScreen.accentColor)
                            : PaymentCompletedScreen.failureIconBackgroundLight,
                        shape: BoxShape.circle,
                      ),
                      child: isPending
                          ? Padding(
                              padding: const EdgeInsets.all(22),
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: isDark
                                    ? AppPalette.gradient600Start
                                    : PaymentCompletedScreen.accentColor,
                              ),
                            )
                          : Icon(
                              isSuccess
                                  ? Icons.check_rounded
                                  : Icons.close_rounded,
                              color: isSuccess
                                  ? (isDark ? AppColors.black : AppColors.white)
                                  : PaymentCompletedScreen.failureColor,
                              size: 36,
                            ),
                    ),
                    const SizedBox(height: 24),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Text(
                        isPending
                            ? 'payment.pending_title'.tr()
                            : isSuccess
                            ? 'payment.success_title'.tr()
                            : 'payment.failure_title'.tr(),
                        textAlign: TextAlign.center,
                        textHeightBehavior: PaymentCompletedScreen._textHeightBehavior,
                        style: AppTextStyles.h3.copyWith(
                          color: palette.title,
                        ),
                      ),
                    ),
                    if (isPending || !isSuccess) ...[
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Text(
                          isPending
                              ? 'payment.pending_subtitle'.tr()
                              : 'payment.failure_subtitle'.tr(),
                          textAlign: TextAlign.center,
                          textHeightBehavior: PaymentCompletedScreen._textHeightBehavior,
                          style: AppTextStyles.caption.copyWith(
                            fontWeight: FontWeight.w400,
                            height: 1.2,
                            color: AppColors.grey500,
                          ),
                        ),
                      ),
                    ],
                    if (isSuccess || isPending) ...[
                      const SizedBox(height: 24),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: PaymentCompletedScreen.contentPadding,
                        ),
                        child: CheckoutSectionCard(
                          radius: CheckoutSectionCard.summaryCardRadius,
                          child: Column(
                            children: [
                              CheckoutPriceRow(
                                label: 'payment.order_number'.tr(),
                                value: payload.orderNumber ?? '',
                              ),
                              const SizedBox(height: 12),
                              CheckoutPriceRow(
                                label: 'payment.amount'.tr(),
                                value:
                                    '${CartItemCard.formatPrice(payload.amount ?? 0)} UZS',
                              ),
                              const SizedBox(height: 12),
                              CheckoutPriceRow(
                                label: 'payment.payment_method'.tr(),
                                value: payload.paymentMethod ?? '',
                              ),
                              const SizedBox(height: 12),
                              CheckoutPriceRow(
                                label: 'payment.date'.tr(),
                                value: _formatDate(payload.date),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: PaymentCompletedScreen.contentPadding,
                        ),
                        child: TapArea(
                          onTap: payload.orderNumber == null
                              ? null
                              : () => context.push(
                                    RouteNames.orderDetailPath(
                                      payload.orderNumber!,
                                    ),
                                  ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'payment.ordered_items'.tr(),
                                  textHeightBehavior: PaymentCompletedScreen._textHeightBehavior,
                                  style: AppTextStyles.h4.copyWith(
                                    color: isDark
                                        ? palette.title
                                        : AppColors.black,
                                  ),
                                ),
                              ),
                              SectionArrowIcon(
                                color: isDark
                                    ? palette.title
                                    : AppColors.black,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            FigmaEffect100Surface(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(PaymentCompletedScreen.bottomPanelTopRadius),
                topRight: Radius.circular(PaymentCompletedScreen.bottomPanelTopRadius),
              ),
              fill: isDark ? PaymentCompletedScreen.darkCoverFill : FigmaEffect100.lightFill,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  PaymentCompletedScreen.bottomPanelPadding,
                  PaymentCompletedScreen.bottomPanelPadding,
                  PaymentCompletedScreen.bottomPanelPadding,
                  bottomPadding + PaymentCompletedScreen.bottomPanelPadding,
                ),
                child: AppPrimaryButton(
                  label: isPending
                      ? 'payment.check_status'.tr()
                      : isSuccess
                      ? 'payment.back_to_home'.tr()
                      : 'payment.try_again'.tr(),
                  enabled: !_checking,
                  onPressed: () => _onPrimaryAction(context, ref, isSuccess),
                  height: 56,
                  radius: PaymentCompletedScreen.bottomPanelButtonRadius,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';
    return DateFormat('dd.MM.yyyy, HH:mm').format(date);
  }

  void _onPrimaryAction(BuildContext context, WidgetRef ref, bool isSuccess) {
    if (payload.awaitingConfirmation) {
      _refreshPayment();
      return;
    }

    if (isSuccess) {
      ref.read(cartItemsProvider.notifier).state = [];
      unawaited(clearCartAfterOrder(ref));
      context.go(RouteNames.home);
      return;
    }

    context.pop();
  }
}
