import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/app_back_arrow.dart';
import '../../../../core/widgets/app_shimmer.dart';
import '../../../../core/widgets/page_loading_shimmer.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_assets.dart';
import '../../../../app/theme/app_primary_button.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../core/widgets/tap_area.dart';
import '../../../user_status/data/models/user_status.dart';
import '../../../user_status/presentation/providers/user_status_provider.dart';
import '../../data/models/loyalty_status.dart';
import '../../data/models/loyalty_tier.dart';
import '../providers/loyalty_tiers_provider.dart';

class StatusScreen extends ConsumerWidget {
  const StatusScreen({super.key});

  static const horizontalPadding = 16.0;
  static const heroImageHeight = 200.0;
  static const cardRadius = 20.0;
  static const cardImageWidth = 110.0;
  static const cardImageHeight = 72.0;
  static const buyButtonWidth = 100.0;
  static const buyButtonHeight = 31.0;
  static const buyButtonFontSize = 16.0;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final topPadding = MediaQuery.paddingOf(context).top;
    final loyaltyStatusAsync = ref.watch(loyaltyStatusProvider);
    final userStatusAsync = ref.watch(userStatusProvider);
    final tiersAsync = ref.watch(loyaltyTiersProvider);

    return Scaffold(
      backgroundColor: context.scaffoldFill,
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              topPadding + 8,
              horizontalPadding,
              16,
            ),
            child: Row(
              children: [
                AppBackButton(
                  onPressed: () => context.pop(),
                ),
                Expanded(
                  child: Text(
                    'loyalty.screen_title'.tr(),
                    textHeightBehavior: _textHeightBehavior,
                    style: TextStyle(
                      fontSize: 18,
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
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(loyaltyStatusProvider);
                ref.invalidate(loyaltyTiersProvider);
                ref.invalidate(userStatusProvider);
                await Future.wait([
                  ref.read(loyaltyStatusProvider.future),
                  ref.read(loyaltyTiersProvider.future),
                  ref.read(userStatusProvider.future),
                ]);
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  horizontalPadding,
                  8,
                  horizontalPadding,
                  32,
                ),
                children: [
                  _CurrentStatusHero(
                    loyaltyStatus: loyaltyStatusAsync.asData?.value,
                    userStatus: userStatusAsync.asData?.value,
                    isLoading: loyaltyStatusAsync.isLoading &&
                        userStatusAsync.isLoading,
                  ),
                  const SizedBox(height: 24),
                  tiersAsync.when(
                    loading: () => const PageLoadingShimmer.list(
                      itemCount: 2,
                      itemHeight: 180,
                      padding: EdgeInsets.symmetric(vertical: 8),
                    ),
                    error: (_, _) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Text(
                        'loyalty.tiers_empty'.tr(),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: palette.subtitle,
                        ),
                      ),
                    ),
                    data: (tiers) {
                      var purchasable = tiers
                          .where(
                            (tier) =>
                                tier.isPurchasable &&
                                tier.kind != UserStatusKind.start,
                          )
                          .toList(growable: false);

                      if (purchasable.isEmpty) {
                        purchasable = tiers
                            .where(
                              (tier) =>
                                  tier.kind == UserStatusKind.silver ||
                                  tier.kind == UserStatusKind.gold,
                            )
                            .toList(growable: false);
                      }

                      if (purchasable.isEmpty) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 24),
                          child: Text(
                            'loyalty.tiers_empty'.tr(),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: palette.subtitle,
                            ),
                          ),
                        );
                      }

                      return Column(
                        children: [
                          for (var i = 0; i < purchasable.length; i++) ...[
                            if (i > 0) const SizedBox(height: 12),
                            _StatusTierCard(
                              tier: purchasable[i],
                              onBuy: () => context.push(
                                RouteNames.statusPurchase,
                                extra: purchasable[i],
                              ),
                            ),
                          ],
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CurrentStatusHero extends StatelessWidget {
  const _CurrentStatusHero({
    required this.loyaltyStatus,
    required this.userStatus,
    required this.isLoading,
  });

  final LoyaltyStatus? loyaltyStatus;
  final UserStatus? userStatus;
  final bool isLoading;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final kind = _resolveKind();
    final asset = statusImageForKind(kind);
    final statusLine = _statusLine();

    return Column(
      children: [
        SizedBox(
          height: StatusScreen.heroImageHeight,
          width: double.infinity,
          child: asset == null
              ? const SizedBox.shrink()
              : Image.asset(
                  asset,
                  fit: BoxFit.contain,
                ),
        ),
        const SizedBox(height: 12),
        Text(
          '${'loyalty.current_status'.tr()}:',
          textHeightBehavior: _textHeightBehavior,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            letterSpacing: 0,
            height: 1.2,
            color: palette.subtitle,
          ),
        ),
        const SizedBox(height: 6),
        if (isLoading && statusLine.isEmpty)
          const AppShimmer(
            child: ShimmerBox(width: 140, height: 22, borderRadius: 8),
          )
        else
          Text(
            statusLine.isEmpty ? '—' : statusLine,
            textAlign: TextAlign.center,
            textHeightBehavior: _textHeightBehavior,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              letterSpacing: 0,
              height: 1.1,
              color: palette.title,
            ),
          ),
      ],
    );
  }

  UserStatusKind _resolveKind() {
    final fromLoyalty = loyaltyStatus?.tier.kind;
    if (fromLoyalty != null && fromLoyalty != UserStatusKind.unknown) {
      return fromLoyalty;
    }
    final fromUser = userStatus?.kind;
    if (fromUser != null && fromUser != UserStatusKind.unknown) {
      return fromUser;
    }
    return UserStatusKind.unknown;
  }

  String _statusLine() {
    final loyalty = loyaltyStatus;
    if (loyalty != null) {
      final name = _tierDisplayName(
        kind: loyalty.tier.kind,
        name: loyalty.tier.name,
      );
      final percent = _formatPercent(loyalty.effectiveDiscountPercent);
      if (name.isNotEmpty) {
        return '$name-$percent';
      }
    }

    final user = userStatus;
    if (user != null && user.kind != UserStatusKind.unknown) {
      final name = _tierDisplayName(kind: user.kind, name: user.label);
      return '$name-0%';
    }

    return '';
  }

}

class _StatusTierCard extends StatelessWidget {
  const _StatusTierCard({
    required this.tier,
    required this.onBuy,
  });

