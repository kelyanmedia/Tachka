import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_assets.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_primary_button.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/widgets/app_back_arrow.dart';
import '../../../../core/widgets/page_loading_shimmer.dart';
import '../../../../core/widgets/app_gradient_text.dart';
import '../../../../core/widgets/tap_area.dart';
import '../../../auth/presentation/theme/auth_theme.dart';
import '../../../auth/presentation/widgets/circle_widget_surface.dart';
import '../../../checkout/presentation/models/selected_map_location.dart';
import '../../../checkout/presentation/pages/map_picker_screen.dart';
import '../../../orders/presentation/utils/address_geocoder.dart';
import '../models/delivery_address.dart';
import '../providers/delivery_addresses_provider.dart';
import '../widgets/address_details_sheet.dart';

class MyAddressesScreen extends ConsumerStatefulWidget {
  const MyAddressesScreen({super.key});

  static const horizontalPadding = 16.0;
  static const sectionSpacing = 24.0;
  static const fieldHeight = 56.0;
  static const fieldRadius = 12.0;
  static const fieldPaddingH = 16.0;
  static const fieldToActionGap = 16.0;
  static const actionButtonSize = AuthTheme.circleWidgetSize;
  static const actionButtonRadius = AuthTheme.primaryButtonRadius;
  static const bottomPanelTopRadius = 40.0;
  static const bottomPanelPadding = 16.0;
  static const saveButtonHeight = 56.0;
  static const saveButtonRadius = 24.0;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  ConsumerState<MyAddressesScreen> createState() => _MyAddressesScreenState();
}

class _MyAddressesScreenState extends ConsumerState<MyAddressesScreen> {
  var _isBusy = false;

  List<DeliveryAddress> _visibleAddresses(List<DeliveryAddress> addresses) {
    return [
      for (final address in addresses)
        if (address.text.trim().isNotEmpty ||
            address.point != null ||
            address.city.trim().isNotEmpty)
          address,
    ];
  }

  Color _pageBackground(AppPalette palette, bool isDark) {
    return isDark ? Colors.transparent : AppColors.grey100;
  }

  Future<SelectedMapLocation?> _pickLocationOnMap({
    DeliveryAddress? existing,
  }) {
    return MapPickerScreen.open(
      context: context,
      initialPoint: existing?.point ?? SelectedMapLocation.defaultPickupPoint,
      initialAddress: existing?.text.trim().isEmpty == true
          ? null
          : existing?.text.trim(),
      confirmLabelKey: 'checkout.map_confirm_next',
    );
  }

  DeliveryAddress _addressFromMapResult({
    required SelectedMapLocation mapResult,
    DeliveryAddress? existing,
  }) {
    final parsed = DeliveryAddressesNotifier.parseAddressLine(mapResult.address);

    if (existing != null) {
      return existing.copyWith(
        text: mapResult.address,
        city: parsed.city,
        point: mapResult.point,
      );
    }

    return DeliveryAddress(
      id: 'local-${DateTime.now().millisecondsSinceEpoch}',
      text: mapResult.address,
      city: parsed.city,
      point: mapResult.point,
    );
  }

  Future<void> _persist(DeliveryAddress address) async {
    setState(() => _isBusy = true);
    try {
      final message = await ref
          .read(deliveryAddressesProvider.notifier)
          .upsertAddress(address);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            (message != null && message.isNotEmpty)
                ? message
                : 'profile.address_saved'.tr(),
          ),
        ),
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
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  Future<void> _addAddress() async {
    if (_isBusy) return;

    final mapResult = await _pickLocationOnMap();
    if (mapResult == null || !mounted) return;

    await _confirmDetailsAndPersist(
      _addressFromMapResult(mapResult: mapResult),
      waitForRoutePop: true,
    );
  }

  Future<void> _editAddress(DeliveryAddress existing) async {
    if (_isBusy) return;

    final mapResult = await _pickLocationOnMap(existing: existing);
    if (mapResult == null || !mounted) return;

    await _confirmDetailsAndPersist(
      _addressFromMapResult(mapResult: mapResult, existing: existing),
      waitForRoutePop: true,
    );
  }

  Future<void> _editDetailsOnly(DeliveryAddress existing) async {
    if (_isBusy) return;
    await _confirmDetailsAndPersist(existing);
  }

