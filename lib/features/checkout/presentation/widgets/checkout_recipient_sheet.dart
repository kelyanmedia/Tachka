import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/app_bottom_sheet_theme.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_primary_button.dart';
import '../../../../core/widgets/app_back_arrow.dart';
import '../../../../core/widgets/tap_area.dart';
import '../../../profile/presentation/widgets/profile_avatar.dart';
import 'checkout_input_field.dart';
import 'checkout_section_card.dart';

class CheckoutRecipient {
  const CheckoutRecipient({
    required this.id,
    required this.name,
    required this.phone,
    this.isAccount = false,
  });

  final String id;
  final String name;
  final String phone;
  final bool isAccount;
}

class CheckoutRecipientsResult {
  const CheckoutRecipientsResult({
    required this.extras,
    required this.selectedId,
  });

  final List<CheckoutRecipient> extras;
  final String selectedId;
}

class CheckoutRecipientCard extends StatelessWidget {
  const CheckoutRecipientCard({
    super.key,
    required this.recipient,
    this.avatarPath,
    required this.onTap,
  });

  final CheckoutRecipient? recipient;
  final String? avatarPath;
  final VoidCallback onTap;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final name = recipient?.name.trim() ?? '';
    final phone = recipient?.phone.trim() ?? '';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: TapArea(
        onTap: onTap,
        borderRadius: BorderRadius.circular(CheckoutSectionCard.summaryCardRadius),
        child: CheckoutSectionCard(
          radius: CheckoutSectionCard.summaryCardRadius,
          child: Row(
            children: [
              ProfileAvatar(
                imageUrl: recipient?.isAccount == true ? avatarPath : null,
                size: 44,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'checkout.recipient_label'.tr(),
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
                      name.isEmpty ? 'checkout.recipient_add'.tr() : name,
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
                    if (phone.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        phone,
                        maxLines: 1,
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

class CheckoutRecipientsSheet extends StatefulWidget {
  const CheckoutRecipientsSheet({
    super.key,
    required this.recipients,
    required this.selectedId,
  });

  final List<CheckoutRecipient> recipients;
  final String? selectedId;

  static Future<CheckoutRecipientsResult?> show(
    BuildContext context, {
    required List<CheckoutRecipient> recipients,
    required String? selectedId,
  }) {
    return showModalBottomSheet<CheckoutRecipientsResult>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CheckoutRecipientsSheet(
        recipients: recipients,
        selectedId: selectedId,
      ),
    );
  }

  @override
  State<CheckoutRecipientsSheet> createState() =>
      _CheckoutRecipientsSheetState();
}

class _CheckoutRecipientsSheetState extends State<CheckoutRecipientsSheet> {
  late List<CheckoutRecipient> _recipients;
  late String? _selectedId;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  void initState() {
    super.initState();
    _recipients = List<CheckoutRecipient>.of(widget.recipients);
    _selectedId = widget.selectedId ??
        (_recipients.isEmpty ? null : _recipients.first.id);
  }

  Future<void> _addRecipient() async {
    final created = await CheckoutNewRecipientSheet.show(context);
    if (created == null || !mounted) return;
    setState(() {
      _recipients = [..._recipients, created];
      _selectedId = created.id;
    });
  }

  void _delete(CheckoutRecipient recipient) {
    setState(() {
      _recipients = [
        for (final item in _recipients)
          if (item.id != recipient.id) item,
      ];
      if (_selectedId == recipient.id) {
        _selectedId = _recipients.isEmpty ? null : _recipients.first.id;
      }
    });
  }

  void _confirm() {
    final selectedId = _selectedId;
    if (selectedId == null) return;
    Navigator.of(context).pop(
      CheckoutRecipientsResult(
        extras: [
          for (final item in _recipients)
            if (!item.isAccount) item,
        ],
        selectedId: selectedId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottom = MediaQuery.paddingOf(context).bottom;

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
                      'checkout.recipients_title'.tr(),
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
                  itemCount: _recipients.length + 1,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    if (index == _recipients.length) {
                      return TapArea(
                        onTap: _addRecipient,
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
                                'checkout.recipient_add'.tr(),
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

                    final recipient = _recipients[index];
                    final selected = recipient.id == _selectedId;
                    return TapArea(
                      onTap: () => setState(() => _selectedId = recipient.id),
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            _RecipientRadio(isSelected: selected),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    recipient.name,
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
                                  if (recipient.phone.trim().isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      recipient.phone,
                                      maxLines: 1,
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
                            if (!recipient.isAccount)
                              PopupMenuButton<String>(
                                icon: Icon(
                                  Icons.more_horiz,
                                  color: palette.subtitle,
                                ),
                                onSelected: (value) {
                                  if (value == 'delete') _delete(recipient);
                                },
                                itemBuilder: (context) => [
                                  PopupMenuItem(
                                    value: 'delete',
                                    child: Text('checkout.recipient_delete'.tr()),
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
                onPressed: _selectedId == null ? null : _confirm,
                enabled: _selectedId != null,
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

class CheckoutNewRecipientSheet extends StatefulWidget {
  const CheckoutNewRecipientSheet({super.key});

  static Future<CheckoutRecipient?> show(BuildContext context) {
    return showModalBottomSheet<CheckoutRecipient>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const CheckoutNewRecipientSheet(),
    );
  }

  @override
  State<CheckoutNewRecipientSheet> createState() =>
      _CheckoutNewRecipientSheetState();
}

class _CheckoutNewRecipientSheetState extends State<CheckoutNewRecipientSheet> {
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _phone = TextEditingController();

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _phone.dispose();
    super.dispose();
  }

  bool get _canSave {
    return _firstName.text.trim().isNotEmpty &&
        _lastName.text.trim().isNotEmpty &&
        _phone.text.trim().length >= 9;
  }

  void _save() {
    if (!_canSave) return;
    final name = '${_firstName.text.trim()} ${_lastName.text.trim()}';
    Navigator.of(context).pop(
      CheckoutRecipient(
        id: 'extra-${DateTime.now().microsecondsSinceEpoch}',
        name: name,
        phone: _phone.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top + 24),
      child: DecoratedBox(
        decoration: AppBottomSheetTheme.sheetDecoration(context),
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, bottom + 16 + keyboard),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    AppBackButton(
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    Expanded(
                      child: Text(
                        'checkout.recipient_new_title'.tr(),
                        textAlign: TextAlign.center,
                        textHeightBehavior: _textHeightBehavior,
                        style: TextStyle(
                          fontSize: 18,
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
                CheckoutInputField(
                  label: 'checkout.recipient_first_name'.tr(),
                  controller: _firstName,
                  fillColor: AppBottomSheetTheme.cardBackgroundColor(context),
                  onChanged: (_) => setState(() {}),
                  autofillHints: const <String>[],
                ),
                const SizedBox(height: 16),
                CheckoutInputField(
                  label: 'checkout.recipient_last_name'.tr(),
                  controller: _lastName,
                  fillColor: AppBottomSheetTheme.cardBackgroundColor(context),
                  onChanged: (_) => setState(() {}),
                  autofillHints: const <String>[],
                ),
                const SizedBox(height: 16),
                CheckoutInputField(
                  label: 'checkout.recipient_phone'.tr(),
                  controller: _phone,
                  fillColor: AppBottomSheetTheme.cardBackgroundColor(context),
                  keyboardType: TextInputType.phone,
                  onChanged: (_) => setState(() {}),
                  autofillHints: const <String>[],
                ),
                const SizedBox(height: 12),
                Text(
                  'checkout.recipient_notice'.tr(),
                  textHeightBehavior: _textHeightBehavior,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    height: 1.35,
                    color: palette.subtitle,
                  ),
                ),
                const SizedBox(height: 20),
                AppPrimaryButton(
                  label: 'checkout.recipient_save'.tr(),
                  onPressed: _canSave ? _save : null,
                  enabled: _canSave,
                  height: 56,
                  radius: 16,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RecipientRadio extends StatelessWidget {
  const _RecipientRadio({required this.isSelected});

  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selected = isDark
        ? AppPalette.gradient600Start
        : AppColors.brand100;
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
