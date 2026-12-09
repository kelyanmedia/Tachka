import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_assets.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_primary_button.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/images/network_image_cache.dart';
import '../../../../core/widgets/app_back_arrow.dart';
import '../../../../app/router/route_names.dart';
import '../../../../core/widgets/tap_area.dart';
import '../../../checkout/presentation/models/status_checkout_args.dart';
import '../../../cart/presentation/widgets/cart_item_card.dart';
import '../../../config/data/models/remote_app_config.dart';
import '../../../config/presentation/providers/remote_config_provider.dart';
import '../../../user_status/data/models/user_status.dart';
import '../../data/models/loyalty_tier.dart';
import 'status_screen.dart';

class StatusPurchaseScreen extends ConsumerStatefulWidget {
  const StatusPurchaseScreen({
    super.key,
    required this.tier,
  });

  final LoyaltyTier tier;

  static const horizontalPadding = 16.0;
  static const cardRadius = 20.0;
  static const heroImageHeight = 160.0;
  static const checkboxSize = 22.0;
  static const accent = Color(0xFFC09360);

  @override
  ConsumerState<StatusPurchaseScreen> createState() =>
      _StatusPurchaseScreenState();
}

class _StatusPurchaseScreenState extends ConsumerState<StatusPurchaseScreen> {
  late int? _selectedTariffId;
  RemotePaymentMethod? _selectedPaymentMethod;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  void initState() {
    super.initState();
    _selectedTariffId =
        widget.tier.defaultTariff?.id ??
        (widget.tier.tariffs.isEmpty ? null : widget.tier.tariffs.first.id);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final topPadding = MediaQuery.paddingOf(context).top;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final tier = widget.tier;
    final asset = statusImageForKind(tier.kind);
    final statusName = _tierDisplayName(tier);
    final offer = tier.description.trim().isNotEmpty
        ? tier.description.trim()
        : 'loyalty.tier_discount_hint'.tr(
            namedArgs: {'percent': _formatPercent(tier.discountPercent)},
          );
    final cardColor = palette.surface;
    final paymentMethods = _statusPaymentMethods(
      ref.watch(remoteConfigProvider).asData?.value?.paymentMethods ?? const [],
    );
    final selectedPaymentMethod = _effectivePaymentMethod(paymentMethods);

    return Scaffold(
      backgroundColor: context.scaffoldFill,
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              StatusPurchaseScreen.horizontalPadding,
              topPadding + 8,
              StatusPurchaseScreen.horizontalPadding,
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
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                StatusPurchaseScreen.horizontalPadding,
                12,
                StatusPurchaseScreen.horizontalPadding,
                16,
              ),
              children: [
                _Card(
                  color: cardColor,
                  child: Column(
                    children: [
                      SizedBox(
                        height: StatusPurchaseScreen.heroImageHeight,
                        width: double.infinity,
                        child: asset == null
                            ? const SizedBox.shrink()
                            : Image.asset(asset, fit: BoxFit.contain),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'loyalty.status_label'.tr(),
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
                      Text(
                        statusName,
                        textHeightBehavior: _textHeightBehavior,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0,
                          height: 1.1,
                          color: palette.title,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _Card(
                  color: cardColor,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'loyalty.offer_label'.tr(),
                        textHeightBehavior: _textHeightBehavior,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0,
                          height: 1.2,
                          color: palette.title,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        offer,
                        textHeightBehavior: _textHeightBehavior,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          letterSpacing: 0,
                          height: 1.35,
                          color: isDark
                              ? const Color(0xFFB0B0B0)
                              : palette.subtitle,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _Card(
                  color: cardColor,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'loyalty.tariffs_label'.tr(),
                        textHeightBehavior: _textHeightBehavior,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0,
                          height: 1.2,
                          color: palette.title,
                        ),
                      ),
                      if (tier.tariffs.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Text(
                            'loyalty.tiers_empty'.tr(),
                            style: TextStyle(
                              fontSize: 14,
                              color: palette.subtitle,
                            ),
                          ),
                        )
                      else
                        for (final tariff in tier.tariffs) ...[
                          const SizedBox(height: 14),
                          _TariffRow(
                            label: _tariffLabel(tariff),
                            price: _tariffPrice(tariff),
                            selected: tariff.id == _selectedTariffId,
                            onTap: () => setState(
                              () => _selectedTariffId = tariff.id,
                            ),
                          ),
                        ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _Card(
                  color: cardColor,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'payment.payment_method'.tr(),
                        textHeightBehavior: _textHeightBehavior,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0,
                          height: 1.2,
                          color: palette.title,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          for (var index = 0;
                              index < paymentMethods.length;
                              index++) ...[
                            if (index > 0) const SizedBox(width: 24),
                            _StatusPaymentOption(
                              method: paymentMethods[index],
                              isSelected: selectedPaymentMethod?.code ==
                                  paymentMethods[index].code,
                              onTap: () => setState(
                                () => _selectedPaymentMethod =
                                    paymentMethods[index],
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
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              StatusPurchaseScreen.horizontalPadding,
              8,
              StatusPurchaseScreen.horizontalPadding,
              bottomPadding + 16,
            ),
            child: AppPrimaryButton(
              label: 'loyalty.buy'.tr(),
              height: 52,
              fontSize: 16,
              fontWeight: FontWeight.w500,
              enabled: tier.tariffs.isNotEmpty,
              backgroundColor: isDark
                  ? null
                  : AppPalette.primaryButtonGradientEnd,
              foregroundColor: Colors.black,
              onPressed: _onBuy,
            ),
          ),
        ],
      ),
    );
  }

  List<RemotePaymentMethod> _statusPaymentMethods(
    List<RemotePaymentMethod> fromApi,
  ) {
    RemotePaymentMethod resolve(String key, String fallbackLabel) {
      for (final method in fromApi) {
        final haystack = '${method.code} ${method.label}'.toLowerCase();
        if (haystack.contains(key)) {
          return method;
        }
      }
      return RemotePaymentMethod(code: key, label: fallbackLabel);
    }

    return [
      resolve('click', 'Click'),
      resolve('payme', 'Payme'),
    ];
  }

  RemotePaymentMethod? _effectivePaymentMethod(
    List<RemotePaymentMethod> methods,
  ) {
    if (methods.isEmpty) return null;

    final selected = _selectedPaymentMethod;
    if (selected != null &&
        methods.any((method) => method.code == selected.code)) {
      return selected;
    }

    return methods.first;
  }

  void _onBuy() {
    FocusScope.of(context).unfocus();

    LoyaltyTariff? tariff;
    for (final item in widget.tier.tariffs) {
      if (item.id == _selectedTariffId) {
        tariff = item;
        break;
      }
    }
    tariff ??= widget.tier.defaultTariff;
    if (tariff == null) return;

    final paymentMethods = _statusPaymentMethods(
      ref.read(remoteConfigProvider).asData?.value.paymentMethods ?? const [],
    );
    final payment = _effectivePaymentMethod(paymentMethods);
    final currency = tariff.price.currency.trim();

    context.push(
      RouteNames.checkout,
      extra: StatusCheckoutArgs(
        tierId: widget.tier.id,
        tariffId: tariff.id,
        title: _tierDisplayName(widget.tier),
        amount: tariff.price.amountValue,
        currency: currency.isEmpty ? 'UZS' : currency,
        paymentMethodCode: payment?.code ?? '',
      ),
    );
  }

  String _tierDisplayName(LoyaltyTier tier) {
    final name = tier.name.trim();
    if (name.isNotEmpty) return name;
    return switch (tier.kind) {
      UserStatusKind.start => 'home.status_start'.tr(),
      UserStatusKind.silver => 'home.status_silver'.tr(),
      UserStatusKind.gold => 'home.status_gold'.tr(),
      UserStatusKind.unknown => '',
    };
  }

  String _tariffLabel(LoyaltyTariff tariff) {
    if (tariff.label.trim().isNotEmpty) return tariff.label.trim();
    return tariff.period.trim();
  }

  String _tariffPrice(LoyaltyTariff tariff) {
    final formatted = tariff.price.formatted.trim();
    if (formatted.isNotEmpty && formatted != '0') {
      final currency = tariff.price.currency.trim();
      if (formatted.toUpperCase().contains(currency.toUpperCase())) {
        return formatted;
      }
      return '$formatted $currency';
    }
    return '${CartItemCard.formatPrice(tariff.price.amountValue)} '
        '${tariff.price.currency}';
  }

  String _formatPercent(double value) {
    if (value == value.roundToDouble()) {
      return '${value.toInt()}%';
    }
    return '${value.toString().replaceAll(RegExp(r'\.?0+$'), '')}%';
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.color,
    required this.child,
  });

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(StatusPurchaseScreen.cardRadius),
      ),
      child: child,
    );
  }
}

class _TariffRow extends StatelessWidget {
  const _TariffRow({
    required this.label,
    required this.price,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String price;
  final bool selected;
  final VoidCallback onTap;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return TapArea(
      onTap: onTap,
      child: Row(
        children: [
          _Checkbox(selected: selected),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              textHeightBehavior: _textHeightBehavior,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                letterSpacing: 0,
                height: 1.2,
                color: palette.title,
              ),
            ),
          ),
          Text(
            price,
            textHeightBehavior: _textHeightBehavior,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              letterSpacing: 0,
              height: 1.2,
              color: StatusPurchaseScreen.accent,
            ),
          ),
        ],
      ),
    );
  }
}