  final LoyaltyTier tier;
  final VoidCallback onBuy;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final asset = statusImageForKind(tier.kind);
    final title = _tierCardTitle(tier);
    final description = tier.description.trim().isNotEmpty
        ? tier.description.trim()
        : _defaultDescription(tier);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(StatusScreen.cardRadius),
        border: isDark
            ? null
            : Border.all(color: palette.border.withValues(alpha: 0.8)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: StatusScreen.cardImageWidth,
            height: StatusScreen.cardImageHeight,
            child: asset == null
                ? const SizedBox.shrink()
                : Image.asset(
                    asset,
                    fit: BoxFit.contain,
                    alignment: Alignment.centerLeft,
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  textHeightBehavior: _textHeightBehavior,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0,
                    height: 1.2,
                    color: palette.title,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  textHeightBehavior: _textHeightBehavior,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    letterSpacing: 0,
                    height: 1.35,
                    color: isDark
                        ? const Color(0xFFB0B0B0)
                        : palette.subtitle,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: StatusScreen.buyButtonWidth,
                  child: AppPrimaryButton(
                    label: 'loyalty.buy'.tr(),
                    fullWidth: true,
                    height: StatusScreen.buyButtonHeight,
                    fontSize: StatusScreen.buyButtonFontSize,
                    fontWeight: FontWeight.w500,
                    padding: EdgeInsets.zero,
                    backgroundColor: isDark
                        ? null
                        : AppPalette.primaryButtonGradientEnd,
                    foregroundColor: Colors.black,
                    onPressed: onBuy,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _defaultDescription(LoyaltyTier tier) {
    final percent = _formatPercent(tier.discountPercent);
    return 'loyalty.tier_discount_hint'.tr(namedArgs: {'percent': percent});
  }
}

String? statusImageForKind(UserStatusKind kind) {
  return switch (kind) {
    UserStatusKind.start => ResImages.statusStart,
    UserStatusKind.silver => ResImages.statusSilver,
    UserStatusKind.gold => ResImages.statusGold,
    UserStatusKind.unknown => null,
  };
}

String _tierDisplayName({
  required UserStatusKind kind,
  required String name,
}) {
  final trimmed = name.trim();
  if (trimmed.isNotEmpty) return trimmed;

  return switch (kind) {
    UserStatusKind.start => 'home.status_start'.tr(),
    UserStatusKind.silver => 'home.status_silver'.tr(),
    UserStatusKind.gold => 'home.status_gold'.tr(),
    UserStatusKind.unknown => '',
  };
}

String _tierCardTitle(LoyaltyTier tier) {
  final name = _tierDisplayName(kind: tier.kind, name: tier.name);
  if (name.contains('%')) return name;
  return '$name - ${_formatPercent(tier.discountPercent)}';
}

String _formatPercent(double value) {
  if (value == value.roundToDouble()) {
    return '${value.toInt()}%';
  }
  return '${value.toString().replaceAll(RegExp(r'\.?0+$'), '')}%';
}
