import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/maps/geo_point.dart';

import '../../../../core/widgets/page_loading_shimmer.dart';
import '../../../orders/data/models/pickup_store.dart';
import '../../../orders/presentation/providers/order_stores_provider.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_palette.dart';
import 'checkout_pickup_content.dart';
import 'checkout_section_card.dart';

class CheckoutPickupSection extends ConsumerWidget {
  const CheckoutPickupSection({
    super.key,
    required this.point,
    required this.address,
    required this.selectedStoreId,
    required this.onStoreSelected,
    this.onOpenMap,
  });

  final GeoPoint point;
  final String address;
  final int? selectedStoreId;
  final ValueChanged<PickupStore> onStoreSelected;
  final VoidCallback? onOpenMap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storesAsync = ref.watch(orderStoresProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        storesAsync.when(
          loading: () => const PageLoadingShimmer.pickupTiles(),
          error: (_, __) => const SizedBox.shrink(),
          data: (stores) {
            if (stores.isEmpty) {
              return const SizedBox.shrink();
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ...stores.map((store) {
                  final isSelected = selectedStoreId == store.id;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _PickupStoreTile(
                      store: store,
                      isSelected: isSelected,
                      onTap: () => onStoreSelected(store),
                    ),
                  );
                }),
                const SizedBox(height: 8),
              ],
            );
          },
        ),
        CheckoutPickupContent(
          point: point,
          address: address,
          onOpenMap: onOpenMap,
        ),
      ],
    );
  }
}

class _PickupStoreTile extends StatelessWidget {
  const _PickupStoreTile({
    required this.store,
    required this.isSelected,
    required this.onTap,
  });

  final PickupStore store;
  final bool isSelected;
  final VoidCallback onTap;

  static const _accentColor = Color(0xFFC09360);

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedFill = isDark ? AppPalette.gradient600Start : _accentColor;
    final selectedCheck = isDark ? AppColors.black : Colors.white;
    final unselectedBorder = isDark
        ? AppColors.grey200
        : CheckoutSectionCard.widgetBorder;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? selectedFill : unselectedBorder,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 20,
              height: 20,
              margin: const EdgeInsets.only(top: 2),
              decoration: BoxDecoration(
                color: isSelected ? selectedFill : Colors.transparent,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: isSelected ? selectedFill : unselectedBorder,
                ),
              ),
              child: isSelected
                  ? Icon(Icons.check, size: 14, color: selectedCheck)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (store.name.isNotEmpty)
                    Text(
                      store.name,
                      textHeightBehavior: _textHeightBehavior,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0,
                        height: 1.2,
                        color: palette.title,
                      ),
                    ),
                  if (store.address.isNotEmpty) ...[
                    if (store.name.isNotEmpty) const SizedBox(height: 4),
                    Text(
                      store.address,
                      textHeightBehavior: _textHeightBehavior,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        letterSpacing: 0,
                        height: 1.3,
                        color: palette.subtitle,
                      ),
                    ),
                  ],
                  if (store.phone.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      store.phone,
                      textHeightBehavior: _textHeightBehavior,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        letterSpacing: 0,
                        height: 1.2,
                        color: palette.subtitle,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
