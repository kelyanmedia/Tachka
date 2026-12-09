import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/app_palette.dart';
import '../../../../core/widgets/product_grid_layout.dart';
import '../../../../core/widgets/section_arrow_icon.dart';
import '../models/home_models.dart';
import 'home_product_card.dart';

class ProductDetailProductSection extends StatelessWidget {
  const ProductDetailProductSection({
    super.key,
    required this.titleKey,
    required this.products,
    this.onTitleTap,
  });

  final String titleKey;
  final List<HomeProductItem> products;
  final VoidCallback? onTitleTap;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    if (products.isEmpty) return const SizedBox.shrink();

    final cardSpacing = ProductGridLayout.spacing(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: onTitleTap,
          behavior: HitTestBehavior.opaque,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  titleKey.tr(),
                  textHeightBehavior: _textHeightBehavior,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0,
                    height: 1.2,
                    color: palette.title,
                  ),
                ),
              ),
              SectionArrowIcon(
                color: palette.sectionArrow,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: HomeProductCard.totalHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            cacheExtent: 240,
            addAutomaticKeepAlives: false,
            clipBehavior: Clip.none,
            itemCount: products.length,
            separatorBuilder: (context, index) =>
                SizedBox(width: cardSpacing),
            itemBuilder: (context, index) {
              return HomeProductCard(product: products[index]);
            },
          ),
        ),
      ],
    );
  }
}
