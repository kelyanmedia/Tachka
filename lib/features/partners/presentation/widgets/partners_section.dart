import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../app/theme/app_palette.dart';
import '../../../../core/images/network_image_cache.dart';
import '../../data/models/app_partner.dart';

class PartnersSection extends StatelessWidget {
  const PartnersSection({
    super.key,
    required this.partners,
  });

  final List<AppPartner> partners;

  static const cardRadius = 16.0;
  static const cardGap = 12.0;
  static const logoPadding = 20.0;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context) {
    if (partners.isEmpty) return const SizedBox.shrink();

    final palette = context.palette;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'about_app.partners_title'.tr(),
          textHeightBehavior: _textHeightBehavior,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            letterSpacing: 0,
            height: 1.2,
            color: palette.title,
          ),
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final cardWidth = (constraints.maxWidth - cardGap) / 2;
            return Wrap(
              spacing: cardGap,
              runSpacing: 20,
              children: [
                for (final partner in partners)
                  SizedBox(
                    width: cardWidth,
                    child: _PartnerCard(partner: partner),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _PartnerCard extends StatelessWidget {
  const _PartnerCard({required this.partner});

  final AppPartner partner;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final description = partner.description.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AspectRatio(
          aspectRatio: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(PartnersSection.cardRadius),
            ),
            child: Padding(
              padding: const EdgeInsets.all(PartnersSection.logoPadding),
              child: _PartnerLogo(
                url: partner.logoUrl,
                isSvg: partner.isSvgLogo,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          partner.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          textHeightBehavior: PartnersSection._textHeightBehavior,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            letterSpacing: 0,
            height: 1.2,
            color: palette.title,
          ),
        ),
        if (description.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            description,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              height: 1.35,
              color: palette.subtitle,
            ),
          ),
        ],
      ],
    );
  }
}

class _PartnerLogo extends StatelessWidget {
  const _PartnerLogo({
    required this.url,
    required this.isSvg,
  });

  final String url;
  final bool isSvg;

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) return const SizedBox.shrink();

    if (isSvg) {
      return SvgPicture.network(
        url,
        fit: BoxFit.contain,
        alignment: Alignment.center,
        placeholderBuilder: (_) => const SizedBox.shrink(),
      );
    }

    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.contain,
      alignment: Alignment.center,
      memCacheWidth: NetworkImageCache.pixels(context, 220),
      maxWidthDiskCache: NetworkImageCache.pixels(context, 220),
    );
  }
}
