import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/widgets/app_back_arrow.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/page_loading_shimmer.dart';

import '../../../../core/widgets/figma_effect100_surface.dart';
import '../../../../core/widgets/tap_area.dart';
import '../../../../app/theme/app_bottom_sheet_theme.dart';
import '../../../../core/network/api_exception.dart';
import '../../../auth/presentation/theme/auth_theme.dart';
import '../../../checkout/presentation/widgets/checkout_input_field.dart';
import '../../../checkout/presentation/widgets/checkout_phone_field.dart';
import '../../data/models/update_profile_request.dart';
import '../models/user_profile.dart';
import '../providers/user_profile_provider.dart';
import '../widgets/profile_avatar.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../auth/presentation/widgets/auth_primary_button.dart';

class MyDataScreen extends ConsumerStatefulWidget {
  const MyDataScreen({super.key});

  static const horizontalPadding = 16.0;
  static const avatarSize = 56.0;
  static const headerToContentGap = 16.0;
  static const fieldSpacing = 16.0;
  static const changePhotoHeight = 40.0;
  static const changePhotoMinWidth = 129.0;
  static const changePhotoRadius = 16.0;
  static const changePhotoPaddingH = 12.0;
  static const changePhotoPaddingV = 4.0;
  static const bottomPanelTopRadius = 40.0;
  static const bottomPanelPadding = 24.0;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  ConsumerState<MyDataScreen> createState() => _MyDataScreenState();
}

class _MyDataScreenState extends ConsumerState<MyDataScreen> {
  late final TextEditingController _fullNameController;
  late final TextEditingController _birthDateController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;

  DateTime? _birthDate;
  bool _hydratedFromRemote = false;
  bool _isSaving = false;
  bool _isUploadingAvatar = false;
  String? _localAvatarPath;
  final _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    final profile = ref.read(userProfileProvider);
    _birthDate = profile.birthDate;
    _fullNameController = TextEditingController(text: profile.fullName);
    _birthDateController = TextEditingController(
      text: _formatBirthDate(profile.birthDate),
    );
    _phoneController = TextEditingController(text: profile.phone);
    _emailController = TextEditingController(text: profile.email);
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _birthDateController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _applyProfile(UserProfile profile) {
    _birthDate = profile.birthDate;
    _fullNameController.text = profile.fullName;
    _birthDateController.text = _formatBirthDate(profile.birthDate);
    _phoneController.text = profile.phone;
    _emailController.text = profile.email;
  }

  String _formatBirthDate(DateTime? date) {
    if (date == null) return '';
    return DateFormat('dd.MM.yyyy').format(date);
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(now.year - 25),
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (picked == null) return;

    setState(() {
      _birthDate = picked;
      _birthDateController.text = _formatBirthDate(picked);
    });
  }

