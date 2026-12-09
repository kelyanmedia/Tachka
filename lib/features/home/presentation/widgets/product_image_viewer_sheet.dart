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
        barrierColor: Colors.black,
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

class _ProductImageViewerSheetState extends State<ProductImageViewerSheet> {
  late final PageController _pageController;
  final TransformationController _transform = TransformationController();
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _transform.dispose();
    super.dispose();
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
    final showIndicator = widget.images.length > 1;

    final navigator = Navigator.of(context);
    final zoomed = _transform.value.getMaxScaleOnAxis() > 1.01;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Dismissible(
        key: const ValueKey('product-image-viewer'),
        direction: zoomed ? DismissDirection.none : DismissDirection.down,
        onDismissed: (_) => navigator.pop(),
        child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            Column(
              children: [
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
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
                if (showIndicator)
                  Padding(
                    padding: EdgeInsets.fromLTRB(16, 0, 16, bottomPadding + 20),
                    child: HomeProductImageIndicator(
                      count: widget.images.length,
                      activeIndex: _currentIndex,
                      isOnDarkBackground: true,
                    ),
                  )
                else
                  SizedBox(height: bottomPadding + 16),
              ],
            ),
            Positioned(
              top: topPadding + 8,
              right: 16,
              child: IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}
