import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../../core/maps/geo_point.dart';

import '../../../../app/theme/app_bottom_sheet_theme.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_primary_button.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../providers/delivery_addresses_provider.dart';

class AddressDetailsResult {
  const AddressDetailsResult({
    required this.title,
    required this.street,
    required this.city,
    required this.apartment,
    required this.entrance,
    required this.floor,
    required this.comment,
    this.point,
    this.locationTextChanged = false,
  });

  final String title;
  final String street;
  final String city;
  final String apartment;
  final String entrance;
  final String floor;
  final String comment;
  final GeoPoint? point;

  /// Street or city was edited by hand, so [point] (the old pin) may no
  /// longer match the address — callers re-geocode it.
  final bool locationTextChanged;
}

class AddressDetailsSheet extends StatefulWidget {
  const AddressDetailsSheet({
    super.key,
    required this.street,
    this.title = '',
    this.city = '',
    this.apartment = '',
    this.entrance = '',
    this.floor = '',
    this.comment = '',
    this.point,
  });

  final String street;
  final String title;
  final String city;
  final String apartment;
  final String entrance;
  final String floor;
  final String comment;
  final GeoPoint? point;

  static const fieldRadius = 12.0;
  static const fieldHeight = 48.0;

  static Future<AddressDetailsResult?> show({
    required BuildContext context,
    required String street,
    String title = '',
    String city = '',
    String apartment = '',
    String entrance = '',
    String floor = '',
    String comment = '',
    GeoPoint? point,
  }) {
    final parsed = DeliveryAddressesNotifier.parseAddressLine(street);
    final resolvedCity = city.trim().isNotEmpty ? city.trim() : parsed.city;
    final resolvedStreet =
        parsed.street.trim().isNotEmpty ? parsed.street.trim() : street.trim();

    final messenger = ScaffoldMessenger.maybeOf(context);
    void dismissSnackBars() {
      if (messenger == null || !messenger.mounted) return;
      messenger.clearSnackBars();
    }

    dismissSnackBars();

    return showModalBottomSheet<AddressDetailsResult>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddressDetailsSheet(
        street: resolvedStreet.isNotEmpty ? resolvedStreet : street.trim(),
        title: title,
        city: resolvedCity,
        apartment: apartment,
        entrance: entrance,
        floor: floor,
        comment: comment,
        point: point,
      ),
    ).whenComplete(dismissSnackBars);
  }

  static void _dismissSnackBars(BuildContext context) {
    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null || !messenger.mounted) return;
    messenger.clearSnackBars();
  }

  @override
  State<AddressDetailsSheet> createState() => _AddressDetailsSheetState();
}

class _AddressDetailsSheetState extends State<AddressDetailsSheet> {
  static const _accentColor = Color(0xFFC09360);

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  static const _fieldDecoration = InputDecoration(
    filled: true,
    fillColor: Colors.transparent,
    border: InputBorder.none,
    enabledBorder: InputBorder.none,
    focusedBorder: InputBorder.none,
    disabledBorder: InputBorder.none,
    errorBorder: InputBorder.none,
    focusedErrorBorder: InputBorder.none,
    isCollapsed: true,
    contentPadding: EdgeInsets.zero,
  );

