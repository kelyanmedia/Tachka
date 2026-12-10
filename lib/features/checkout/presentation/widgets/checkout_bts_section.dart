import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_bottom_sheet_theme.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/widgets/app_filter_chip.dart';
import '../../../../core/widgets/tap_area.dart';
import '../../../orders/data/models/bts_models.dart';
import '../../../orders/presentation/providers/bts_directory_provider.dart';
import '../../../orders/presentation/providers/delivery_methods_provider.dart';
import 'checkout_input_field.dart';

/// BTS delivery block, same flow as the website checkout:
/// courier to an address or pickup at a BTS branch, then BTS region and
/// city/district (and the branch for pickup).
class CheckoutBtsSection extends ConsumerStatefulWidget {
  const CheckoutBtsSection({
    super.key,
    required this.selection,
    required this.allowedTypes,
    required this.onChanged,
  });

  final BtsSelection selection;
  final List<BtsDeliveryType> allowedTypes;
  final ValueChanged<BtsSelection> onChanged;

  @override
  ConsumerState<CheckoutBtsSection> createState() => _CheckoutBtsSectionState();
}

class _CheckoutBtsSectionState extends ConsumerState<CheckoutBtsSection> {
  String get _language =>
      context.locale.languageCode == 'uz' ? 'uz' : 'ru';

  BtsSelection get _value => widget.selection;

  Future<void> _pickAddress() async {
    final resolved = await BtsAddressSearchSheet.show(context);
    if (!mounted || resolved == null) return;
    widget.onChanged(_value.copyWith(address: resolved));

    // The server matched the address to a BTS region/district — fill them in.
    final regionCode = resolved.btsRegionCode;
    final cityCode = resolved.btsCityCode;
    if (regionCode == null || cityCode == null) return;
    try {
      final language = _language;
      final regions =
          await ref.read(btsDirectoryProvider((language, null, null)).future);
      final cities = await ref
          .read(btsDirectoryProvider((language, regionCode, null)).future);
      if (!mounted) return;
      final region = regions.where((r) => r.code == regionCode).firstOrNull;
      final city = cities.where((c) => c.code == cityCode).firstOrNull;
      if (region == null || city == null) return;
      widget.onChanged(
        widget.selection.copyWith(
          region: region,
          city: city,
          clearBranch: true,
        ),
      );
    } catch (_) {
      // The customer can still pick region and district by hand.
    }
  }

  Future<void> _pickRegion() async {
    final picked = await _BtsPickerSheet.show(
      context,
      title: 'checkout.bts_region'.tr(),
      query: (_language, null, null),
      selectedCode: _value.region?.code,
    );
    if (!mounted || picked == null || picked.code == _value.region?.code) {
      return;
    }
    widget.onChanged(
      _value.copyWith(region: picked, clearCity: true, clearBranch: true),
    );
  }

  Future<void> _pickCity() async {
    final region = _value.region;
    if (region == null) return;
    final picked = await _BtsPickerSheet.show(
      context,
      title: 'checkout.bts_city'.tr(),
      query: (_language, region.code, null),
      selectedCode: _value.city?.code,
    );
    if (!mounted || picked == null || picked.code == _value.city?.code) {
      return;
    }
    widget.onChanged(_value.copyWith(city: picked, clearBranch: true));
  }

  Future<void> _pickBranch() async {
    final region = _value.region;
    final city = _value.city;
    if (region == null || city == null) return;
    final picked = await _BtsPickerSheet.show(
      context,
      title: 'checkout.bts_branch'.tr(),
      query: (_language, region.code, city.code),
      selectedCode: _value.branch?.code,
    );
    if (!mounted || picked == null) return;
    widget.onChanged(_value.copyWith(branch: picked));
  }

