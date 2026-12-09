import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

enum SocialShareNetwork { instagram, telegram, facebook }

abstract final class SocialShare {
  static Future<void> share({
    required BuildContext context,
    required SocialShareNetwork network,
    required String title,
    required String url,
  }) async {
    final text = title.trim();
    final link = url.trim();
    if (link.isEmpty) return;

    switch (network) {
      case SocialShareNetwork.telegram:
        await _openTelegram(text: text, url: link);
      case SocialShareNetwork.facebook:
        await _openFacebook(url: link);
      case SocialShareNetwork.instagram:
        await _shareInstagram(context, text: text, url: link);
    }
  }

  static Future<void> _openTelegram({
    required String text,
    required String url,
  }) async {
    final encodedUrl = Uri.encodeComponent(url);
    final encodedText = Uri.encodeComponent(text);
    await _openFirst([
      Uri.parse('tg://msg_url?url=$encodedUrl&text=$encodedText'),
      Uri.parse(
        'https://t.me/share/url?url=$encodedUrl&text=$encodedText',
      ),
    ]);
  }

  static Future<void> _openFacebook({required String url}) async {
    final encodedUrl = Uri.encodeComponent(url);
    final sharer =
        'https://www.facebook.com/sharer/sharer.php?u=$encodedUrl';
    await _openFirst([
      Uri.parse('fb://facewebmodal/f?href=$encodedUrl'),
      Uri.parse(sharer),
    ]);
  }

  static Future<void> _shareInstagram(
    BuildContext context, {
    required String text,
    required String url,
  }) async {
    final payload = text.isEmpty ? url : '$text\n$url';
    await Clipboard.setData(ClipboardData(text: payload));

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('blog.instagram_share_hint'.tr())),
      );
    }

    await _openFirst([
      Uri.parse('instagram://app'),
      Uri.parse('https://www.instagram.com/'),
    ]);
  }

  static Future<void> _openFirst(List<Uri> uris) async {
    for (final uri in uris) {
      if (await _tryOpen(uri)) return;
    }
  }

  static Future<bool> _tryOpen(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}
