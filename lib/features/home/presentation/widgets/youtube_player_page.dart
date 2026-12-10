import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/utils/youtube.dart';

/// Plays a YouTube review inside the app (the official embedded player in a
/// web view), so the customer does not leave the product page.
class YouTubePlayerPage extends StatefulWidget {
  const YouTubePlayerPage({super.key, required this.videoId});

  final String videoId;

  static Future<void> open(BuildContext context, String videoId) {
    return Navigator.of(context, rootNavigator: true).push(
      PageRouteBuilder<void>(
        opaque: true,
        fullscreenDialog: true,
        pageBuilder: (_, _, _) => YouTubePlayerPage(videoId: videoId),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  State<YouTubePlayerPage> createState() => _YouTubePlayerPageState();
}

class _YouTubePlayerPageState extends State<YouTubePlayerPage> {
  late final WebViewController _controller;
  bool _loading = true;

  /// The embed must be served from a real origin: YouTube refuses embeds
  /// without a referrer ("Error 153"). The site's origin is used.
  static String get _origin => Uri.parse(AppConfig.websiteBaseUrl).origin;

  @override
  void initState() {
    super.initState();

    final PlatformWebViewControllerCreationParams params;
    if (WebViewPlatform.instance is WebKitWebViewPlatform) {
      params = WebKitWebViewControllerCreationParams(
        allowsInlineMediaPlayback: true,
        mediaTypesRequiringUserAction: const <PlaybackMediaTypes>{},
      );
    } else {
      params = const PlatformWebViewControllerCreationParams();
    }

    final controller = WebViewController.fromPlatformCreationParams(params)
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.black)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) {
            if (mounted) setState(() => _loading = false);
          },
          onNavigationRequest: (request) {
            if (!request.isMainFrame) return NavigationDecision.navigate;
            final uri = Uri.tryParse(request.url);
            if (uri == null || uri.origin == _origin) {
              return NavigationDecision.navigate;
            }
            // «Смотреть на YouTube», logo, related videos → the YouTube app.
            launchUrl(uri, mode: LaunchMode.externalApplication);
            return NavigationDecision.prevent;
          },
        ),
      );

    final platform = controller.platform;
    if (platform is AndroidWebViewController) {
      platform.setMediaPlaybackRequiresUserGesture(false);
    }

    controller.loadHtmlString(_html(widget.videoId), baseUrl: '$_origin/');
    _controller = controller;
  }

  String _html(String id) {
    final query = Uri(queryParameters: {
      'autoplay': '1',
      'playsinline': '1',
      'rel': '0',
      'modestbranding': '1',
      'origin': _origin,
    }).query;
    return '''
<!DOCTYPE html>
<html>
<head>
<meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1, user-scalable=no">
<meta name="referrer" content="strict-origin-when-cross-origin">
<style>
  html, body { margin: 0; padding: 0; height: 100%; background: #000; overflow: hidden; }
  .wrap { position: absolute; inset: 0; display: flex; align-items: center; }
  iframe { width: 100%; aspect-ratio: 16 / 9; border: 0; }
</style>
</head>
<body>
<div class="wrap">
  <iframe
    src="https://www.youtube.com/embed/$id?$query"
    allow="autoplay; encrypted-media; picture-in-picture; fullscreen"
    referrerpolicy="strict-origin-when-cross-origin"
    allowfullscreen></iframe>
</div>
</body>
</html>
''';
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          fit: StackFit.expand,
          children: [
            Padding(
              padding: EdgeInsets.only(top: top + 56),
              child: WebViewWidget(
                controller: _controller,
                gestureRecognizers: const {},
              ),
            ),
            if (_loading)
              const Center(
                child: CircularProgressIndicator(color: Color(0xFFC09360)),
              ),
            Positioned(
              top: top + 4,
              left: 4,
              right: 4,
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: Colors.white, size: 28),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'YouTube',
                    onPressed: () => launchUrl(
                      Uri.parse(YouTube.watchUrl(widget.videoId)),
                      mode: LaunchMode.externalApplication,
                    ),
                    icon: const Icon(
                      Icons.open_in_new_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