  late final TextEditingController _titleController;
  late final TextEditingController _streetController;
  late final TextEditingController _cityController;
  late final TextEditingController _apartmentController;
  late final TextEditingController _entranceController;
  late final TextEditingController _floorController;
  late final TextEditingController _commentController;
  var _highlightErrors = false;
  var _submitting = false;
  var _errorRefreshScheduled = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.title);
    _streetController = TextEditingController(text: widget.street);
    _cityController = TextEditingController(text: widget.city);
    _apartmentController = TextEditingController(text: widget.apartment);
    _entranceController = TextEditingController(text: widget.entrance);
    _floorController = TextEditingController(text: widget.floor);
    _commentController = TextEditingController(text: widget.comment);
    for (final controller in _requiredControllers) {
      controller.addListener(_onRequiredFieldChanged);
    }
  }

  List<TextEditingController> get _requiredControllers => [
        _streetController,
        _cityController,
      ];

  void _onRequiredFieldChanged() {
    if (!_highlightErrors || !mounted || _errorRefreshScheduled) return;
    _errorRefreshScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _errorRefreshScheduled = false;
      if (mounted && _highlightErrors) setState(() {});
    });
  }

  String? _errorFor(TextEditingController controller) {
    if (!_highlightErrors || controller.text.trim().isNotEmpty) return null;
    return 'profile.field_required'.tr();
  }

  @override
  void dispose() {
    for (final controller in _requiredControllers) {
      controller.removeListener(_onRequiredFieldChanged);
    }
    _titleController.dispose();
    _streetController.dispose();
    _cityController.dispose();
    _apartmentController.dispose();
    _entranceController.dispose();
    _floorController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_submitting) return;
    _submitting = true;

    final title = _titleController.text.trim();
    final street = _streetController.text.trim();
    final city = _cityController.text.trim();
    final apartment = _apartmentController.text.trim();
    final entrance = _entranceController.text.trim();
    final floor = _floorController.text.trim();

    if (street.isEmpty || city.isEmpty) {
      AddressDetailsSheet._dismissSnackBars(context);
      setState(() => _highlightErrors = true);
      _submitting = false;
      return;
    }

    _submitting = false;

    Navigator.of(context).pop(
      AddressDetailsResult(
        title: title,
        street: street,
        city: city,
        apartment: apartment,
        entrance: entrance,
        floor: floor,
        comment: _commentController.text.trim(),
        point: widget.point,
        locationTextChanged: street.toLowerCase() !=
                widget.street.trim().toLowerCase() ||
            city.toLowerCase() != widget.city.trim().toLowerCase(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: keyboardInset),
      child: DecoratedBox(
        decoration: AppBottomSheetTheme.sheetDecoration(context),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, 20, 16, bottomPadding + 16),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'profile.address_details_title'.tr(),
                          textHeightBehavior: _textHeightBehavior,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                            color: palette.title,
                          ),
                        ),
                      ),
                      AppBottomSheetTheme.closeButton(context),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'profile.address_details_subtitle'.tr(),
                    textHeightBehavior: _textHeightBehavior,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: palette.subtitle,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _LabeledField(
                    label: 'profile.address_name'.tr(),
                    controller: _titleController,
                    fieldDecoration: _fieldDecoration,
                  ),
                  const SizedBox(height: 12),
                  _LabeledField(
                    label: 'profile.address_description'.tr(),
                    controller: _streetController,
                    fieldDecoration: _fieldDecoration,
                    errorText: _errorFor(_streetController),
                  ),
                  const SizedBox(height: 12),
                  _LabeledField(
                    label: 'profile.address_city'.tr(),
                    controller: _cityController,
                    fieldDecoration: _fieldDecoration,
                    errorText: _errorFor(_cityController),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _LabeledField(
                          label: 'profile.address_apartment'.tr(),
                          controller: _apartmentController,
                          fieldDecoration: _fieldDecoration,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _LabeledField(
                          label: 'profile.address_entrance'.tr(),
                          controller: _entranceController,
                          fieldDecoration: _fieldDecoration,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _LabeledField(
                          label: 'profile.address_floor'.tr(),
                          controller: _floorController,
                          fieldDecoration: _fieldDecoration,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _LabeledField(
                    label: 'profile.address_comment'.tr(),
                    controller: _commentController,
                    fieldDecoration: _fieldDecoration,
                  ),
                  const SizedBox(height: 24),
                  AppPrimaryButton(
                    label: 'profile.address_details_confirm'.tr(),
                    onPressed: _submit,
                    fontSize: 17,
                    backgroundColor: AppBottomSheetTheme.isDark(context)
                        ? null
                        : _accentColor,
                    foregroundColor: AppBottomSheetTheme.isDark(context)
                        ? null
                        : Colors.white,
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

class _LabeledField extends StatelessWidget {
  const _LabeledField({
    required this.label,
    required this.controller,
    required this.fieldDecoration,
    this.errorText,
  });

  final String label;
  final TextEditingController controller;
  final InputDecoration fieldDecoration;
  final String? errorText;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final hasError = errorText != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          textHeightBehavior: _textHeightBehavior,
          style: AppTextStyles.fieldLabelOn(context).copyWith(
            color: hasError ? AppColors.error : null,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: AddressDetailsSheet.fieldHeight,
          alignment: Alignment.centerLeft,
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius:
                BorderRadius.circular(AddressDetailsSheet.fieldRadius),
            border: Border.all(
              color: hasError ? AppColors.error : palette.border,
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: TextField(
            controller: controller,
            maxLines: 1,
            textAlignVertical: TextAlignVertical.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w400,
              color: palette.title,
            ),
            decoration: fieldDecoration,
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: 4),
          Text(
            errorText!,
            textHeightBehavior: _textHeightBehavior,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              height: 1.2,
              color: AppColors.error,
            ),
          ),
        ],
      ],
    );
  }
}
