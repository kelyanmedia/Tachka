import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/images/network_image_cache.dart';
import '../../../../core/widgets/app_shimmer.dart';
import 'home_product_image_indicator.dart';

class ProductImageViewerSheet extends StatefulWidget {
  const ProductImageViewerSheet({
    super.key,
    required this.images,
    this.initialIndex = 0,
    this.heroScope = 'product',
  });

  final List<String> images;
  final int initialIndex;
  final String heroScope;

  static String heroTag(String scope, String path, int index) {
    return 'product-image-$scope-$index-${path.hashCode}';
  }

  static Future<void> show({
    required BuildContext context,
    required List<String> images,
    int initialIndex = 0,
    String heroScope = 'product',
  }) {
    final paths = images
        .map((path) => path.trim())
        .where((path) => path.isNotEmpty)
        .toList(growable: false);
    if (paths.isEmpty) return Future.value();

    final index = initialIndex.clamp(0, paths.length - 1);

    return Navigator.of(context, rootNavigator: true).push<void>(
      PageRouteBuilder<void>(
        opaque: false,
        fullscreenDialog: true,
        transitionDuration: const Duration(milliseconds: 320),
        reverseTransitionDuration: const Duration(milliseconds: 260),
        pageBuilder: (context, animation, secondaryAnimation) {
          return ProductImageViewerSheet(
            images: paths,
            initialIndex: index,
            heroScope: heroScope,
          );
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  @override
  State<ProductImageViewerSheet> createState() =>
      _ProductImageViewerSheetState();
}

class _ProductImageViewerSheetState extends State<ProductImageViewerSheet>
    with SingleTickerProviderStateMixin {
  /// Vertical drag (up or down) longer than this closes the viewer.
  static const _dismissDistance = 110.0;

  /// A fast flick closes the viewer even if the drag was short.
  static const _dismissVelocity = 700.0;

  /// Pulling past the first / last photo by this much closes the viewer.
  static const _edgePullToClose = 56.0;

  late final PageController _pageController;
  final TransformationController _transform = TransformationController();
  late final AnimationController _settle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
  )..addListener(_onSettleTick);
  late int _currentIndex;

  double _dragDy = 0;
  double _settleFromDy = 0;
  double _edgeOverscroll = 0;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _settle.dispose();
    _pageController.dispose();
    _transform.dispose();
    super.dispose();
  }

  bool get _isZoomed => _transform.value.getMaxScaleOnAxis() > 1.01;

  void _close() {
    if (_closing) return;
    _closing = true;
    Navigator.of(context).pop();
  }

  void _onSettleTick() {
    setState(() {
      _dragDy = _settleFromDy * (1 - Curves.easeOut.transform(_settle.value));
    });
  }

  void _onVerticalDragStart(DragStartDetails details) {
    _settle.stop();
  }

  void _onVerticalDragUpdate(DragUpdateDetails details) {
    if (_closing) return;
    setState(() => _dragDy += details.delta.dy);
  }

  void _onVerticalDragEnd(DragEndDetails details) {
    if (_closing) return;
    final velocity = details.velocity.pixelsPerSecond.dy.abs();
    if (_dragDy.abs() > _dismissDistance || velocity > _dismissVelocity) {
      _close();
      return;
    }
    _settleFromDy = _dragDy;
    _settle.forward(from: 0);
  }

  /// Swiping left on the last photo / right on the first one closes.
  bool _onPageScroll(ScrollNotification notification) {
    if (_closing || notification.depth != 0) return false;

    if (notification is ScrollStartNotification) {
      _edgeOverscroll = 0;
    } else if (notification is ScrollUpdateNotification &&
        notification.dragDetails != null) {
      final metrics = notification.metrics;
      final past = metrics.pixels < metrics.minScrollExtent
          ? metrics.minScrollExtent - metrics.pixels
          : metrics.pixels > metrics.maxScrollExtent
              ? metrics.pixels - metrics.maxScrollExtent
              : 0.0;
      if (past > _edgePullToClose) _close();
    } else if (notification is OverscrollNotification &&
        notification.dragDetails != null) {
      // Clamping physics report the pull as overscroll instead of pixels.
      _edgeOverscroll += notification.overscroll.abs();
      if (_edgeOverscroll > _edgePullToClose) _close();
    }
    return false;
  }

  bool _isNetworkImage(String path) {
    return path.startsWith('http://') || path.startsWith('https://');
  }

  Widget _buildImage(String path) {
    if (_isNetworkImage(path)) {
      return CachedNetworkImage(
        imageUrl: path,
        fit: BoxFit.contain,
        memCacheWidth: NetworkImageCache.pixels(
          context,
          MediaQuery.sizeOf(context).width,
        ),
        maxWidthDiskCache: NetworkImageCache.pixels(
          context,
          MediaQuery.sizeOf(context).width,
        ),
        placeholder: (_, __) => const Center(
          child: AppShimmer(
            child: ShimmerBox(
              width: 180,
              height: 180,
              borderRadius: 16,
            ),
          ),
        ),
        errorWidget: (_, __, ___) => const SizedBox.shrink(),
      );
    }

    return Image.asset(
      path,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => const SizedBox.shrink(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final screenHeight = MediaQuery.sizeOf(context).height;
    final showIndicator = widget.images.length > 1;
    final zoomed = _isZoomed;

    // Background and controls fade out while the photo is dragged away.
    final dragProgress =
        (_dragDy.abs() / (screenHeight * 0.5)).clamp(0.0, 1.0);
    final backgroundOpacity = 1 - dragProgress * 0.75;
    final chromeOpacity = (1 - dragProgress * 2).clamp(0.0, 1.0);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.black.withValues(alpha: backgroundOpacity),
        body: Stack(
          children: [
            Column(
              children: [
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onVerticalDragStart: zoomed ? null : _onVerticalDragStart,
                    onVerticalDragUpdate:
                        zoomed ? null : _onVerticalDragUpdate,
                    onVerticalDragEnd: zoomed ? null : _onVerticalDragEnd,
                    child: Transform.translate(
                      offset: Offset(0, _dragDy),
                      child: NotificationListener<ScrollNotification>(
                        onNotification: _onPageScroll,
                        child: PageView.builder(
                          controller: _pageController,
                          physics: zoomed
                              ? const NeverScrollableScrollPhysics()
                              // Always scrollable: a single photo can
                              // still be pulled sideways to close.
                              : const BouncingScrollPhysics(
                                  parent: AlwaysScrollableScrollPhysics(),
                                ),
                          itemCount: widget.images.length,
                          onPageChanged: (index) {
                            _transform.value = Matrix4.identity();
                            setState(() => _currentIndex = index);
                          },
                          itemBuilder: (context, index) {
                            final path = widget.images[index];
                            final image = InteractiveViewer(
                              transformationController:
                                  index == _currentIndex ? _transform : null,
                              minScale: 1,
                              maxScale: 4,
                              panEnabled: zoomed,
                              onInteractionEnd: (_) {
                                if (mounted) setState(() {});
                              },
                              child: _buildImage(path),
                            );
                            if (index != widget.initialIndex) return image;
                            return Hero(
                              tag: ProductImageViewerSheet.heroTag(
                                widget.heroScope,
                                path,
                                index,
                              ),
                              child: image,
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
                if (showIndicator)
                  Opacity(
                    opacity: chromeOpacity,
                    child: Padding(
                      padding:
                          EdgeInsets.fromLTRB(16, 0, 16, bottomPadding + 20),
                      child: HomeProductImageIndicator(
                        count: widget.images.length,
                        activeIndex: _currentIndex,
                        isOnDarkBackground: true,
                      ),
                    ),
                  )
                else
                  SizedBox(height: bottomPadding + 16),
              ],
            ),
            Positioned(
              top: topPadding + 8,
              right: 16,
              child: Opacity(
                opacity: chromeOpacity,
                child: IconButton(
                  onPressed: _close,
                  icon: const Icon(Icons.close_rounded, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
