import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/images/network_image_cache.dart';
import '../../../../core/navigation/website_catalog_link.dart';
import '../../../banners/data/models/app_banner.dart';
import '../../../brands/data/models/app_brand.dart';
import '../../../brands/presentation/brand_catalog.dart';
import '../../../brands/presentation/providers/brands_provider.dart';

class HomePromoCarousel extends StatefulWidget {
  const HomePromoCarousel({
    super.key,
    required this.banners,
  });

  final List<AppBanner> banners;

  static const designWidth = 330.0;
  static const designHeight = 176.0;
  static const sizeExtra = 20.0;
  static const borderRadius = 24.0;
  static const contentPadding = 16.0;
  static const cardGap = 12.0;

  /// Each neighbor stays this fraction of the center card, on both sides.
  static const sidePeekFraction = 0.12;
  static const _slideDuration = Duration(milliseconds: 450);
  static const _autoPlayInterval = Duration(seconds: 4);

  static const textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  static double cardWidthFor(BuildContext context, [double? viewportWidth]) {
    return metricsFor(context, viewportWidth).cardWidth;
  }

  static double heightFor(BuildContext context, [double? contentWidth]) {
    return metricsFor(context, contentWidth).cardHeight;
  }

  static double _baseWidth(double viewport) {
    final fitted = (viewport - 2 * cardGap) / (1 + 2 * sidePeekFraction);
    if (fitted <= 0) return viewport;
    return fitted <= designWidth ? fitted : designWidth;
  }

  /// Center card plus the visible slice of each neighbor.
  static ({double cardWidth, double cardHeight, double peek}) metricsFor(
    BuildContext context, [
    double? viewportWidth,
  ]) {
    final viewport = viewportWidth ?? MediaQuery.sizeOf(context).width;
    final baseWidth = _baseWidth(viewport);
    final cardWidth = baseWidth + sizeExtra;
    final cardHeight = baseWidth * designHeight / designWidth + sizeExtra;
    final pageWidth = cardWidth + cardGap;
    final sideSpace = viewport <= pageWidth ? 0.0 : (viewport - pageWidth) / 2;
    final peek = (sideSpace - cardGap / 2).clamp(0.0, sideSpace);
    return (cardWidth: cardWidth, cardHeight: cardHeight, peek: peek);
  }

  @override
  State<HomePromoCarousel> createState() => _HomePromoCarouselState();
}