class _Checkbox extends StatelessWidget {
  const _Checkbox({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: StatusPurchaseScreen.checkboxSize,
      height: StatusPurchaseScreen.checkboxSize,
      decoration: BoxDecoration(
        color: selected ? StatusPurchaseScreen.accent : Colors.transparent,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: selected ? StatusPurchaseScreen.accent : palette.border,
          width: 1.5,
        ),
      ),
      child: selected
          ? const Icon(
              Icons.check_rounded,
              size: 16,
              color: Colors.black,
            )
          : null,
    );
  }
}

class _StatusPaymentOption extends StatelessWidget {
  const _StatusPaymentOption({
    required this.method,
    required this.isSelected,
    required this.onTap,
  });

  final RemotePaymentMethod method;
  final bool isSelected;
  final VoidCallback onTap;

  static const _radioSize = 20.0;
  static const _innerGap = 8.0;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedAccent =
        isDark ? AppPalette.gradient600Start : StatusPurchaseScreen.accent;
    final localLogo = _localLogoAsset(method);
    final networkLogo = AppConfig.resolveMediaUrl(method.logoUrl);
    final hasNetworkLogo = networkLogo.startsWith('http://') ||
        networkLogo.startsWith('https://');

    Widget logo;
    if (localLogo != null) {
      logo = Image.asset(
        localLogo,
        height: 24,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
      );
    } else if (hasNetworkLogo) {
      logo = CachedNetworkImage(
        imageUrl: networkLogo,
        height: 24,
        fit: BoxFit.contain,
        memCacheWidth: NetworkImageCache.pixels(context, 120),
        maxWidthDiskCache: NetworkImageCache.pixels(context, 120),
        errorWidget: (_, _, _) => _label(context),
      );
    } else {
      logo = _label(context);
    }

    return TapArea(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: _radioSize,
            height: _radioSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? selectedAccent : context.palette.border,
                width: isSelected ? 2 : 1,
              ),
            ),
            child: isSelected
                ? Center(
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: selectedAccent,
                      ),
                    ),
                  )
                : null,
          ),
          const SizedBox(width: _innerGap),
          logo,
        ],
      ),
    );
  }

  String? _localLogoAsset(RemotePaymentMethod method) {
    final haystack = '${method.code} ${method.label}'.toLowerCase();
    if (haystack.contains('payme')) return ResImages.payme;
    if (haystack.contains('click')) return ResImages.click;
    return null;
  }

  Widget _label(BuildContext context) {
    return Text(
      method.label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1,
        color: context.palette.subtitle,
      ),
    );
  }
}