  Future<void> _save() async {
    if (_isSaving) return;

    FocusScope.of(context).unfocus();

    final fullName = _fullNameController.text.trim();
    final phone = _phoneController.text.trim();
    final email = _emailController.text.trim();

    if (fullName.isEmpty || phone.isEmpty) {
      AppToast.show(context, 'profile.fill_required'.tr());
      return;
    }

    if (email.isNotEmpty && !email.contains('@')) {
      AppToast.show(context, 'newsletter.invalid_email'.tr());
      return;
    }

    final remote = ref.read(remoteUserProfileProvider).asData?.value;
    final locale = remote?.locale.isNotEmpty == true
        ? remote!.locale
        : context.locale.languageCode;
    final subscribeNews = remote?.subscribeNews ?? true;

    setState(() => _isSaving = true);

    try {
      final result = await updateUserProfile(
        ref,
        request: UpdateProfileRequest(
          name: fullName,
          birthday: _birthDate,
          phone: phone,
          email: email,
          locale: locale,
          subscribeNews: subscribeNews,
        ),
      );

      if (!mounted) return;

      // Re-bind fields from the saved profile (server + local merge).
      _applyProfile(ref.read(userProfileProvider));

      ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
      AppToast.show(
        context,
        result.message.isNotEmpty
            ? result.message
            : 'profile.save_success'.tr(),
      );
      context.pop();
    } on ApiException catch (error) {
      if (!mounted) return;
      AppToast.show(context, error.message);
    } catch (_) {
      if (!mounted) return;
      AppToast.show(context, 'auth.request_failed'.tr());
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _pickAndUploadAvatar() async {
    if (_isUploadingAvatar || _isSaving) return;

    final currentAvatar = ref.read(userProfileProvider).avatarPath?.trim() ?? '';
    final hasAvatar = currentAvatar.isNotEmpty ||
        (_localAvatarPath != null && _localAvatarPath!.trim().isNotEmpty);

    final action = await showModalBottomSheet<_AvatarSheetAction>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final palette = context.palette;
        return DecoratedBox(
          decoration: AppBottomSheetTheme.sheetDecoration(context),
          child: Material(
            color: Colors.transparent,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(
                      leading: Icon(Icons.photo_library_outlined,
                          color: palette.title),
                      title: Text(
                        'profile.avatar_from_gallery'.tr(),
                        style: TextStyle(color: palette.title),
                      ),
                      onTap: () => Navigator.pop(
                        context,
                        _AvatarSheetAction.gallery,
                      ),
                    ),
                    ListTile(
                      leading: Icon(Icons.photo_camera_outlined,
                          color: palette.title),
                      title: Text(
                        'profile.avatar_from_camera'.tr(),
                        style: TextStyle(color: palette.title),
                      ),
                      onTap: () =>
                          Navigator.pop(context, _AvatarSheetAction.camera),
                    ),
                    if (hasAvatar)
                      ListTile(
                        leading: Icon(Icons.delete_outline_rounded,
                            color: palette.title),
                        title: Text(
                          'profile.avatar_remove'.tr(),
                          style: TextStyle(color: palette.title),
                        ),
                        onTap: () =>
                            Navigator.pop(context, _AvatarSheetAction.remove),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );

    if (action == null || !mounted) return;

    if (action == _AvatarSheetAction.remove) {
      await _deleteAvatar();
      return;
    }

    final source = action == _AvatarSheetAction.camera
        ? ImageSource.camera
        : ImageSource.gallery;

    // Native picker must open after the sheet route fully closes,
    // otherwise Android can throw a pigeon channel-error.
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;

    final XFile? picked;
    try {
      picked = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
      );
    } on PlatformException catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('profile.avatar_picker_failed'.tr())),
      );
      return;
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('profile.avatar_picker_failed'.tr())),
      );
      return;
    }

    if (picked == null || !mounted) return;

    final filePath = picked.path;
    final fileName = picked.name;

    setState(() {
      _localAvatarPath = filePath;
      _isUploadingAvatar = true;
    });

    try {
      final result = await uploadUserAvatar(
        ref,
        filePath: filePath,
        fileName: fileName,
      );

      if (!mounted) return;

      final uploadedAvatar =
          result.profile.avatar?.trim() ??
          ref.read(userProfileProvider).avatarPath?.trim() ??
          '';
      setState(() {
        if (uploadedAvatar.isNotEmpty) {
          _localAvatarPath = null;
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.message.isNotEmpty
                ? result.message
                : 'profile.avatar_updated'.tr(),
          ),
        ),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('auth.request_failed'.tr())),
      );
    } finally {
      if (mounted) {
        setState(() => _isUploadingAvatar = false);
      }
    }
  }

  Future<void> _deleteAvatar() async {
    setState(() => _isUploadingAvatar = true);

    try {
      final result = await deleteUserAvatar(ref);
      if (!mounted) return;

      setState(() => _localAvatarPath = null);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.message.isNotEmpty
                ? result.message
                : 'profile.avatar_removed'.tr(),
          ),
        ),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('auth.request_failed'.tr())),
      );
    } finally {
      if (mounted) {
        setState(() => _isUploadingAvatar = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final topPadding = MediaQuery.paddingOf(context).top;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final profile = ref.watch(userProfileProvider);
    final remoteAsync = ref.watch(remoteUserProfileProvider);
    final isLoadingProfile =
        remoteAsync.isLoading && profile.fullName.isEmpty && !_hydratedFromRemote;

    ref.listen(userProfileProvider, (previous, next) {
      if (_hydratedFromRemote) return;
      if (next.fullName.isEmpty &&
          next.phone.isEmpty &&
          next.email.isEmpty) {
        return;
      }
      _hydratedFromRemote = true;
      _applyProfile(next);
      setState(() {});
    });

    ref.listen(remoteUserProfileProvider, (previous, next) {
      final remote = next.asData?.value;
      if (remote == null || _hydratedFromRemote) return;
      _hydratedFromRemote = true;
      final mapped = remote.toUserProfile();
      ref.read(userProfileOverrideProvider.notifier).state = mapped;
      _applyProfile(mapped);
      setState(() {});
    });

    if (!_hydratedFromRemote &&
        (profile.fullName.isNotEmpty ||
            profile.phone.isNotEmpty ||
            profile.email.isNotEmpty)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _hydratedFromRemote) return;
        _hydratedFromRemote = true;
        _applyProfile(profile);
        setState(() {});
      });
    }

    return Scaffold(
      backgroundColor: context.scaffoldFill,
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(4, topPadding + 4, 16, 12),
            color: Colors.transparent,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                AppBackButton(
                  onPressed: _isSaving ? null : () => context.pop(),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'profile.my_data'.tr(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textHeightBehavior: MyDataScreen._textHeightBehavior,
                    style: AppTextStyles.h4.copyWith(
                      color: palette.title,
                    ),
                  ),
                ),
                if (isLoadingProfile || _isSaving)
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
              ],
            ),
          ),
          Expanded(
            child: isLoadingProfile
                ? const PageLoadingShimmer.form()
                : SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      MyDataScreen.horizontalPadding,
                      MyDataScreen.headerToContentGap,
                      MyDataScreen.horizontalPadding,
                      24,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            ProfileAvatar(
                              imageUrl: profile.avatarPath,
                              localPath: _localAvatarPath,
                              size: MyDataScreen.avatarSize,
                              isLoading: _isUploadingAvatar,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _displayName(profile.fullName),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textHeightBehavior:
                                    MyDataScreen._textHeightBehavior,
                                style: AppTextStyles.h6.copyWith(
                                  height: 1,
                                  letterSpacing: 0,
                                  color: isDark
                                      ? palette.title
                                      : AppColors.black,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            TapArea(
                              onTap: (_isUploadingAvatar || _isSaving)
                                  ? null
                                  : _pickAndUploadAvatar,
                              borderRadius: BorderRadius.circular(
                                MyDataScreen.changePhotoRadius,
                              ),
                              child: FigmaEffect100Surface(
                                borderRadius: BorderRadius.circular(
                                  MyDataScreen.changePhotoRadius,
                                ),
                                fill: isDark
                                    ? FigmaEffect100.darkFill
                                    : FigmaEffect100.lightFill,
                                gradient: isDark
                                    ? null
                                    : AuthTheme.commonEffectGradient(
                                        width: MyDataScreen.changePhotoMinWidth,
                                        height:
                                            MyDataScreen.changePhotoHeight,
                                      ),
                                child: SizedBox(
                                  height: MyDataScreen.changePhotoHeight,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal:
                                          MyDataScreen.changePhotoPaddingH,
                                      vertical:
                                          MyDataScreen.changePhotoPaddingV,
                                    ),
                                    child: Center(
                                      child: Text(
                                        'profile.change_photo'.tr(),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        textHeightBehavior:
                                            MyDataScreen._textHeightBehavior,
                                        style: AppTextStyles.caption.copyWith(
                                          height: 1,
                                          color: isDark
                                              ? palette.title
                                              : AppColors.black,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        CheckoutInputField(
                          label: 'checkout.full_name'.tr(),
                          controller: _fullNameController,
                        ),
                        const SizedBox(height: MyDataScreen.fieldSpacing),
                        GestureDetector(
                          onTap: _isSaving ? null : _pickBirthDate,
                          child: AbsorbPointer(
                            child: CheckoutInputField(
                              label: 'profile.birth_date'.tr(),
                              controller: _birthDateController,
                            ),
                          ),
                        ),
                        const SizedBox(height: MyDataScreen.fieldSpacing),
                        CheckoutPhoneField(
                          label: 'checkout.phone'.tr(),
                          controller: _phoneController,
                        ),
                        const SizedBox(height: MyDataScreen.fieldSpacing),
                        CheckoutInputField(
                          label: 'checkout.email'.tr(),
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.done,
                        ),
                      ],
                    ),
                  ),
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final panelRadius = BorderRadius.only(
                topLeft: Radius.circular(MyDataScreen.bottomPanelTopRadius),
                topRight: Radius.circular(MyDataScreen.bottomPanelTopRadius),
              );

              return FigmaEffect100Surface(
                borderRadius: panelRadius,
                applyBackgroundBlur: false,
                fill: isDark ? FigmaEffect100.darkFill : AppColors.white,
                gradient: isDark
                    ? null
                    : AuthTheme.commonEffectGradient(
                        width: constraints.maxWidth,
                        height: AuthTheme.primaryButtonHeight +
                            MyDataScreen.bottomPanelPadding * 2,
                      ),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    MyDataScreen.bottomPanelPadding,
                    MyDataScreen.bottomPanelPadding,
                    MyDataScreen.bottomPanelPadding,
                    bottomPadding + MyDataScreen.bottomPanelPadding,
                  ),
                  child: AuthPrimaryButton(
                    label: 'profile.save'.tr(),
                    enabled: !_isSaving && !isLoadingProfile,
                    onPressed: (_isSaving || isLoadingProfile) ? null : _save,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  String _displayName(String fullName) {
    final trimmed = fullName.trim();
    if (trimmed.isEmpty) return 'home.default_user_name'.tr();
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[1]} ${parts[0]}';
    }
    return trimmed;
  }
}

enum _AvatarSheetAction {
  gallery,
  camera,
  remove,
}
