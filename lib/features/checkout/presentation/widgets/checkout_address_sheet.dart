import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_bottom_sheet_theme.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_primary_button.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/widgets/tap_area.dart';
import '../../../profile/presentation/models/delivery_address.dart';
import '../../../profile/presentation/providers/delivery_addresses_provider.dart';
import '../../../profile/presentation/widgets/address_details_sheet.dart';
import '../../presentation/models/selected_map_location.dart';
import '../../presentation/pages/map_picker_screen.dart';
import '../../../orders/presentation/utils/address_geocoder.dart';
import 'checkout_section_card.dart';

class CheckoutAddressCard extends StatelessWidget {
  const CheckoutAddressCard({
    super.key,
    required this.address,
    required this.onTap,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
  });

  final DeliveryAddress? address;
  final VoidCallback onTap;
  final EdgeInsets padding;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final name = address?.displayName ?? '';
    final line = address?.checkoutAddressLine.trim() ?? '';
    final headline = name.isNotEmpty
        ? name
        : (line.isEmpty ? 'profile.address_add'.tr() : line);

    return Padding(
      padding: padding,
      child: TapArea(
        onTap: onTap,
        borderRadius: BorderRadius.circular(
          CheckoutSectionCard.summaryCardRadius,
        ),
        child: CheckoutSectionCard(
          radius: CheckoutSectionCard.summaryCardRadius,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'checkout.address_label'.tr(),
                      textHeightBehavior: _textHeightBehavior,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        height: 1.2,
                        color: palette.subtitle,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      headline,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textHeightBehavior: _textHeightBehavior,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                        color: palette.title,
                      ),
                    ),
                    if (name.isNotEmpty && line.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        line,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textHeightBehavior: _textHeightBehavior,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          height: 1.2,
                          color: palette.subtitle,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: palette.subtitle,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CheckoutAddressesSheet extends ConsumerStatefulWidget {
  const CheckoutAddressesSheet({
    super.key,
    required this.selectedId,
  });

  final String? selectedId;

  static Future<DeliveryAddress?> show(
    BuildContext context, {
    required String? selectedId,
  }) {
    return showModalBottomSheet<DeliveryAddress>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CheckoutAddressesSheet(selectedId: selectedId),
    );
  }

  @override
  ConsumerState<CheckoutAddressesSheet> createState() =>
      _CheckoutAddressesSheetState();
}

class _CheckoutAddressesSheetState extends ConsumerState<CheckoutAddressesSheet> {
  String? _selectedId;
  bool _busy = false;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  void initState() {
    super.initState();
    _selectedId = widget.selectedId;
  }

  List<DeliveryAddress> _saved(List<DeliveryAddress> addresses) {
    return [
      for (final address in addresses)
        if (address.hasContent) address,
    ];
  }

  Future<void> _addAddress() async {
    if (_busy) return;
    final mapResult = await MapPickerScreen.open(
      context: context,
      initialPoint: SelectedMapLocation.defaultPickupPoint,
      confirmLabelKey: 'checkout.map_confirm_next',
    );
    if (mapResult == null || !mounted) return;

    await Future<void>.delayed(const Duration(milliseconds: 280));
    if (!mounted) return;

    final parsed =
        DeliveryAddressesNotifier.parseAddressLine(mapResult.address);
    final details = await AddressDetailsSheet.show(
      context: context,
      street: parsed.street,
      city: parsed.city,
      point: mapResult.point,
    );
    if (details == null || !mounted) return;

    setState(() => _busy = true);
    try {
      var point = details.point ?? mapResult.point;
      if (details.locationTextChanged) {
        // Street retyped after the pin was dropped: use the typed address.
        point = await geocodeAddressText(
              ref,
              street: details.street,
              city: details.city,
            ) ??
            point;
        if (!mounted) return;
      }
      await ref.read(deliveryAddressesProvider.notifier).upsertAddress(
            DeliveryAddress(
              id: 'local-${DateTime.now().millisecondsSinceEpoch}',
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
      if (!mounted) return;
      final saved = _saved(
        ref.read(deliveryAddressesProvider).asData?.value ?? const [],
      );
      DeliveryAddress? created;
      for (final address in saved) {
        if (address.text.trim() == details.street &&
            address.apartment.trim() == details.apartment) {
          created = address;
        }
      }
      created ??= saved.isEmpty ? null : saved.last;
      if (created != null) {
        setState(() => _selectedId = created!.id);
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
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete(DeliveryAddress address) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(deliveryAddressesProvider.notifier)
          .deleteAddress(address.id);
      if (!mounted) return;
      if (_selectedId == address.id) {
        final saved = _saved(
          ref.read(deliveryAddressesProvider).asData?.value ?? const [],
        );
        setState(() {
          _selectedId = saved.isEmpty ? null : saved.first.id;
        });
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
      if (mounted) setState(() => _busy = false);
    }
  }

  void _confirm(List<DeliveryAddress> saved) {
    final selectedId = _selectedId;
    if (selectedId == null) return;
    for (final address in saved) {
      if (address.id == selectedId) {
        Navigator.of(context).pop(address);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final addressesAsync = ref.watch(deliveryAddressesProvider);
    final saved = _saved(addressesAsync.asData?.value ?? const []);

    return Padding(
      padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top + 24),
      child: DecoratedBox(
        decoration: AppBottomSheetTheme.sheetDecoration(context),
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, bottom + 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'checkout.address_label'.tr(),
                      textHeightBehavior: _textHeightBehavior,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                        color: palette.title,
                      ),
                    ),
                  ),
                  AppBottomSheetTheme.closeButton(
                    context,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(context).height * 0.55,
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: saved.length + 1,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    if (index == saved.length) {
                      return TapArea(
                        onTap: _busy ? null : _addAddress,
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Row(
                            children: [
                              Icon(
                                Icons.add,
                                size: 22,
                                color: isDark
                                    ? AppPalette.gradient600Start
                                    : AppColors.brand100,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'profile.address_add'.tr(),
                                textHeightBehavior: _textHeightBehavior,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  height: 1.2,
                                  color: palette.title,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    final address = saved[index];
                    final selected = address.id == _selectedId;
                    return TapArea(
                      onTap: () => setState(() => _selectedId = address.id),
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            _AddressRadio(isSelected: selected),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    address.displayName.isNotEmpty
                                        ? address.displayName
                                        : address.checkoutAddressLine,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textHeightBehavior: _textHeightBehavior,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      height: 1.2,
                                      color: palette.title,
                                    ),
                                  ),
                                  if (address.displayName.isNotEmpty &&
                                      address.checkoutAddressLine.isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      address.checkoutAddressLine,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      textHeightBehavior: _textHeightBehavior,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w400,
                                        height: 1.2,
                                        color: palette.subtitle,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            PopupMenuButton<String>(
                              icon: Icon(
                                Icons.more_horiz,
                                color: palette.subtitle,
                              ),
                              onSelected: (value) {
                                if (value == 'delete') _delete(address);
                              },
                              itemBuilder: (context) => [
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Text(
                                    'checkout.recipient_delete'.tr(),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              AppPrimaryButton(
                label: 'checkout.recipient_select'.tr(),
                onPressed: _selectedId == null ? null : () => _confirm(saved),
                enabled: _selectedId != null && !_busy,
                height: 56,
                radius: 100,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddressRadio extends StatelessWidget {
  const _AddressRadio({required this.isSelected});

  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selected =
        isDark ? AppPalette.gradient600Start : AppColors.brand100;
    final idle = isDark ? AppColors.grey700 : AppColors.grey200;

    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isSelected ? selected : idle,
          width: 2,
        ),
      ),
      alignment: Alignment.center,
      child: isSelected
          ? Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected,
              ),
            )
          : null,
    );
  }
}
