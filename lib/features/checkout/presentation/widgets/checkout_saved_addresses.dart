import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/app_palette.dart';
import '../../../../core/widgets/tap_area.dart';
import '../../../profile/presentation/models/delivery_address.dart';

class CheckoutSavedAddresses extends StatelessWidget {
  const CheckoutSavedAddresses({
    super.key,
    required this.addresses,
    required this.selectedId,
    required this.onSelected,
  });

  final List<DeliveryAddress> addresses;
  final String? selectedId;
  final ValueChanged<DeliveryAddress> onSelected;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final items = [
      for (final address in addresses)
        if (address.hasContent) address,
    ];

    if (items.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: isDark ? palette.fieldFill : const Color(0xFFF6F6F6),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        children: [
          for (var index = 0; index < items.length; index++) ...[
            if (index > 0)
              Divider(
                height: 1,
                thickness: 1,
                indent: 16,
                endIndent: 16,
                color: palette.divider,
              ),
            TapArea(
              onTap: () => onSelected(items[index]),
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'profile.address_label'.tr(
                        namedArgs: {'number': '${index + 1}'},
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textHeightBehavior: _textHeightBehavior,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0,
                        height: 1.2,
                        color: selectedId == items[index].id
                            ? const Color(0xFFC09360)
                            : palette.title,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      items[index].checkoutAddressLine,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textHeightBehavior: _textHeightBehavior,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        letterSpacing: 0,
                        height: 1.2,
                        color: palette.subtitle,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
