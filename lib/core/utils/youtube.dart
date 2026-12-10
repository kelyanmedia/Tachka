/// YouTube links the admin may paste for a product video review.
abstract final class YouTube {
  static final _idPattern = RegExp(r'^[A-Za-z0-9_-]{11}$');

  /// Video id from watch / youtu.be / embed / shorts / live links,
  /// or null when [url] is not a YouTube video.
  static String? videoId(String url) {
    final uri = Uri.tryParse(url.trim());
    if (uri == null || !uri.hasScheme) return null;
    final host = uri.host.toLowerCase().replaceFirst(RegExp(r'^(www|m)\.'), '');
    final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();

    String? id;
    if (host == 'youtu.be') {
      id = segments.isNotEmpty ? segments.first : null;
    } else if (host == 'youtube.com' ||
        host == 'youtube-nocookie.com' ||
        host == 'music.youtube.com') {
      if (segments.isNotEmpty &&
          const {'embed', 'shorts', 'live', 'v', 'e'}.contains(segments.first)) {
        id = segments.length > 1 ? segments[1] : null;
      } else {
        id = uri.queryParameters['v'];
      }
    }
    if (id == null || !_idPattern.hasMatch(id)) return null;
    return id;
  }

  static bool isYouTube(String url) => videoId(url) != null;

  static String thumbnailUrl(String id) =>
      'https://img.youtube.com/vi/$id/hqdefault.jpg';

  static String watchUrl(String id) => 'https://www.youtube.com/watch?v=$id';
}
