import 'package:flutter/material.dart';

import 'app_shimmer.dart';
import 'product_grid_layout.dart';

enum PageLoadingShimmerKind {
  list,
  productGrid,
  categoryGrid,
  blogGrid,
  cart,
  article,
  form,
  chips,
  horizontalCards,
  loadMore,
  pickupTiles,
}

/// Full-page / section loading skeletons for list, grid, and detail screens.
class PageLoadingShimmer extends StatelessWidget {
  const PageLoadingShimmer.list({
    super.key,
    this.itemCount = 6,
    this.itemHeight = 125,
    this.radius = 16,
    this.padding = const EdgeInsets.fromLTRB(16, 0, 16, 24),
    this.separator = 12,
  }) : kind = PageLoadingShimmerKind.list,
       chipCount = 4;

  const PageLoadingShimmer.productGrid({
    super.key,
    this.itemCount = 6,
    this.padding = const EdgeInsets.fromLTRB(16, 0, 16, 24),
  }) : kind = PageLoadingShimmerKind.productGrid,
       itemHeight = 0,
       radius = 15,
       separator = 12,
       chipCount = 0;

  const PageLoadingShimmer.categoryGrid({
    super.key,
    this.itemCount = 8,
    this.padding = const EdgeInsets.all(16),
  }) : kind = PageLoadingShimmerKind.categoryGrid,
       itemHeight = 126,
       radius = 24,
       separator = 12,
       chipCount = 0;

  const PageLoadingShimmer.blogGrid({
    super.key,
    this.itemCount = 4,
    this.padding = const EdgeInsets.fromLTRB(16, 0, 16, 24),
  }) : kind = PageLoadingShimmerKind.blogGrid,
       itemHeight = 0,
       radius = 24,
       separator = 16,
       chipCount = 0;

  const PageLoadingShimmer.cart({
    super.key,
    this.itemCount = 4,
    this.padding = const EdgeInsets.symmetric(vertical: 16),
  }) : kind = PageLoadingShimmerKind.cart,
       itemHeight = 159,
       radius = 24,
       separator = 12,
       chipCount = 0;

  const PageLoadingShimmer.article({
    super.key,
    this.padding = const EdgeInsets.fromLTRB(16, 0, 16, 24),
  }) : kind = PageLoadingShimmerKind.article,
       itemCount = 1,
       itemHeight = 0,
       radius = 16,
       separator = 12,
       chipCount = 0;

  const PageLoadingShimmer.form({
    super.key,
    this.itemCount = 5,
    this.padding = const EdgeInsets.fromLTRB(16, 8, 16, 24),
  }) : kind = PageLoadingShimmerKind.form,
       itemHeight = 56,
       radius = 12,
       separator = 16,
       chipCount = 0;

  const PageLoadingShimmer.chips({
    super.key,
    this.chipCount = 4,
    this.padding = EdgeInsets.zero,
  }) : kind = PageLoadingShimmerKind.chips,
       itemCount = 0,
       itemHeight = 40,
       radius = 16,
       separator = 8;

  const PageLoadingShimmer.horizontalCards({
    super.key,
    this.itemCount = 2,
    this.itemHeight = 280,
    this.radius = 24,
    this.padding = EdgeInsets.zero,
  }) : kind = PageLoadingShimmerKind.horizontalCards,
       separator = 12,
       chipCount = 0;

  const PageLoadingShimmer.loadMore({super.key})
    : kind = PageLoadingShimmerKind.loadMore,
      itemCount = 0,
      itemHeight = 0,
      radius = 12,
      separator = 0,
      chipCount = 0,
      padding = EdgeInsets.zero;

  const PageLoadingShimmer.pickupTiles({
    super.key,
    this.itemCount = 3,
    this.padding = const EdgeInsets.symmetric(vertical: 8),
  }) : kind = PageLoadingShimmerKind.pickupTiles,
       itemHeight = 56,
       radius = 12,
       separator = 8,
       chipCount = 0;

