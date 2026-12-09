import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../auth/presentation/providers/auth_session_provider.dart';
import '../data/onboarding_pages.dart';
import '../providers/onboarding_provider.dart';
import '../widgets/onboarding_button.dart';
import '../widgets/onboarding_image.dart';
import '../widgets/onboarding_page_indicator.dart';
import '../theme/onboarding_theme.dart';
import '../widgets/onboarding_text.dart';
import 'onboarding_final_page.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  late final PageController _pageController;

  int get _imagePageCount => OnboardingPages.items.length;

  int get _totalPageCount => _imagePageCount + 1;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(onboardingScreenProvider.notifier).state = 0;
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    ref.read(onboardingScreenProvider.notifier).state = index;
  }

  bool _isWelcomePage(int page) => page >= _imagePageCount;

  String _primaryButtonLabel(int pageIndex) {
    if (pageIndex == _imagePageCount - 1) {
      return 'onboarding.start_shopping'.tr();
    }
    return 'onboarding.next'.tr();
  }

  Future<void> _onNext() async {
    final currentPage = ref.read(onboardingScreenProvider);
    if (_isWelcomePage(currentPage)) return;

    await _pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _onRegister() async {
    await persistOnboardingCompleted();
    ref.read(onboardingCompletedProvider.notifier).state = true;
    if (!mounted) return;
    context.go(RouteNames.register);
  }

  Future<void> _onGuest() async {
    await persistOnboardingCompleted();
    ref.read(onboardingCompletedProvider.notifier).state = true;
    ref.read(authSessionProvider.notifier).state = const AuthSession.guest();
    if (!mounted) return;
    context.go(RouteNames.home);
  }

  @override
  Widget build(BuildContext context) {
    final currentPage = ref.watch(onboardingScreenProvider);
    final pages = OnboardingPages.items;
    final isWelcomePage = _isWelcomePage(currentPage);
    final page = isWelcomePage ? null : pages[currentPage];

    return Scaffold(
      backgroundColor: isWelcomePage
          ? AppColors.black
          : OnboardingTheme.scaffoldBackground(context),
      body: Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.none,
        children: [
          PageView.builder(
            controller: _pageController,
            onPageChanged: _onPageChanged,
            itemCount: _totalPageCount,
            itemBuilder: (context, index) {
              if (_isWelcomePage(index)) {
                return OnboardingFinalPage(
                  onRegister: _onRegister,
                  onGuest: _onGuest,
                );
              }
              return OnboardingImage(imagePath: pages[index].image);
            },
          ),
          if (!isWelcomePage && page != null)
            Align(
              alignment: Alignment.bottomCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: OnboardingTheme.sheetDesignWidth,
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: OnboardingTheme.sheetHeight,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: OnboardingTheme.bottomSheetColor(context),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(OnboardingTheme.sheetTopRadius),
                        topRight: Radius.circular(OnboardingTheme.sheetTopRadius),
                      ),
                    ),
                    child: Padding(
                      padding: OnboardingTheme.sheetPadding,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            children: [
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 250),
                                child: OnboardingText(
                                  key: ValueKey(currentPage),
                                  title: page.titleKey.tr(),
                                ),
                              ),
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 250),
                                child: page.descriptionKey.tr().trim().isEmpty
                                    ? const SizedBox.shrink(
                                        key: ValueKey('sub-empty'),
                                      )
                                    : OnboardingTextSub(
                                        key: ValueKey('sub-$currentPage'),
                                        description: page.descriptionKey.tr(),
                                      ),
                              ),
                            ],
                          ),
                          OnboardingPageIndicator(
                            count: _imagePageCount,
                            currentIndex: currentPage,
                          ),
                          OnboardingButton(
                            label: _primaryButtonLabel(currentPage),
                            onPressed: _onNext,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