  Future<void> _confirmDetailsAndPersist(
    DeliveryAddress existing, {
    bool waitForRoutePop = false,
  }) async {
    if (waitForRoutePop) {
      // Map picker pop animation must finish or the sheet can fail to present.
      await Future<void>.delayed(const Duration(milliseconds: 280));
      if (!mounted) return;
    }

    final details = await AddressDetailsSheet.show(
      context: context,
      street: existing.text,
      title: existing.title,
      city: existing.city,
      apartment: existing.apartment,
      entrance: existing.entrance,
      floor: existing.floor,
      comment: existing.comment,
      point: existing.point,
    );

    if (details == null || !mounted) return;

    var point = details.point ?? existing.point;
    if (details.locationTextChanged) {
      // The street was retyped without moving the pin — find the new point,
      // otherwise Yandex keeps pricing the old location.
      setState(() => _isBusy = true);
      final geocoded = await geocodeAddressText(
        ref,
        street: details.street,
        city: details.city,
      );
      if (!mounted) return;
      setState(() => _isBusy = false);
      point = geocoded ?? point;
    }

    await _persist(
      existing.copyWith(
        title: details.title,
        text: details.street,
        city: details.city,
        apartment: details.apartment,
        entrance: details.entrance,
        floor: details.floor,
        comment: details.comment,
        point: point,
      ),
    );
  }

