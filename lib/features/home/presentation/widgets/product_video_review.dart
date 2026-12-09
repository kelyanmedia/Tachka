import 'package:chewie/chewie.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';
import '../../../../core/images/network_image_cache.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/theme_mode_notifier.dart';

class ProductVideoReview extends StatefulWidget {
  const ProductVideoReview({
    super.key,
    required this.videoUrl,
    required this.thumbnailPath,
    this.useHorizontalMargin = true,
    this.showTitle = true,
  });

  final String videoUrl;
  final String thumbnailPath;
  final bool useHorizontalMargin;
  final bool showTitle;

  static const _accentColor = Color(0xFFC09360);
  static const _previewHeight = 159.0;
  static const _previewRadius = 12.0;
  static const _horizontalMargin = 32.0;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  State<ProductVideoReview> createState() => _ProductVideoReviewState();
}

class _ProductVideoReviewState extends State<ProductVideoReview> {
  bool _isBusy = false;

  bool _isNetworkImage(String path) {
    return path.startsWith('http://') || path.startsWith('https://');
  }

  Widget _buildThumbnail(
    BuildContext context,
    String path,
    Color placeholderColor,
  ) {
    final placeholder = ColoredBox(color: placeholderColor);

    if (path.isEmpty) {
      return placeholder;
    }

    if (_isNetworkImage(path)) {
      return CachedNetworkImage(
        imageUrl: path,
        fit: BoxFit.cover,
        memCacheWidth: NetworkImageCache.pixels(context, 360),
        maxWidthDiskCache: NetworkImageCache.pixels(context, 360),
        placeholder: (_, _) => placeholder,
        errorWidget: (_, _, _) => placeholder,
      );
    }

    return Image.asset(
      path,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => placeholder,
    );
  }

  void _showUnavailableToast() {
    AppToast.showError(
      context,
      title: 'product.video_review'.tr(),
      subtitle: 'product.video_review_unavailable'.tr(),
    );
  }

  void _openPlayer(String videoUrl) {
    Navigator.of(context, rootNavigator: true).push(
      PageRouteBuilder<void>(
        opaque: true,
        fullscreenDialog: true,
        pageBuilder: (context, _, _) {
          return _ProductVideoPlayerPage(videoUrl: videoUrl);
        },
        transitionsBuilder: (context, animation, _, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  Future<void> _onTap() async {
    if (_isBusy) return;
    setState(() => _isBusy = true);
    try {
      final url = widget.videoUrl.trim();
      if (url.isEmpty) {
        await Future<void>.delayed(const Duration(milliseconds: 400));
        if (!mounted) return;
        _showUnavailableToast();
        return;
      }
      if (!mounted) return;
      _openPlayer(url);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final hasVideo = widget.videoUrl.trim().isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.showTitle) ...[
          Text(
            'product.video_review'.tr(),
            textHeightBehavior: ProductVideoReview._textHeightBehavior,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              letterSpacing: 0,
              height: 1.2,
              color: palette.title,
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (!hasVideo)
          Text(
            'product.video_review_unavailable'.tr(),
            textHeightBehavior: ProductVideoReview._textHeightBehavior,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              height: 1.4,
              color: palette.subtitle,
            ),
          )
        else
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: widget.useHorizontalMargin
                ? ProductVideoReview._horizontalMargin
                : 0,
          ),
          child: GestureDetector(
            onTap: _onTap,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(
                ProductVideoReview._previewRadius,
              ),
              child: SizedBox(
                width: double.infinity,
                height: ProductVideoReview._previewHeight,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _buildThumbnail(
                      context,
                      widget.thumbnailPath,
                      palette.surfaceMuted,
                    ),
                    Center(
                      child: Container(
                        width: 48,
                        height: 48,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          color: ProductVideoReview._accentColor,
                          shape: BoxShape.circle,
                        ),
                        child: _isBusy
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Colors.black,
                                ),
                              )
                            : const Icon(
                                Icons.play_arrow_rounded,
                                color: Colors.black,
                                size: 28,
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ProductVideoPlayerPage extends StatefulWidget {
  const _ProductVideoPlayerPage({required this.videoUrl});

  final String videoUrl;

  @override
  State<_ProductVideoPlayerPage> createState() => _ProductVideoPlayerPageState();
}

class _ProductVideoPlayerPageState extends State<_ProductVideoPlayerPage> {
  late final VideoPlayerController _videoController;
  ChewieController? _chewieController;
  bool _initFailed = false;
  bool _disposed = false;

  @override
  void initState() {
    super.initState();
    _hideSystemUi();
    _videoController = VideoPlayerController.networkUrl(
      Uri.parse(widget.videoUrl),
    );
    _initPlayer();
  }

  Future<void> _hideSystemUi() async {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);
  }

  Future<void> _restoreSystemUi() async {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);
    if (!mounted) return;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    ThemeModeNotifier.applyOverlayStyle(
      isDark
          ? ThemeModeNotifier.darkOverlay
          : ThemeModeNotifier.lightOverlay,
      force: true,
    );
  }

  Future<void> _initPlayer() async {
    try {
      await _videoController.initialize();
      if (_disposed || !mounted) return;
      final aspectRatio = _videoController.value.aspectRatio;
      setState(() {
        _chewieController = ChewieController(
          videoPlayerController: _videoController,
          autoPlay: true,
          looping: false,
          allowFullScreen: false,
          allowMuting: true,
          showOptions: false,
          aspectRatio: aspectRatio > 0 ? aspectRatio : 16 / 9,
          deviceOrientationsAfterFullScreen: const [
            DeviceOrientation.portraitUp,
          ],
          materialProgressColors: ChewieProgressColors(
            playedColor: const Color(0xFFC09360),
            handleColor: const Color(0xFFC09360),
            bufferedColor: Colors.white38,
            backgroundColor: Colors.white24,
          ),
        );
      });
    } catch (_) {
      if (_disposed || !mounted) return;
      setState(() => _initFailed = true);
    }
  }

  Future<void> _close() async {
    await _restoreSystemUi();
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _disposed = true;
    _chewieController?.dispose();
    _videoController.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        await _close();
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          fit: StackFit.expand,
          children: [
            Center(
              child: _initFailed
                  ? Icon(
                      Icons.videocam_off_outlined,
                      color: palette.surface,
                      size: 48,
                    )
                  : _chewieController != null &&
                          _videoController.value.isInitialized
                      ? Chewie(controller: _chewieController!)
                      : const CircularProgressIndicator(
                          color: Color(0xFFC09360),
                        ),
            ),
            Positioned(
              top: MediaQuery.paddingOf(context).top + 8,
              right: 8,
              child: IconButton(
                onPressed: _close,
                icon: Icon(Icons.close, color: palette.surface, size: 28),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
