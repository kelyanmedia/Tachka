import 'dart:async';

import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/widgets/tap_area.dart';
import '../../data/address_search_api.dart';
import '../../data/models/address_suggestion.dart';
import 'checkout_input_field.dart';

class CheckoutAddressField extends ConsumerStatefulWidget {
  const CheckoutAddressField({
    super.key,
    required this.controller,
    required this.onResolved,
    required this.onEdited,
    this.dismissToken = 0,
  });

  final TextEditingController controller;
  final ValueChanged<ResolvedAddress> onResolved;
  final ValueChanged<String> onEdited;
  final int dismissToken;

  @override
  ConsumerState<CheckoutAddressField> createState() =>
      _CheckoutAddressFieldState();
}

class _CheckoutAddressFieldState extends ConsumerState<CheckoutAddressField> {
  static const _minQueryLength = 3;
  static const _debounce = Duration(milliseconds: 500);

  Timer? _debounceTimer;
  CancelToken? _suggestionsToken;
  int _requestId = 0;
  List<AddressSuggestion> _suggestions = const [];
  bool _loading = false;
  bool _showPanel = false;
  String _resolvedAddress = '';

  @override
  void didUpdateWidget(CheckoutAddressField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.dismissToken == oldWidget.dismissToken) return;
    _debounceTimer?.cancel();
    _suggestionsToken?.cancel();
    _requestId++;
    _resolvedAddress = widget.controller.text.trim();
    _suggestions = const [];
    _showPanel = false;
    _loading = false;
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _suggestionsToken?.cancel();
    super.dispose();
  }

  void _onChanged(String value) {
    widget.onEdited(value);
    final query = value.trim();
    if (query == _resolvedAddress) return;

    _debounceTimer?.cancel();
    _suggestionsToken?.cancel();
    if (query.length < _minQueryLength) {
      setState(() {
        _suggestions = const [];
        _showPanel = false;
        _loading = false;
      });
      return;
    }

    setState(() => _loading = true);
    _debounceTimer = Timer(_debounce, () => _loadSuggestions(query));
  }

  Future<void> _loadSuggestions(String query) async {
    final requestId = ++_requestId;
    _suggestionsToken?.cancel();
    final token = CancelToken();
    _suggestionsToken = token;

    try {
      final items = await ref.read(addressSearchApiProvider).suggestions(
            query,
            cancelToken: token,
          );
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _suggestions = items;
        _showPanel = true;
        _loading = false;
      });
    } on DioException catch (error) {
      if (CancelToken.isCancel(error) || !mounted || requestId != _requestId) {
        return;
      }
      setState(() => _loading = false);
    } catch (_) {
      if (!mounted || requestId != _requestId) return;
      setState(() => _loading = false);
    }
  }

  Future<void> _onSelected(AddressSuggestion suggestion) async {
    final placeId = suggestion.placeId;
    setState(() => _loading = true);
    try {
      final resolved =
          await ref.read(addressSearchApiProvider).resolve(placeId);
      if (!mounted) return;
      final address = resolved.address.isNotEmpty
          ? resolved.address
          : suggestion.address;
      _resolvedAddress = address;
      widget.controller.value = TextEditingValue(
        text: address,
        selection: TextSelection.collapsed(offset: address.length),
      );
      setState(() {
        _suggestions = const [];
        _showPanel = false;
        _loading = false;
      });
      widget.onResolved(
        ResolvedAddress(
          address: address,
          latitude: resolved.latitude,
          longitude: resolved.longitude,
          placeId: resolved.placeId.isNotEmpty ? resolved.placeId : placeId,
        ),
      );
    } on AddressSearchExpiredException {
      if (!mounted) return;
      final query = widget.controller.text.trim();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('checkout.address_search_expired'.tr())),
      );
      if (query.length >= _minQueryLength) {
        await _loadSuggestions(query);
      } else if (mounted) {
        setState(() => _loading = false);
      }
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('auth.request_failed'.tr())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CheckoutInputField(
          label: 'checkout.address'.tr(),
          controller: widget.controller,
          onChanged: _onChanged,
        ),
        if (_loading) ...[
          const SizedBox(height: 8),
          const LinearProgressIndicator(minHeight: 2),
        ],
        if (_showPanel) ...[
          const SizedBox(height: 8),
          DecoratedBox(
            decoration: BoxDecoration(
              color: isDark ? palette.fieldFill : AppColors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: palette.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_suggestions.isEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: Text(
                      'checkout.address_suggestions_empty'.tr(),
                      style: TextStyle(
                        fontSize: 14,
                        color: palette.subtitle,
                      ),
                    ),
                  )
                else
                  for (var index = 0; index < _suggestions.length; index++) ...[
                    if (index > 0)
                      Divider(height: 1, thickness: 1, color: palette.divider),
                    TapArea(
                      onTap: () => _onSelected(_suggestions[index]),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _suggestions[index].mainText.isNotEmpty
                                  ? _suggestions[index].mainText
                                  : _suggestions[index].address,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: palette.title,
                              ),
                            ),
                            if (_suggestions[index].secondaryText.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                _suggestions[index].secondaryText,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: palette.subtitle,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                Divider(height: 1, thickness: 1, color: palette.divider),
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 8, 16, 10),
                  child: Text(
                    'Google Maps',
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.grey500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
