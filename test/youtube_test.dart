import 'package:carpro_uz/core/utils/youtube.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('extracts the video id from common YouTube links', () {
    const id = 'dQw4w9WgXcQ';
    for (final url in [
      'https://www.youtube.com/watch?v=$id',
      'https://youtube.com/watch?v=$id&t=42s',
      'https://m.youtube.com/watch?v=$id',
      'https://youtu.be/$id',
      'https://youtu.be/$id?si=abc',
      'https://www.youtube.com/embed/$id',
      'https://www.youtube.com/shorts/$id',
      'https://www.youtube.com/live/$id',
      'https://www.youtube-nocookie.com/embed/$id',
    ]) {
      expect(YouTube.videoId(url), id, reason: url);
    }
  });

  test('other links are not YouTube', () {
    expect(YouTube.videoId('https://carpro.uz/storage/review.mp4'), isNull);
    expect(YouTube.videoId('https://www.youtube.com/channel/abc'), isNull);
    expect(YouTube.videoId(''), isNull);
  });
}