  @override
  Widget build(BuildContext context) {
    final types = widget.allowedTypes.isEmpty
        ? BtsDeliveryType.values
        : widget.allowedTypes;
    final value = _value;
    final isBranch = value.type == BtsDeliveryType.branch;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (types.length > 1) ...[
          Text(
            'checkout.bts_receive'.tr(),
            style: CheckoutInputField.labelStyle(context),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (var i = 0; i < types.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: AppFilterChip(
                    expand: true,
                    label: types[i] == BtsDeliveryType.courier
                        ? 'checkout.bts_courier'.tr()
                        : 'checkout.bts_at_branch'.tr(),
                    isSelected: value.type == types[i],
                    onTap: () {
                      if (value.type == types[i]) return;
                      widget.onChanged(value.copyWith(type: types[i]));
                    },
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),
        ],
        if (!isBranch) ...[
          _BtsField(
            label: 'checkout.bts_address'.tr(),
            value: value.address?.address,
            placeholder: 'checkout.bts_address_hint'.tr(),
            icon: Icons.search_rounded,
            onTap: _pickAddress,
          ),
          const SizedBox(height: 12),
        ],
        _BtsField(
          label: 'checkout.bts_region'.tr(),
          value: value.region?.name,
          placeholder: 'checkout.bts_select_region'.tr(),
          onTap: _pickRegion,
        ),
        const SizedBox(height: 12),
        _BtsField(
          label: 'checkout.bts_city'.tr(),
          value: value.city?.name,
          placeholder: 'checkout.bts_select_city'.tr(),
          enabled: value.region != null,
          onTap: _pickCity,
        ),
        if (isBranch) ...[
          const SizedBox(height: 12),
          _BtsField(
            label: 'checkout.bts_branch'.tr(),
            value: value.branch?.name,
            detail: value.branch?.address,
            placeholder: 'checkout.bts_select_branch'.tr(),
            enabled: value.city != null,
            onTap: _pickBranch,
          ),
        ],
      ],
    );
  }
}

class _BtsField extends StatelessWidget {
  const _BtsField({
    required this.label,
    required this.value,
    required this.placeholder,
    required this.onTap,
    this.detail,
    this.enabled = true,
    this.icon = Icons.keyboard_arrow_down_rounded,
  });

