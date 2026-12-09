import '../../../app/theme/app_assets.dart';
import '../../../core/localization/localized_text.dart';

/// Local 3D catalog icons from Figma — used instead of API images.
String? localCategoryImageFor({
  required String slug,
  LocalizedText? name,
  String description = '',
}) {
  final haystack = [
    slug,
    if (name != null) ...[
      name.resolve(languageCode: 'ru'),
      name.resolve(languageCode: 'uz'),
      name.resolve(languageCode: 'en'),
    ],
    description,
  ].join(' ').toLowerCase();

  if (haystack.trim().isEmpty) return null;

  if (_hasAny(haystack, const [
    'osveziteli',
    'освежител',
    'freshener',
    'havo',
  ])) {
    return ResImages.categoryAirFreshener;
  }
  if (_hasAny(haystack, const [
    'razliv',
    'разлив',
  ])) {
    return ResImages.categoryRazliv;
  }

  if (_hasAny(haystack, const [
    'круг',
    'круги',
    'pad',
    'pads',
    'disc',
    'диск',
    'disk',
  ])) {
    return ResImages.categoryPolishingPad;
  }
  if (_hasAny(haystack, const ['ppf', 'пленк', 'плёнк', 'film'])) {
    return ResImages.categoryPpf3d;
  }
  if (_hasAny(haystack, const [
    'shampoo',
    'шампунь',
    'шампуни',
    'shampun',
    'автошампунь',
    'avtoshampun',
  ])) {
    return ResImages.categoryShampoo;
  }
  if (_hasAny(haystack, const [
    'interior',
    'интерьер',
    'interyer',
    'salon',
    'салон',
  ])) {
    return ResImages.categoryInterior;
  }
  if (_hasAny(haystack, const [
    'exterior',
    'экстерьер',
    'eksteryer',
    'кузов',
    'kuzov',
  ])) {
    return ResImages.categoryExterior;
  }
  if (_hasAny(haystack, const [
    'accessor',
    'аксессуар',
    'aksessuar',
  ])) {
    return ResImages.categoryAccessories;
  }
  if (_hasAny(haystack, const [
    'cleaner',
    'очистител',
    'tozalagich',
    'tozalovchi',
  ])) {
    return ResImages.categoryCleaners;
  }
  if (_hasAny(haystack, const [
    'polish',
    'полир',
    'polirov',
  ])) {
    return ResImages.categoryPolishing;
  }

  return null;
}

bool _hasAny(String haystack, List<String> needles) {
  for (final needle in needles) {
    if (haystack.contains(needle)) return true;
  }
  return false;
}
