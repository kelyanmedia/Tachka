import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/router/app_navigator.dart';
import '../../../../app/theme/app_bottom_sheet_theme.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/tap_area.dart';
import '../../../cart/presentation/actions/require_cart_auth.dart';
import '../../../orders/presentation/actions/resolve_review_product_slug.dart';
import '../../../products/presentation/providers/product_reviews_provider.dart';
import '../models/order_line_item.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_text_styles.dart';

class OrderReviewSheet extends ConsumerStatefulWidget {
  const OrderReviewSheet({
    super.key,
    required this.orderNumber,
    this.productSlug = '',
    this.item,
    this.productTitle,
  });

  final String orderNumber;
  final String productSlug;
  final OrderLineItem? item;
  final String? productTitle;

  static const borderRadius = AppBottomSheetTheme.borderRadius;
  static const accentColor = Color(0xFFC09360);
  static const fieldHeight = 130.0;
  static const fieldRadius = 12.0;
  static const buttonRadius = 12.0;
  static const buttonHeight = 52.0;
  static const starSize = 28.0;

  /// Blocks double-tap from stacking multiple review sheets.
  static bool _isShowing = false;

  static Future<void> show({
    required BuildContext context,
    required WidgetRef ref,
    required String orderNumber,
    OrderLineItem? item,
    String? productSlug,
    String? productTitle,
  }) async {
    if (_isShowing) return;
    _isShowing = true;

    try {
      if (!context.mounted) return;

      var slug = (productSlug ?? item?.productSlug)?.trim() ?? '';
      if (slug.isEmpty) {
        slug = (await resolveReviewProductSlug(ref, item)).trim();
      }
      if (!context.mounted) return;

      if (slug.isEmpty) {
        AppToast.showError(
          context,
          title: 'orders.review_unavailable_title'.tr(),
          subtitle: 'orders.review_unavailable'.tr(),
        );
        return;
      }

      await showModalBottomSheet<void>(
        context: context,
        useRootNavigator: true,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        barrierColor: Colors.black.withValues(alpha: 0.5),
        builder: (context) => OrderReviewSheet(
          orderNumber: orderNumber,
          productSlug: slug,
          item: item,
          productTitle: productTitle ?? item?.title,
        ),
      );
    } finally {
      _isShowing = false;
    }
  }

  @override
  ConsumerState<OrderReviewSheet> createState() => _OrderReviewSheetState();
}

class _OrderReviewSheetState extends ConsumerState<OrderReviewSheet> {
  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  final _reviewController = TextEditingController();
  int _rating = 5;
  bool _isSubmitting = false;
  late String _productSlug;

