import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/router/app_navigator.dart';
import '../../../../app/theme/app_bottom_sheet_theme.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../core/widgets/page_loading_shimmer.dart';
import '../../../cart/presentation/widgets/cart_item_card.dart';
import '../../../user_status/data/models/user_status.dart';
import '../../data/models/loyalty_status.dart';
import '../providers/loyalty_tiers_provider.dart';

class LoyaltyTiersSheet extends ConsumerWidget {
  const LoyaltyTiersSheet({super.key});

  static const accentColor = Color(0xFFC09360);

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  static Future<void> show([BuildContext? context]) {
    final ctx = context ?? rootNavigatorKey.currentContext;
    if (ctx == null || !ctx.mounted) return Future.value();

    return showModalBottomSheet<void>(
      context: ctx,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.5),
      builder: (_) => const LoyaltyTiersSheet(),
    );
  }

  String _kindLabel(UserStatusKind kind) {
    return switch (kind) {
      UserStatusKind.start => 'home.status_start'.tr(),
      UserStatusKind.silver => 'home.status_silver'.tr(),
      UserStatusKind.gold => 'home.status_gold'.tr(),
      UserStatusKind.unknown => '',
    };
  }

  String _tierTitle(LoyaltyStatusTier tier) {
    if (tier.name.isNotEmpty) return tier.name;
    return _kindLabel(tier.kind);
  }

  String? _subscriptionLine(LoyaltySubscription subscription) {
    if (!subscription.isActive) {
      return 'loyalty.subscription_inactive'.tr();
    }

    final expiresAt = subscription.expiresAt;
    if (expiresAt == null) {
      return 'loyalty.subscription_active'.tr();
    }

    return 'loyalty.subscription_until'.tr(
      namedArgs: {'date': DateFormat('dd.MM.yyyy').format(expiresAt)},
    );
  }

  Widget _currentStatusCard(
    BuildContext context,
    WidgetRef ref,
    AppPalette palette,
  ) {
    final statusAsync = ref.watch(loyaltyStatusProvider);

    return statusAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.only(bottom: 16),
        child: PageLoadingShimmer.list(
          itemCount: 1,
          itemHeight: 88,
          padding: EdgeInsets.zero,
        ),
      ),
      error: (_, _) => const SizedBox.shrink(),
      data: (status) {
        if (status == null) return const SizedBox.shrink();

        final title = _tierTitle(status.tier);
        if (title.isEmpty) return const SizedBox.shrink();

        final discount = status.effectiveDiscountPercent;
        final subscriptionLine = _subscriptionLine(status.subscription);

        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppBottomSheetTheme.fieldColor(context),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: accentColor.withValues(alpha: 0.55),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'loyalty.current_status'.tr(),
                  textHeightBehavior: _textHeightBehavior,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: palette.subtitle,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        textHeightBehavior: _textHeightBehavior,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: palette.title,
                        ),
                      ),
                    ),
                    if (discount > 0)
                      Text(
                        'loyalty.discount_percent'.tr(
                          namedArgs: {
                            'percent': discount == discount.roundToDouble()
                                ? discount.toInt().toString()
                                : discount.toString(),
                          },
                        ),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: accentColor,
                        ),
                      ),
                  ],
                ),
                if (subscriptionLine != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    subscriptionLine,
                    textHeightBehavior: _textHeightBehavior,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: palette.subtitle,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final tiersAsync = ref.watch(loyaltyTiersProvider);

    return SizedBox(
      width: double.infinity,
      child: DecoratedBox(
        decoration: AppBottomSheetTheme.sheetDecoration(context),
        child: SafeArea(
          top: false,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.75,
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 20, 16, bottomPadding + 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'loyalty.tiers_title'.tr(),
                          textHeightBehavior: _textHeightBehavior,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0,
                            height: 1.2,
                            color: palette.title,
                          ),
                        ),
                      ),
                      AppBottomSheetTheme.closeButton(context),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'loyalty.tiers_subtitle'.tr(),
                    textHeightBehavior: _textHeightBehavior,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: palette.subtitle,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _currentStatusCard(context, ref, palette),
                  Flexible(
                    child: tiersAsync.when(
                      loading: () => const PageLoadingShimmer.list(
                        itemCount: 2,
                        itemHeight: 120,
                        padding: EdgeInsets.symmetric(vertical: 8),
                      ),
                      error: (error, stackTrace) => Center(
                        child: IconButton(
                          onPressed: () =>
                              ref.invalidate(loyaltyTiersProvider),
                          icon: Icon(
                            Icons.refresh_rounded,
                            color: palette.title,
                          ),
                        ),
                      ),
                      data: (tiers) {
                        if (tiers.isEmpty) {
                          return Center(
                            child: Text(
                              'loyalty.tiers_empty'.tr(),
                              style: TextStyle(color: palette.subtitle),
                            ),
                          );
                        }

                        return ListView.separated(
                          shrinkWrap: true,
                          itemCount: tiers.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final tier = tiers[index];
                            final title = tier.name.isNotEmpty
                                ? tier.name
                                : _kindLabel(tier.kind);
                            final tariff = tier.defaultTariff;
                            final priceText = tariff == null
                                ? null
                                : (tariff.price.formatted.isNotEmpty
                                    ? '${tariff.price.formatted} ${tariff.price.currency}'
                                    : '${CartItemCard.formatPrice(tariff.price.amountValue)} ${tariff.price.currency}');

                            return Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppBottomSheetTheme.fieldColor(context),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: accentColor.withValues(alpha: 0.35),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          title,
                                          textHeightBehavior:
                                              _textHeightBehavior,
                                          style: TextStyle(
                                            fontSize: 17,
                                            fontWeight: FontWeight.w600,
                                            color: palette.title,
                                          ),
                                        ),
                                      ),
                                      if (tier.discountPercent > 0)
                                        Text(
                                          'loyalty.discount_percent'.tr(
                                            namedArgs: {
                                              'percent': tier.discountPercent ==
                                                      tier.discountPercent
                                                          .roundToDouble()
                                                  ? tier.discountPercent
                                                      .toInt()
                                                      .toString()
                                                  : tier.discountPercent
                                                      .toString(),
                                            },
                                          ),
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w600,
                                            color: accentColor,
                                          ),
                                        ),
                                    ],
                                  ),
                                  if (tier.description.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Text(
                                      tier.description,
                                      textHeightBehavior: _textHeightBehavior,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w400,
                                        color: palette.subtitle,
                                      ),
                                    ),
                                  ],
                                  if (priceText != null) ...[
                                    const SizedBox(height: 10),
                                    Text(
                                      tariff!.label.isNotEmpty
                                          ? '${tariff.label}: $priceText'
                                          : priceText,
                                      textHeightBehavior: _textHeightBehavior,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: palette.title,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