  Future<void> _removeAddress(DeliveryAddress entry) async {
    if (_isBusy) return;

    setState(() => _isBusy = true);
    try {
      final message = await ref
          .read(deliveryAddressesProvider.notifier)
          .deleteAddress(entry.id);

      if (!mounted) return;

      if (message != null && message.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      }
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
        setState(() => _isBusy = false);
      }
    }
  }

  void _saveAndClose() {
    if (_isBusy) return;
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pageBackground = _pageBackground(palette, isDark);
    final topPadding = MediaQuery.paddingOf(context).top;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final addressesAsync = ref.watch(deliveryAddressesProvider);

    return Scaffold(
      backgroundColor: pageBackground,
      body: addressesAsync.when(
        loading: () => const PageLoadingShimmer.form(),
        error: (_, _) => Center(
          child: IconButton(
            onPressed: () => ref.invalidate(deliveryAddressesProvider),
            icon: Icon(Icons.refresh_rounded, color: palette.title),
          ),
        ),
        data: (savedAddresses) {
          final entries = _visibleAddresses(savedAddresses);
          final rowCount = entries.isEmpty ? 1 : entries.length + 1;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(4, topPadding + 4, 16, 16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    AppBackButton(
                      onPressed: _isBusy ? null : () => context.pop(),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'profile.delivery_addresses'.tr(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textHeightBehavior:
                            MyAddressesScreen._textHeightBehavior,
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
                  padding: const EdgeInsets.fromLTRB(
                    MyAddressesScreen.horizontalPadding,
                    0,
                    MyAddressesScreen.horizontalPadding,
                    16,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var index = 0; index < rowCount; index++) ...[
                        if (index > 0)
                          const SizedBox(
                            height: MyAddressesScreen.sectionSpacing,
                          ),
                        _AddressEntryRow(
                          label: entries.length > index &&
                                  entries[index].displayName.isNotEmpty
                              ? entries[index].displayName
                              : 'profile.address_label'.tr(
                                  namedArgs: {'number': '${index + 1}'},
                                ),
                          addressText: index < entries.length
                              ? entries[index].text
                              : '',
                          enabled: !_isBusy,
                          isAddSlot: index >= entries.length,
                          onFieldTap: index < entries.length
                              ? () => _editDetailsOnly(entries[index])
                              : null,
                          onMapTap: index < entries.length
                              ? () => _editAddress(entries[index])
                              : _addAddress,
                          onActionTap: index < entries.length
                              ? () => _removeAddress(entries[index])
                              : _addAddress,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: isDark ? palette.surface : AppColors.white,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(
                      MyAddressesScreen.bottomPanelTopRadius,
                    ),
                    topRight: Radius.circular(
                      MyAddressesScreen.bottomPanelTopRadius,
                    ),
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    MyAddressesScreen.bottomPanelPadding,
                    MyAddressesScreen.bottomPanelPadding,
                    MyAddressesScreen.bottomPanelPadding,
                    bottomPadding + MyAddressesScreen.bottomPanelPadding,
                  ),
                  child: AppPrimaryButton(
                    label: 'profile.save'.tr(),
                    onPressed: _isBusy ? null : _saveAndClose,
                    enabled: !_isBusy,
                    height: MyAddressesScreen.saveButtonHeight,
                    radius: MyAddressesScreen.saveButtonRadius,
                    fontSize: 16,
                    backgroundColor: isDark ? null : AppColors.brand100,
                    foregroundColor: isDark ? null : AppColors.white,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _AddressEntryRow extends StatelessWidget {
  const _AddressEntryRow({
    required this.label,
    required this.addressText,
    required this.enabled,
    required this.isAddSlot,
    this.onFieldTap,
    required this.onMapTap,
    required this.onActionTap,
  });

  final String label;
  final String addressText;
  final bool enabled;
  final bool isAddSlot;
  final VoidCallback? onFieldTap;
  final VoidCallback onMapTap;
  final VoidCallback onActionTap;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fieldTextColor = palette.title;
    final hintColor = palette.fieldHint;
    final hasText = addressText.trim().isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          textHeightBehavior: _textHeightBehavior,
          style: AppTextStyles.fieldLabelOn(context),
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: onFieldTap == null
                  ? _AddressField(
                      addressText: addressText,
                      hasText: hasText,
                      fieldTextColor: fieldTextColor,
                      hintColor: hintColor,
                      isDark: isDark,
                      palette: palette,
                    )
                  : TapArea(
                      onTap: enabled ? onFieldTap : null,
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(
                        MyAddressesScreen.fieldRadius,
                      ),
                      child: _AddressField(
                        addressText: addressText,
                        hasText: hasText,
                        fieldTextColor: fieldTextColor,
                        hintColor: hintColor,
                        isDark: isDark,
                        palette: palette,
                      ),
                    ),
            ),
            const SizedBox(width: MyAddressesScreen.fieldToActionGap),
            _ActionIconButton(
              enabled: enabled,
              isAdd: isAddSlot,
              onTap: onActionTap,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.center,
          child: TapArea(
            onTap: enabled ? onMapTap : null,
            child: AppGradientText(
              'checkout.select_on_map'.tr(),
            ),
          ),
        ),
      ],
    );
  }
}

class _AddressField extends StatelessWidget {
  const _AddressField({
    required this.addressText,
    required this.hasText,
    required this.fieldTextColor,
    required this.hintColor,
    required this.isDark,
    required this.palette,
  });

  final String addressText;
  final bool hasText;
  final Color fieldTextColor;
  final Color hintColor;
  final bool isDark;
  final AppPalette palette;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MyAddressesScreen.fieldHeight,
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(
        horizontal: MyAddressesScreen.fieldPaddingH,
      ),
      decoration: BoxDecoration(
        color: isDark ? palette.chipBackground : AppColors.white,
        borderRadius: BorderRadius.circular(
          MyAddressesScreen.fieldRadius,
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: palette.title.withValues(alpha: 0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Text(
        hasText ? addressText : 'checkout.address'.tr(),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textHeightBehavior: _textHeightBehavior,
        style: AppTextStyles.body1.copyWith(
          color: hasText ? fieldTextColor : hintColor,
        ),
      ),
    );
  }
}

class _ActionIconButton extends StatelessWidget {
  const _ActionIconButton({
    required this.enabled,
    required this.isAdd,
    required this.onTap,
  });

  final bool enabled;
  final bool isAdd;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return CircleWidgetSurface(
      enabled: enabled,
      onTap: onTap,
      showBorder: false,
      variant:
          isDark ? CircleWidgetVariant.glass : CircleWidgetVariant.gradient,
      child: Center(
        child: isAdd
            ? Icon(
                Icons.add_rounded,
                size: 24,
                color: palette.title,
              )
            : SvgPicture.asset(
                ResIcons.trash,
                width: 16,
                height: 16,
                fit: BoxFit.contain,
                colorFilter: const ColorFilter.mode(
                  AppColors.error,
                  BlendMode.srcIn,
                ),
              ),
      ),
    );
  }
}