  final PageLoadingShimmerKind kind;
  final int itemCount;
  final double itemHeight;
  final double radius;
  final double separator;
  final int chipCount;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: switch (kind) {
        PageLoadingShimmerKind.list => _ListBones(
          itemCount: itemCount,
          itemHeight: itemHeight,
          radius: radius,
          separator: separator,
          padding: padding,
        ),
        PageLoadingShimmerKind.productGrid => _ProductGridBones(
          itemCount: itemCount,
          padding: padding,
        ),
        PageLoadingShimmerKind.categoryGrid => _CategoryGridBones(
          itemCount: itemCount,
          padding: padding,
        ),
        PageLoadingShimmerKind.blogGrid => _BlogGridBones(
          itemCount: itemCount,
          padding: padding,
        ),
        PageLoadingShimmerKind.cart => _CartBones(
          itemCount: itemCount,
          padding: padding,
        ),
        PageLoadingShimmerKind.article => Padding(
          padding: padding,
          child: const SingleChildScrollView(
            physics: NeverScrollableScrollPhysics(),
            child: _ArticleBones(),
          ),
        ),
        PageLoadingShimmerKind.form => _FormBones(
          itemCount: itemCount,
          padding: padding,
        ),
        PageLoadingShimmerKind.chips => _ChipBones(
          chipCount: chipCount,
          padding: padding,
        ),
        PageLoadingShimmerKind.horizontalCards => _HorizontalCardBones(
          itemCount: itemCount,
          itemHeight: itemHeight,
          radius: radius,
          padding: padding,
        ),
        PageLoadingShimmerKind.loadMore => const _LoadMoreBones(),
        PageLoadingShimmerKind.pickupTiles => _PickupBones(
          itemCount: itemCount,
          padding: padding,
        ),
      },
    );
  }
}

class _ListBones extends StatelessWidget {
  const _ListBones({
    required this.itemCount,
    required this.itemHeight,
    required this.radius,
    required this.separator,
    required this.padding,
  });

  final int itemCount;
  final double itemHeight;
  final double radius;
  final double separator;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: padding,
      itemCount: itemCount,
      separatorBuilder: (_, _) => SizedBox(height: separator),
      itemBuilder: (_, _) => ShimmerBox(
        width: double.infinity,
        height: itemHeight,
        borderRadius: radius,
      ),
    );
  }
}

class _ProductGridBones extends StatelessWidget {
  const _ProductGridBones({required this.itemCount, required this.padding});

  final int itemCount;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      padding: padding,
      gridDelegate: ProductGridLayout.delegate(context),
      itemCount: itemCount,
      itemBuilder: (_, _) => const _ProductCardBone(),
    );
  }
}

class _ProductCardBone extends StatelessWidget {
  const _ProductCardBone();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: ShimmerBox(width: double.infinity, borderRadius: 15)),
        SizedBox(height: 10),
        ShimmerBox(width: 88, height: 16, borderRadius: 6),
        SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: ShimmerBox(height: 18, borderRadius: 6)),
            SizedBox(width: 8),
            ShimmerBox(width: 40, height: 40, borderRadius: 16),
          ],
        ),
      ],
    );
  }
}

class _CategoryGridBones extends StatelessWidget {
  const _CategoryGridBones({required this.itemCount, required this.padding});

  final int itemCount;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 12.0;
        final horizontal = padding
            .resolve(Directionality.of(context))
            .horizontal;
        final cellWidth = (constraints.maxWidth - horizontal - spacing * 2) / 3;
        final compact = cellWidth < 160;
        return GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          padding: padding,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: spacing,
            mainAxisSpacing: spacing,
            childAspectRatio: compact ? 0.92 : 188 / 126,
          ),
          itemCount: itemCount,
          itemBuilder: (_, _) => ShimmerBox(
            width: double.infinity,
            height: double.infinity,
            borderRadius: compact ? 18 : 24,
          ),
        );
      },
    );
  }
}