  final String label;
  final String? value;
  final String? detail;
  final String placeholder;
  final VoidCallback onTap;
  final bool enabled;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = value?.trim() ?? '';
    final hasValue = text.isNotEmpty;
    final extra = detail?.trim() ?? '';

    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(label, style: CheckoutInputField.labelStyle(context)),
          const SizedBox(height: 8),
          TapArea(
            onTap: enabled ? onTap : null,
            borderRadius:
                BorderRadius.circular(CheckoutInputField.borderRadius),
            child: Container(
              constraints: const BoxConstraints(
                minHeight: CheckoutInputField.fieldHeight,
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: CheckoutInputField.horizontalPadding,
                vertical: 12,
              ),
              decoration: CheckoutInputField.fieldDecoration(context),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          hasValue ? text : placeholder,
                          style: TextStyle(
                            fontSize: 16,
                            height: 1.25,
                            fontWeight:
                                hasValue ? FontWeight.w500 : FontWeight.w400,
                            color: hasValue ? palette.title : palette.fieldHint,
                          ),
                        ),
                        if (hasValue && extra.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            extra,
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.25,
                              color: palette.subtitle,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(icon, size: 22, color: palette.subtitle),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Searchable list of BTS regions / districts / branches.
class _BtsPickerSheet extends ConsumerStatefulWidget {
  const _BtsPickerSheet({
    required this.title,
    required this.query,
    required this.selectedCode,
  });

  final String title;
  final BtsDirectoryQuery query;
  final String? selectedCode;

  static Future<BtsDirectoryItem?> show(
    BuildContext context, {
    required String title,
    required BtsDirectoryQuery query,
    required String? selectedCode,
  }) {
    return showModalBottomSheet<BtsDirectoryItem>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _BtsPickerSheet(
        title: title,
        query: query,
        selectedCode: selectedCode,
      ),
    );
  }

  @override
  ConsumerState<_BtsPickerSheet> createState() => _BtsPickerSheetState();
}

class _BtsPickerSheetState extends ConsumerState<_BtsPickerSheet> {
  final _search = TextEditingController();
  String _filter = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? AppPalette.gradient600Start : AppColors.brand100;
    final itemsAsync = ref.watch(btsDirectoryProvider(widget.query));
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(
        top: MediaQuery.paddingOf(context).top + 24,
        bottom: keyboard,
      ),
      child: DecoratedBox(
        decoration: AppBottomSheetTheme.sheetDecoration(context),
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, bottom + 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.title,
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
              const SizedBox(height: 12),
              CheckoutInputField(
                controller: _search,
                hintText: 'checkout.bts_search'.tr(),
                textInputAction: TextInputAction.search,
                autofillHints: const <String>[],
                onChanged: (text) =>
                    setState(() => _filter = text.trim().toLowerCase()),
              ),
              const SizedBox(height: 8),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(context).height * 0.55,
                ),
                child: itemsAsync.when(
                  loading: () => const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (error, _) => _SheetMessage(
                    text: error is ApiException
                        ? error.message
                        : 'auth.request_failed'.tr(),
                    onRetry: () => ref.invalidate(
                      btsDirectoryProvider(widget.query),
                    ),
                  ),
                  data: (items) {
                    final shown = _filter.isEmpty
                        ? items
                        : items
                            .where(
                              (item) =>
                                  item.name.toLowerCase().contains(_filter) ||
                                  item.address.toLowerCase().contains(_filter),
                            )
                            .toList(growable: false);
                    if (shown.isEmpty) {
                      return _SheetMessage(
                        text: 'checkout.bts_nothing_found'.tr(),
                      );
                    }
                    return ListView.separated(
                      shrinkWrap: true,
                      itemCount: shown.length,
                      separatorBuilder: (_, _) => Divider(
                        height: 1,
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.08)
                            : AppColors.grey200,
                      ),
                      itemBuilder: (context, index) {
                        final item = shown[index];
                        final selected = item.code == widget.selectedCode;
                        return TapArea(
                          onTap: () => Navigator.of(context).pop(item),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.name,
                                        style: TextStyle(
                                          fontSize: 16,
                                          height: 1.25,
                                          fontWeight: selected
                                              ? FontWeight.w600
                                              : FontWeight.w400,
                                          color: palette.title,
                                        ),
                                      ),
                                      if (item.address.isNotEmpty) ...[
                                        const SizedBox(height: 4),
                                        Text(
                                          item.address,
                                          style: TextStyle(
                                            fontSize: 13,
                                            height: 1.25,
                                            color: palette.subtitle,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                if (selected)
                                  Icon(
                                    Icons.check_rounded,
                                    color: accent,
                                    size: 22,
                                  ),
                              ],
                            ),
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
    );
  }
}

/// Address search for BTS courier: suggestions from the backend (Google),
/// then `resolve?for_bts=1` for the delivery token and BTS codes.
class BtsAddressSearchSheet extends ConsumerStatefulWidget {
  const BtsAddressSearchSheet({super.key});

  static Future<ResolvedAddress?> show(BuildContext context) {
    return showModalBottomSheet<ResolvedAddress>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const BtsAddressSearchSheet(),
    );
  }

  @override
  ConsumerState<BtsAddressSearchSheet> createState() =>
      _BtsAddressSearchSheetState();
}

class _BtsAddressSearchSheetState extends ConsumerState<BtsAddressSearchSheet> {
  final _controller = TextEditingController();
  Timer? _debounce;
  List<AddressSuggestion> _suggestions = const [];
  bool _loading = false;
  String? _error;
  String? _resolvingId;
  int _requestId = 0;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String text) {
    _debounce?.cancel();
    final query = text.trim();
    if (query.length < 3) {
      setState(() {
        _suggestions = const [];
        _loading = false;
        _error = null;
      });
      return;
    }
    // Wait for a pause in typing — not a request per keystroke.
    _debounce = Timer(const Duration(milliseconds: 450), () => _search(query));
  }

  Future<void> _search(String query) async {
    final id = ++_requestId;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await ref
          .read(ordersRepositoryProvider)
          .fetchAddressSuggestions(query);
      if (!mounted || id != _requestId) return;
      setState(() {
        _suggestions = results;
        _loading = false;
      });
    } catch (error) {
      if (!mounted || id != _requestId) return;
      setState(() {
        _loading = false;
        _error = error is ApiException
            ? error.message
            : 'auth.request_failed'.tr();
      });
    }
  }

  Future<void> _choose(AddressSuggestion suggestion) async {
    if (_resolvingId != null) return;
    setState(() => _resolvingId = suggestion.placeId);
    try {
      final resolved = await ref
          .read(ordersRepositoryProvider)
          .resolveAddress(suggestion.placeId, forBts: true);
      if (!mounted) return;
      if (resolved.deliveryAddressToken.isEmpty) {
        throw const ApiException('');
      }
      Navigator.of(context).pop(
        resolved.address.isEmpty
            ? ResolvedAddress(
                address: suggestion.address,
                deliveryAddressToken: resolved.deliveryAddressToken,
                resolvedAt: resolved.resolvedAt,
                latitude: resolved.latitude,
                longitude: resolved.longitude,
                btsRegionCode: resolved.btsRegionCode,
                btsCityCode: resolved.btsCityCode,
              )
            : resolved,
      );
    } catch (error) {
      if (!mounted) return;
      final message = error is ApiException && error.message.isNotEmpty
          ? error.message
          : 'auth.request_failed'.tr();
      setState(() {
        _resolvingId = null;
        _error = message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final query = _controller.text.trim();

    Widget body;
    if (_loading && _suggestions.isEmpty) {
      body = const Padding(
        padding: EdgeInsets.all(32),
        child: Center(child: CircularProgressIndicator()),
      );
    } else if (_error != null && _suggestions.isEmpty) {
      body = _SheetMessage(text: _error!);
    } else if (query.length < 3) {
      body = _SheetMessage(text: 'checkout.bts_address_type_more'.tr());
    } else if (_suggestions.isEmpty) {
      body = _SheetMessage(text: 'checkout.bts_nothing_found'.tr());
    } else {
      body = ListView.separated(
        shrinkWrap: true,
        itemCount: _suggestions.length,
        separatorBuilder: (_, _) => Divider(
          height: 1,
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : AppColors.grey200,
        ),
        itemBuilder: (context, index) {
          final item = _suggestions[index];
          final main = item.mainText.isNotEmpty ? item.mainText : item.address;
          return TapArea(
            onTap: () => _choose(item),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Row(
                children: [
                  Icon(Icons.place_outlined, color: palette.subtitle, size: 22),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          main,
                          style: TextStyle(
                            fontSize: 16,
                            height: 1.25,
                            fontWeight: FontWeight.w500,
                            color: palette.title,
                          ),
                        ),
                        if (item.secondaryText.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            item.secondaryText,
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.25,
                              color: palette.subtitle,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (_resolvingId == item.placeId)
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                ],
              ),
            ),
          );
        },
      );
    }

    return Padding(
      padding: EdgeInsets.only(
        top: MediaQuery.paddingOf(context).top + 24,
        bottom: keyboard,
      ),
      child: DecoratedBox(
        decoration: AppBottomSheetTheme.sheetDecoration(context),
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, bottom + 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'checkout.bts_address'.tr(),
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
              const SizedBox(height: 12),
              CheckoutInputField(
                controller: _controller,
                hintText: 'checkout.bts_address_hint'.tr(),
                textInputAction: TextInputAction.search,
                autofillHints: const <String>[],
                onChanged: _onChanged,
              ),
              if (_error != null && _suggestions.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  _error!,
                  style: const TextStyle(fontSize: 13, color: AppColors.error),
                ),
              ],
              const SizedBox(height: 8),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(context).height * 0.5,
                ),
                child: body,
              ),
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Google Maps',
                  style: TextStyle(fontSize: 11, color: palette.subtitle),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SheetMessage extends StatelessWidget {
  const _SheetMessage({required this.text, this.onRetry});

  final String text;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, height: 1.3, color: palette.subtitle),
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 12),
            TapArea(
              onTap: onRetry,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Text(
                  'common.retry'.tr(),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).brightness == Brightness.dark
                        ? AppPalette.gradient600Start
                        : AppColors.brand100,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