class _HomePromoCarouselState extends State<HomePromoCarousel>
    with WidgetsBindingObserver {
  PageController? _pageController;
  Timer? _autoPlayTimer;
  double _viewportFraction = 1;
  late int _page = _startPage;

  bool get _canSlide => widget.banners.length > 1;

  int get _startPage {
    final count = widget.banners.length;
    if (count <= 1) return 0;
    return count * 500;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didUpdateWidget(HomePromoCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.banners.length == widget.banners.length) {
      return;
    }
    _page = _startPage;
    if (_pageController?.hasClients ?? false) {
      _pageController!.jumpToPage(_page);
    }
    _startAutoPlay();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _autoPlayTimer?.cancel();
    _pageController?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _startAutoPlay();
    } else {
      _autoPlayTimer?.cancel();
    }
  }

  void _syncController(double viewportFraction) {
    if (_pageController != null &&
        (_viewportFraction - viewportFraction).abs() < 0.0001) {
      return;
    }

    final current = _pageController?.hasClients ?? false
        ? _pageController!.page?.round()
        : null;
    final fraction = viewportFraction;
    _viewportFraction = fraction;

    if (_pageController == null) {
      _pageController = PageController(
        initialPage: current ?? _page,
        viewportFraction: fraction,
      );
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || (_viewportFraction - fraction).abs() > 0.0001) return;
      final page = _pageController?.hasClients ?? false
          ? _pageController!.page?.round() ?? _page
          : _page;
      final oldController = _pageController;
      _pageController = null;
      oldController?.dispose();
      setState(() {
        _page = page;
        _pageController = PageController(
          initialPage: page,
          viewportFraction: fraction,
        );
      });
    });
  }

  void _startAutoPlay() {
    _autoPlayTimer?.cancel();
    if (!_canSlide) return;

    _autoPlayTimer = Timer.periodic(HomePromoCarousel._autoPlayInterval, (_) {
      final controller = _pageController;
      if (!mounted || controller == null || !controller.hasClients) return;
      final current = controller.page?.round() ?? _page;
      controller.animateToPage(
        current + 1,
        duration: HomePromoCarousel._slideDuration,
        curve: Curves.easeInOut,
      );
    });
  }

  bool _onScrollNotification(ScrollNotification notification) {
    if (notification.depth != 0) return false;
    if (notification is ScrollStartNotification &&
        notification.dragDetails != null) {
      _autoPlayTimer?.cancel();
    } else if (notification is ScrollEndNotification) {
      _startAutoPlay();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.banners.isEmpty) {
      return const SizedBox.shrink();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final viewport = constraints.maxWidth;
        final cardWidth = HomePromoCarousel.cardWidthFor(context, viewport);
        final cardHeight = HomePromoCarousel.heightFor(context, viewport);
        final pageWidth = _canSlide
            ? cardWidth + HomePromoCarousel.cardGap
            : cardWidth;
        final fraction = viewport <= 0
            ? 1.0
            : (pageWidth / viewport).clamp(0.01, 1.0);
        _syncController(fraction);

        final controller = _pageController;
        if (controller == null) {
          return SizedBox(height: cardHeight);
        }

        return _PromoCarouselAutoPlay(
          onReady: _startAutoPlay,
          child: SizedBox(
            height: cardHeight,
            child: Listener(
              behavior: HitTestBehavior.translucent,
              onPointerDown: (_) => _autoPlayTimer?.cancel(),
              onPointerUp: (_) => _startAutoPlay(),
              onPointerCancel: (_) => _startAutoPlay(),
              child: NotificationListener<ScrollNotification>(
                onNotification: _onScrollNotification,
                child: PageView.builder(
                  controller: controller,
                  clipBehavior: Clip.none,
                  padEnds: true,
                  physics: _canSlide
                      ? const PageScrollPhysics()
                      : const NeverScrollableScrollPhysics(),
                itemCount: _canSlide ? null : 1,
                onPageChanged: (page) => _page = page,
                itemBuilder: (context, index) {
                  final banner =
                      widget.banners[index % widget.banners.length];
                  return Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: _canSlide
                          ? HomePromoCarousel.cardGap / 2
                          : 0,
                    ),
                    child: _PromoBannerCard(
                      banner: banner,
                      cardWidth: cardWidth,
                    ),
                  );
                },
              ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Starts autoplay once after first layout — avoids scheduling from every build.
class _PromoCarouselAutoPlay extends StatefulWidget {
  const _PromoCarouselAutoPlay({
    required this.onReady,
    required this.child,
  });

  final VoidCallback onReady;
  final Widget child;

  @override
  State<_PromoCarouselAutoPlay> createState() => _PromoCarouselAutoPlayState();
}

class _PromoCarouselAutoPlayState extends State<_PromoCarouselAutoPlay> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onReady();
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _PromoBannerCard extends ConsumerStatefulWidget {
  const _PromoBannerCard({
    required this.banner,
    required this.cardWidth,
  });

  final AppBanner banner;
  final double cardWidth;

  @override
  ConsumerState<_PromoBannerCard> createState() => _PromoBannerCardState();
}

class _PromoBannerCardState extends ConsumerState<_PromoBannerCard> {
  static const _tapSlop = 24.0;

  int? _pointer;
  Offset? _down;

  AppBanner get banner => widget.banner;
  double get cardWidth => widget.cardWidth;

  void _openBrand() {
    final url = banner.ctaUrl;
    final brandSlug = WebsiteCatalogLink.brandId(url);
    if (brandSlug != null) {
      final title = banner.title.trim();
      context.push(
        RouteNames.brandPath(brandSlug),
        extra: title.isEmpty ? null : title,
      );
      return;
    }

    final brands = ref.read(brandsProvider).asData?.value ?? const <AppBrand>[];
    final matched = _brandMatchingTitle(brands, banner.title);
    if (matched != null) {
      openBrandProducts(context, matched);
      return;
    }

    final route = WebsiteCatalogLink.inAppRoute(url);
    if (route != null) {
      context.push(route);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final placeholder = ColoredBox(color: palette.surfaceMuted);
    const overlayTextColor = Colors.white;
    final title = banner.isLocalAsset ? banner.title.tr() : banner.title;
    final subtitle = banner.isLocalAsset ? banner.subtitle.tr() : banner.subtitle;
    final subtitleParts = _splitSubtitle(subtitle);
    final hasTextOverlay = title.isNotEmpty || subtitle.isNotEmpty;

    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (event) {
        if (_pointer != null) return;
        _pointer = event.pointer;
        _down = event.position;
      },
      onPointerUp: (event) {
        if (event.pointer != _pointer) return;
        final start = _down;
        _pointer = null;
        _down = null;
        if (start == null) return;
        if ((event.position - start).distance > _tapSlop) return;
        _openBrand();
      },
      onPointerCancel: (event) {
        if (event.pointer != _pointer) return;
        _pointer = null;
        _down = null;
      },
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(HomePromoCarousel.borderRadius),
        clipBehavior: Clip.antiAlias,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(HomePromoCarousel.borderRadius),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (banner.isLocalAsset)
                Image.asset(
                  banner.image,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => placeholder,
                )
              else if (banner.imageUrl.isNotEmpty)
                CachedNetworkImage(
                  imageUrl: banner.imageUrl,
                  fit: BoxFit.cover,
                  memCacheWidth: NetworkImageCache.pixels(
                    context,
                    cardWidth,
                    cap: 720,
                  ),
                  maxWidthDiskCache: NetworkImageCache.pixels(
                    context,
                    cardWidth,
                    cap: 720,
                  ),
                  placeholder: (context, url) => placeholder,
                  errorWidget: (context, url, error) => placeholder,
                )
              else
                placeholder,
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x66000000),
                        Color(0x14000000),
                        Color(0xCC000000),
                      ],
                      stops: [0, 0.42, 1],
                    ),
                  ),
                ),
              ),
              if (hasTextOverlay)
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.all(
                      HomePromoCarousel.contentPadding,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (title.isNotEmpty)
                          Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textHeightBehavior:
                                HomePromoCarousel.textHeightBehavior,
                            style: AppTextStyles.h4.copyWith(
                              height: 1,
                              color: overlayTextColor,
                            ),
                          )
                        else
                          const SizedBox.shrink(),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (subtitleParts.lead.isNotEmpty)
                              Text(
                                subtitleParts.lead,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                textHeightBehavior:
                                    HomePromoCarousel.textHeightBehavior,
                                style: AppTextStyles.body1.copyWith(
                                  height: 1.2,
                                  color: overlayTextColor,
                                ),
                              ),
                            if (subtitleParts.emphasis != null) ...[
                              if (subtitleParts.lead.isNotEmpty)
                                const SizedBox(height: 4),
                              Text(
                                subtitleParts.emphasis!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textHeightBehavior:
                                    HomePromoCarousel.textHeightBehavior,
                                style: AppTextStyles.h1.copyWith(
                                  height: 1,
                                  color: overlayTextColor,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PromoSubtitleParts {
  const _PromoSubtitleParts({
    required this.lead,
    this.emphasis,
  });

  final String lead;
  final String? emphasis;
}

AppBrand? _brandMatchingTitle(List<AppBrand> brands, String title) {
  final needle = title.trim().toLowerCase();
  if (needle.isEmpty) return null;
  for (final brand in brands) {
    final name = brand.name.trim().toLowerCase();
    final slug = brand.slug.trim().toLowerCase();
    if (name == needle || slug == needle) return brand;
    if (name.isNotEmpty && (needle.contains(name) || name.contains(needle))) {
      return brand;
    }
  }
  return null;
}

_PromoSubtitleParts _splitSubtitle(String subtitle) {
  final trimmed = subtitle.trim();
  if (trimmed.isEmpty) {
    return const _PromoSubtitleParts(lead: '');
  }

  final lines = trimmed
      .split('\n')
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty)
      .toList(growable: false);

  if (lines.length >= 2 && lines.last.contains('%')) {
    return _PromoSubtitleParts(
      lead: lines.sublist(0, lines.length - 1).join(' '),
      emphasis: lines.last,
    );
  }

  final percentMatch = RegExp(r'(\d+\s*%)').firstMatch(trimmed);
  if (percentMatch != null) {
    final emphasis = percentMatch.group(1)!;
    final lead = trimmed.replaceFirst(emphasis, '').trim();
    return _PromoSubtitleParts(lead: lead, emphasis: emphasis);
  }

  return _PromoSubtitleParts(lead: trimmed);
}