  @override
  void initState() {
    super.initState();
    _productSlug = widget.productSlug.trim();
  }

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  Future<String> _ensureProductSlug() async {
    final current = _productSlug.trim();
    if (current.isNotEmpty) return current;

    final resolved = (await resolveReviewProductSlug(ref, widget.item)).trim();
    if (mounted && resolved.isNotEmpty) {
      setState(() => _productSlug = resolved);
    }
    return resolved;
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;

    final allowed = await requireCartAuth(context, ref);
    if (!allowed || !mounted) return;

    final body = _reviewController.text.trim();
    if (body.isEmpty) {
      _showMessage('orders.review_text_hint'.tr());
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final slug = await _ensureProductSlug();
      if (!mounted) return;

      if (slug.isEmpty) {
        Navigator.of(context).pop();
        final toastContext = rootNavigatorKey.currentContext ?? context;
        if (!toastContext.mounted) return;
        AppToast.showError(
          toastContext,
          title: 'orders.review_unavailable_title'.tr(),
          subtitle: 'orders.review_unavailable'.tr(),
        );
        return;
      }

      final message = await submitProductReview(
        ref,
        slug: slug,
        rating: _rating,
        body: body,
      );
      if (!mounted) return;
      Navigator.of(context).pop();
      final toastContext = rootNavigatorKey.currentContext;
      if (toastContext == null || !toastContext.mounted) return;
      AppToast.showSuccess(
        toastContext,
        title: 'orders.review_submitted_title'.tr(),
        subtitle: message.isNotEmpty
            ? message
            : 'orders.review_submitted'.tr(),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      _showMessage(error.message);
    } catch (_) {
      if (!mounted) return;
      _showMessage('auth.request_failed'.tr());
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  void _showMessage(String message) {
    final toastContext = rootNavigatorKey.currentContext ?? context;
    if (!toastContext.mounted) return;
    ScaffoldMessenger.of(toastContext).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    final productTitle = widget.productTitle?.trim();

    return Padding(
      padding: EdgeInsets.only(bottom: keyboardInset),
      child: SizedBox(
        width: double.infinity,
        child: DecoratedBox(
          decoration: AppBottomSheetTheme.sheetDecoration(context),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 20, 16, bottomPadding + 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'orders.review_title'.tr(),
                              textHeightBehavior: _textHeightBehavior,
                              style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0,
                                height: 1.2,
                                color: palette.title,
                              ),
                            ),
                            if (widget.orderNumber.trim().isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                'orders.order_number'.tr(
                                  namedArgs: {'number': widget.orderNumber},
                                ),
                                textHeightBehavior: _textHeightBehavior,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  letterSpacing: 0,
                                  height: 1.2,
                                  color: palette.title,
                                ),
                              ),
                            ],
                            if (productTitle != null &&
                                productTitle.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                productTitle,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                textHeightBehavior: _textHeightBehavior,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w400,
                                  letterSpacing: 0,
                                  height: 1.2,
                                  color: palette.subtitle,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      AppBottomSheetTheme.closeButton(
                        context,
                        onTap: _isSubmitting
                            ? () {}
                            : () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                  SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                          const SizedBox(height: 20),
                          Container(
                            height: OrderReviewSheet.fieldHeight,
                            decoration: BoxDecoration(
                              color: AppBottomSheetTheme.fieldColor(context),
                              borderRadius: BorderRadius.circular(
                                OrderReviewSheet.fieldRadius,
                              ),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            child: TextField(
                              controller: _reviewController,
                              enabled: !_isSubmitting,
                              maxLines: null,
                              expands: true,
                              textAlignVertical: TextAlignVertical.top,
                              cursorColor: palette.title,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w400,
                                color: palette.title,
                              ),
                              decoration: InputDecoration(
                                hintText: 'orders.review_text_hint'.tr(),
                                hintStyle: AppTextStyles.body1.copyWith(
                                  color: palette.fieldHint,
                                ),
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                disabledBorder: InputBorder.none,
                                errorBorder: InputBorder.none,
                                focusedErrorBorder: InputBorder.none,
                                filled: false,
                                isCollapsed: true,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'orders.review_rate'.tr(),
                                  textHeightBehavior: _textHeightBehavior,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w400,
                                    letterSpacing: 0,
                                    height: 1.2,
                                    color: AppBottomSheetTheme.labelColor(context),
                                  ),
                                ),
                              ),
                              Row(
                                children: List.generate(5, (index) {
                                  final starIndex = index + 1;
                                  final isSelected = starIndex <= _rating;

                                  return Padding(
                                    padding:
                                        EdgeInsets.only(left: index == 0 ? 0 : 4),
                                    child: TapArea(
                                      onTap: _isSubmitting
                                          ? null
                                          : () => setState(
                                                () => _rating = starIndex,
                                              ),
                                      child: Icon(
                                        Icons.star_rounded,
                                        size: OrderReviewSheet.starSize,
                                        color: isSelected
                                            ? OrderReviewSheet.accentColor
                                            : palette.border,
                                      ),
                                    ),
                                  );
                                }),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          AppBottomSheetTheme.primaryButton(
                            context: context,
                            onTap: () {
                              if (!_isSubmitting) {
                                _submit();
                              }
                            },
                            height: OrderReviewSheet.buttonHeight,
                            radius: OrderReviewSheet.buttonRadius,
                            lightBackground: OrderReviewSheet.accentColor,
                            child: _isSubmitting
                                ? SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color:
                                          AppBottomSheetTheme.primaryButtonTextColor(
                                        context,
                                      ),
                                    ),
                                  )
                                : Text(
                                    'orders.review_send'.tr(),
                                    textHeightBehavior: _textHeightBehavior,
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w500,
                                      letterSpacing: 0,
                                      height: 1.1,
                                      color:
                                          AppBottomSheetTheme.primaryButtonTextColor(
                                        context,
                                      ),
                                    ),
                                  ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
