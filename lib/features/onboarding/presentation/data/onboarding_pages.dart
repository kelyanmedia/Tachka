import '../../../../app/theme/app_assets.dart';
import '../models/onboarding_items.dart';

abstract final class OnboardingPages {
  static const List<OnboardingItem> items = [
    OnboardingItem(
      image: ResImages.onBoardBackground,
      titleKey: 'onboarding.slide1.title',
      descriptionKey: 'onboarding.slide1.description',
    ),
    OnboardingItem(
      image: ResImages.onBoardBackground2,
      titleKey: 'onboarding.slide2.title',
      descriptionKey: 'onboarding.slide2.description',
    ),
    OnboardingItem(
      image: ResImages.onBoardBackground3,
      titleKey: 'onboarding.slide3.title',
      descriptionKey: 'onboarding.slide3.description',
    ),
  ];
}