class _BlogGridBones extends StatelessWidget {
  const _BlogGridBones({required this.itemCount, required this.padding});

  final int itemCount;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      padding: padding,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.62,
      ),
      itemCount: itemCount,
      itemBuilder: (_, _) => const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShimmerBox(width: double.infinity, height: 132, borderRadius: 24),
          SizedBox(height: 12),
          ShimmerBox(width: double.infinity, height: 16, borderRadius: 6),
          SizedBox(height: 8),
          ShimmerBox(width: 90, height: 14, borderRadius: 6),
        ],
      ),
    );
  }
}

class _CartBones extends StatelessWidget {
  const _CartBones({required this.itemCount, required this.padding});

  final int itemCount;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: padding,
      itemCount: itemCount,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, _) => const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16),
        child: ShimmerBox(
          width: double.infinity,
          height: 159,
          borderRadius: 24,
        ),
      ),
    );
  }
}

class _ArticleBones extends StatelessWidget {
  const _ArticleBones();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ShimmerBox(width: double.infinity, height: 220, borderRadius: 16),
        SizedBox(height: 16),
        ShimmerBox(width: 220, height: 22, borderRadius: 8),
        SizedBox(height: 10),
        ShimmerBox(width: 140, height: 16, borderRadius: 6),
        SizedBox(height: 16),
        ShimmerBox(width: double.infinity, height: 14, borderRadius: 6),
        SizedBox(height: 8),
        ShimmerBox(width: double.infinity, height: 14, borderRadius: 6),
        SizedBox(height: 8),
        ShimmerBox(width: 240, height: 14, borderRadius: 6),
        SizedBox(height: 24),
        ShimmerBox(width: double.infinity, height: 88, borderRadius: 16),
        SizedBox(height: 12),
        ShimmerBox(width: double.infinity, height: 88, borderRadius: 16),
      ],
    );
  }
}

class _FormBones extends StatelessWidget {
  const _FormBones({required this.itemCount, required this.padding});

  final int itemCount;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: padding,
      itemCount: itemCount,
      separatorBuilder: (_, _) => const SizedBox(height: 16),
      itemBuilder: (_, _) => const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShimmerBox(width: 96, height: 14, borderRadius: 6),
          SizedBox(height: 8),
          ShimmerBox(width: double.infinity, height: 56, borderRadius: 12),
        ],
      ),
    );
  }
}

class _ChipBones extends StatelessWidget {
  const _ChipBones({required this.chipCount, required this.padding});

  final int chipCount;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: SizedBox(
        height: 40,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: chipCount,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (_, index) => ShimmerBox(
            width: index == 0 ? 72 : 96,
            height: 40,
            borderRadius: 16,
          ),
        ),
      ),
    );
  }
}

class _HorizontalCardBones extends StatelessWidget {
  const _HorizontalCardBones({
    required this.itemCount,
    required this.itemHeight,
    required this.radius,
    required this.padding,
  });

  final int itemCount;
  final double itemHeight;
  final double radius;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: SizedBox(
        height: itemHeight,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: itemCount,
          separatorBuilder: (_, _) => const SizedBox(width: 12),
          itemBuilder: (_, _) =>
              ShimmerBox(width: 280, height: itemHeight, borderRadius: radius),
        ),
      ),
    );
  }
}

class _LoadMoreBones extends StatelessWidget {
  const _LoadMoreBones();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: double.infinity,
      height: 72,
      child: Center(
        child: SizedBox(
          width: 120,
          child: ShimmerBox(height: 12, borderRadius: 6),
        ),
      ),
    );
  }
}

class _PickupBones extends StatelessWidget {
  const _PickupBones({required this.itemCount, required this.padding});

  final int itemCount;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Column(
        children: [
          for (var i = 0; i < itemCount; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            const ShimmerBox(
              width: double.infinity,
              height: 56,
              borderRadius: 12,
            ),
          ],
        ],
      ),
    );
  }
}
