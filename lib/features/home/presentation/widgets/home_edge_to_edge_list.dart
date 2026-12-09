import 'package:flutter/material.dart';

import '../theme/home_layout.dart';

/// Horizontal list that paints to the screen edges while keeping items
/// aligned with [HomeLayout.screenHorizontalPadding].
class HomeEdgeToEdgeList extends StatelessWidget {
  const HomeEdgeToEdgeList({
    super.key,
    required this.height,
    required this.itemCount,
    required this.separatorBuilder,
    required this.itemBuilder,
    this.controller,
    this.physics,
    this.cacheExtent = 240,
  });

  final double height;
  final int itemCount;
  final IndexedWidgetBuilder separatorBuilder;
  final NullableIndexedWidgetBuilder itemBuilder;
  final ScrollController? controller;
  final ScrollPhysics? physics;
  final double cacheExtent;

  static const _inset = HomeLayout.screenHorizontalPadding;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth + _inset * 2;
          return OverflowBox(
            alignment: Alignment.center,
            minWidth: width,
            maxWidth: width,
            child: SizedBox(
              width: width,
              height: height,
              child: ListView.separated(
                controller: controller,
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                padding: const EdgeInsets.symmetric(horizontal: _inset),
                cacheExtent: cacheExtent,
                addAutomaticKeepAlives: false,
                physics: physics,
                itemCount: itemCount,
                separatorBuilder: separatorBuilder,
                itemBuilder: itemBuilder,
              ),
            ),
          );
        },
      ),
    );
  }
}
