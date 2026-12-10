import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/maps/geo_point.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/navigation/payment_return_link.dart';
import '../../../../core/widgets/app_back_arrow.dart';
import '../../../../core/widgets/page_loading_shimmer.dart';
import '../../../../core/widgets/tap_area.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_assets.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../cart/presentation/models/cart_item.dart';
import '../../../cart/data/models/cart_snapshot.dart';
import '../../../cart/data/models/cart_totals.dart';
import '../../../../core/images/network_image_cache.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/network/api_exception.dart';
import '../../../config/data/models/remote_app_config.dart';
import '../../../config/presentation/providers/remote_config_provider.dart';
import '../../../profile/presentation/models/user_profile.dart';
import '../../../profile/presentation/providers/user_profile_provider.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../../cart/presentation/providers/remote_cart_provider.dart';
import '../../../cart/presentation/widgets/cart_item_card.dart';
import '../../../home/presentation/widgets/product_image_backdrop.dart';
import '../../../../core/widgets/app_toast.dart';
import '../models/payment_result_payload.dart';
import '../models/status_checkout_args.dart';
import '../models/selected_map_location.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_primary_button.dart';
import '../../../orders/data/models/delivery_method.dart';
import '../../../orders/data/models/create_order_request.dart';
import '../../../orders/data/models/payment_resource.dart';
import '../../../orders/presentation/providers/create_order_provider.dart';
import '../../../orders/presentation/providers/delivery_methods_provider.dart';
import '../../../orders/presentation/utils/delivery_eta_label.dart';
import '../widgets/checkout_input_field.dart';
import '../../../orders/data/models/pickup_store.dart';
import '../../../orders/presentation/providers/order_stores_provider.dart';
import '../widgets/checkout_pickup_section.dart';
import '../widgets/checkout_price_row.dart';
import '../widgets/checkout_recipient_sheet.dart';
import '../widgets/checkout_legal_notice.dart';
import '../widgets/checkout_section_card.dart';
import '../pages/map_picker_screen.dart';
import '../widgets/checkout_address_sheet.dart';
import '../widgets/checkout_bts_section.dart';
import '../../../orders/data/models/bts_models.dart';
import '../../../profile/presentation/models/delivery_address.dart';
import '../../../profile/presentation/providers/delivery_addresses_provider.dart';
import '../../../../app/theme/app_bottom_sheet_theme.dart';

class FrozenCheckoutQuote {
  const FrozenCheckoutQuote({
    required this.payment,
    required this.itemCount,
    required this.productsTotal,
    required this.discountAmount,
    required this.previewImages,
  });

  final PaymentResultPayload payment;
  final int itemCount;
  final int productsTotal;
  final int discountAmount;
  final List<String> previewImages;
}

/// Survives Payme/Click leaving the app so checkout does not flash 0 UZS
/// after the backend empties the cart on order create.
final pendingExternalCheckoutProvider =
    StateProvider<FrozenCheckoutQuote?>((ref) => null);

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key, this.statusCheckout});

  final StatusCheckoutArgs? statusCheckout;

  static const headerBorderRadius = 12.0;
  static const accentColor = Color(0xFFC09360);
  static const bottomPanelTopRadius = 40.0;
  static const bottomPanelPadding = 24.0;
  static const widgetBorder = CheckoutSectionCard.widgetBorder;
  static const fieldFill = CheckoutSectionCard.fieldFill;
  static const sectionSpacing = 8.0;
  static const formSectionSpacing = 24.0;
  static const contentPadding = 16.0;
  static const productPreviewThumbSize = 91.0;
  static const productPreviewThumbRadius = 12.0;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen>
    with WidgetsBindingObserver {
  final _addressController = TextEditingController();
  final _commentController = TextEditingController();
  final _promoController = TextEditingController();

  DeliveryMethod? _selectedDeliveryMethod;
  bool? _pickupMode;
  BtsSelection _bts = const BtsSelection();
  final List<CheckoutRecipient> _extraRecipients = [];
  String? _selectedRecipientId;
  String? _selectedAddressId;

  void _selectFulfillmentMode({
    required bool pickup,
    required List<DeliveryMethod> methods,
  }) {
    final group = methods.where((method) => method.isPickup == pickup).toList();
    setState(() {
      _pickupMode = pickup;
      if (group.isEmpty) return;
      final current = _selectedDeliveryMethod;
      if (current != null && group.any((method) => method.id == current.id)) {
        return;
      }
      _selectedDeliveryMethod = group.first;
    });
    _scheduleDeliveryQuote();
  }

  int _modeFee(List<DeliveryMethod> group, DeliveryMethod? selected) {
    final method = selected != null && group.any((item) => item.id == selected.id)
        ? selected
        : (group.isEmpty ? null : group.first);
    if (method == null) return 0;
    if (method.calculatedAtCheckout) {
      if (selected?.id == method.id && _quotedDeliveryFee != null) {
        return _quotedDeliveryFee!;
      }
      return -1;
    }
    return method.fee;
  }

  /// The method the customer sees as selected. Until they tap one, the UI
  /// shows the first method as chosen while [_selectedDeliveryMethod] is
  /// still null — the Yandex quote must not wait for that tap.
  DeliveryMethod? _currentDeliveryMethod() {
    final methods = _checkoutDeliveryMethods(
      ref.read(deliveryMethodsProvider).value ?? const <DeliveryMethod>[],
    );
    return _effectiveDeliveryMethod(methods) ?? _selectedDeliveryMethod;
  }

  /// Promo already applied to the cart. A code that is only typed in the
  /// field (maybe invalid) must not break the delivery quote.
  String _appliedPromoCode() {
    final cart = ref.read(remoteCartProvider).asData?.value;
    if ((cart?.promoCodeId ?? 0) <= 0) return '';
    return cart?.promoCode.trim() ?? '';
  }

  void _scheduleDeliveryQuote() {
    _quoteTimer?.cancel();
    final method = _currentDeliveryMethod();
    if (method == null || !method.calculatedAtCheckout) {
      if (_quotedDeliveryFee != null ||
          _deliveryQuoteId != null ||
          _quotingDelivery ||
          _quoteFailed) {
        setState(() {
          _quotedDeliveryFee = null;
          _quotedDriveMinutes = null;
          _quotedRouteMeters = null;
          _deliveryQuoteId = null;
          _quotingDelivery = false;
          _quoteFailed = false;
          _quoteFingerprint = '';
        });
      }
      return;
    }

    final address = (_deliveryAddress ?? _addressController.text).trim();
    final point = _deliveryPoint;
    if (address.isEmpty || point == null) {
      if (_quotedDeliveryFee != null || _quotingDelivery || _quoteFailed) {
        setState(() {
          _quotedDeliveryFee = null;
          _quotedDriveMinutes = null;
          _quotedRouteMeters = null;
          _deliveryQuoteId = null;
          _quotingDelivery = false;
          _quoteFailed = false;
          _quoteFingerprint = '';
        });
      }
      return;
    }

    final promocode = _appliedPromoCode();
    final fingerprint =
        '${method.id}|$address|${point.latitude}|${point.longitude}|$promocode';
    if (fingerprint == _quoteFingerprint && _quotedDeliveryFee != null) return;

    final requestId = ++_quoteRequestId;
    setState(() {
      _quotingDelivery = true;
      _quoteFailed = false;
      // The old price belongs to the old address — never show it as the new.
      if (fingerprint != _quoteFingerprint) {
        _quotedDeliveryFee = null;
        _quotedDriveMinutes = null;
        _quotedRouteMeters = null;
        _deliveryQuoteId = null;
      }
    });
    // Quoted only after an address / method / promo change (never per
    // keystroke): the endpoint allows 20 requests a minute.
    _quoteTimer = Timer(const Duration(milliseconds: 350), () async {
      try {
        if (_currentDeliveryMethod()?.id != method.id) {
          if (mounted && requestId == _quoteRequestId) {
            setState(() => _quotingDelivery = false);
          }
          return;
        }
        final quote = await ref.read(ordersRepositoryProvider).fetchDeliveryQuote(
              address: address,
              latitude: point.latitude,
              longitude: point.longitude,
              deliveryMethodCode: method.id,
              promocode: promocode,
            );
        if (!mounted || requestId != _quoteRequestId) return;
        setState(() {
          _quoteFingerprint = fingerprint;
          _quotedDeliveryFee = quote.fee;
          _quotedDriveMinutes = quote.driveMinutes;
          _quotedRouteMeters = quote.routeMeters;
          _deliveryQuoteId = quote.quoteId;
          _quotingDelivery = false;
          _quoteFailed = false;
        });
      } catch (_) {
        if (!mounted || requestId != _quoteRequestId) return;
        setState(() {
          _quotedDeliveryFee = null;
          _quotedDriveMinutes = null;
          _quotedRouteMeters = null;
          _deliveryQuoteId = null;
          _quotingDelivery = false;
          _quoteFailed = true;
        });
      }
    });
  }

  int _resolvedDeliveryFee(DeliveryMethod? method) {
    if (method == null) return 0;
    if (method.calculatedAtCheckout) return _quotedDeliveryFee ?? 0;
    return method.fee;
  }

  String _deliveryPriceLabel(DeliveryMethod? method, int fee, String currency) {
    if (method?.calculatedAtCheckout == true &&
        (_quotingDelivery || _quotedDeliveryFee == null)) {
      final address = (_deliveryAddress ?? _addressController.text).trim();
      if (address.isEmpty || _deliveryPoint == null) {
        return 'checkout.delivery_by_address'.tr();
      }
      if (_quoteFailed && !_quotingDelivery) {
        return 'checkout.delivery_quote_failed'.tr();
      }
      return 'checkout.delivery_calculating'.tr();
    }
    if (fee <= 0) return 'checkout.free'.tr();
    return '${CartItemCard.formatPrice(fee)} $currency';
  }

  /// Price shown under each delivery option. Fixed tariffs come straight from
  /// `fee`; Yandex is quoted for the chosen address (only for the selected
  /// option — a quote is tied to one method).
  String _optionPriceLabel(
    DeliveryMethod method, {
    required bool isSelected,
    required String currency,
  }) {
    if (method.calculatedAtCheckout) {
      if (isSelected) {
        return _deliveryPriceLabel(method, _quotedDeliveryFee ?? 0, currency);
      }
      return 'checkout.delivery_by_address'.tr();
    }
    if (method.fee <= 0) return 'checkout.free'.tr();
    return '${CartItemCard.formatPrice(method.fee)} $currency';
  }

  /// Delivery time for a method. Fixed carriers: the day range from the API.
  /// Yandex: courier time in hours/minutes for the chosen address (+20 min),
  /// nothing until an address is pinned — its "1–2 days" was misleading.
  String? _etaLabelFor(DeliveryMethod method) {
    final language = context.locale.languageCode;
    if (!method.calculatedAtCheckout) {
      return deliveryEtaLabel(method, languageCode: language);
    }
    final to = _deliveryPoint;
    if (to == null) return null;
    final stores = ref.read(orderStoresProvider).asData?.value ?? const [];
    final minutes = yandexEtaMinutes(
      quotedDriveMinutes: _quotedDriveMinutes,
      routeMeters: _quotedRouteMeters,
      from: stores.isEmpty ? null : stores.first.point,
      to: to,
    );
    if (minutes == null) return null;
    return formatEtaMinutes(minutes, languageCode: language);
  }
  int? _selectedStoreId;
  GeoPoint _pickupPoint = SelectedMapLocation.defaultPickupPoint;
  String? _pickupAddress;
  GeoPoint? _deliveryPoint;
  String? _deliveryAddress;
  /// The customer pinned the point in checkout's map — keep it even though
  /// it differs from the saved address.
  bool _deliveryPointPickedOnMap = false;
  RemotePaymentMethod? _selectedPaymentMethod;
  int? _quotedDeliveryFee;
  int? _quotedDriveMinutes;
  int? _quotedRouteMeters;
  String? _deliveryQuoteId;
  bool _quotingDelivery = false;
  /// Last Yandex quote failed (503 delivery_quote_unavailable, network…).
  bool _quoteFailed = false;
  Timer? _quoteTimer;
  String _quoteFingerprint = '';
  /// Only the latest quote request may update the price: an older one
  /// (previous address) can come back after the new one.
  int _quoteRequestId = 0;
  bool _isApplyingPromo = false;
  bool _isSubmittingOrder = false;
  bool _checkingExternalPayment = false;
  bool _paymentAppPaused = false;
  PaymentResultPayload? _externalPayment;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final pending = ref.read(pendingExternalCheckoutProvider);
    if (pending != null) {
      _externalPayment = pending.payment;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (ref.read(pendingExternalCheckoutProvider) != null) return;
      ref.read(remoteCartProvider.notifier).refresh();
    });
  }

  FrozenCheckoutQuote _quoteFromCart(PaymentResultPayload payment) {
    final items = ref.read(cartItemsProvider);
    final cart = ref.read(remoteCartProvider).asData?.value;
    return FrozenCheckoutQuote(
      payment: payment,
      itemCount: ref.read(cartItemCountProvider),
      productsTotal: cart?.totals.subtotal.amountValue ?? _productsTotal(items),
      discountAmount: _discountFromTotals(cart?.totals),
      previewImages: _previewImagePaths(cart, items),
    );
  }

  void _rememberExternalPayment(PaymentResultPayload payment) {
    final previous = ref.read(pendingExternalCheckoutProvider);
    final quote = previous == null
        ? _quoteFromCart(payment)
        : FrozenCheckoutQuote(
            payment: payment,
            itemCount: previous.itemCount,
            productsTotal: previous.productsTotal,
            discountAmount: previous.discountAmount,
            previewImages: previous.previewImages,
          );
    ref.read(pendingExternalCheckoutProvider.notifier).state = quote;
    _externalPayment = payment;
  }

  void _clearExternalPayment() {
    _externalPayment = null;
    ref.read(pendingExternalCheckoutProvider.notifier).state = null;
  }

  Future<void> _openMapPicker({required bool isPickup}) async {
    final initialPoint = isPickup
        ? _pickupPoint
        : (_deliveryPoint ?? SelectedMapLocation.defaultPickupPoint);
    final initialAddress = isPickup
        ? _pickupAddress
        : (_deliveryAddress ?? _addressController.text.trim());

    final result = await MapPickerScreen.open(
      context: context,
      initialPoint: initialPoint,
      initialAddress: initialAddress,
    );

    if (result == null || !mounted) return;

    setState(() {
      if (isPickup) {
        _pickupPoint = result.point;
        _pickupAddress = result.address;
      } else {
        _deliveryPoint = result.point;
        _deliveryAddress = result.address;
        _addressController.text = result.address;
        _deliveryPointPickedOnMap = true;
      }
    });
    if (!isPickup) _scheduleDeliveryQuote();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _externalPayment ??=
        ref.read(pendingExternalCheckoutProvider)?.payment;
    if (_externalPayment == null) return;

    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.inactive) {
      _paymentAppPaused = true;
      return;
    }

    if (state == AppLifecycleState.resumed && _paymentAppPaused) {
      _paymentAppPaused = false;
      _confirmExternalPayment();
    }
  }

  Future<void> _confirmExternalPayment() async {
    final pending = _externalPayment;
    final paymentId = pending?.paymentId;
    if (pending == null || paymentId == null || _checkingExternalPayment) {
      return;
    }

    _checkingExternalPayment = true;
    if (mounted) setState(() {});
    try {
      final payment = await fetchOrderPayment(
        ref,
        paymentId: paymentId,
        accessToken: pending.accessToken,
      );
      if (!mounted) return;

      if (payment.isPaid) {
        setState(_clearExternalPayment);
        await clearCartAfterOrder(ref);
        if (!mounted) return;
        final method = payment.providerLabel.trim().isNotEmpty
            ? payment.providerLabel.trim()
            : (pending.paymentMethod ?? '');
        context.push(
          RouteNames.paymentCompleted,
          extra: pending.copyWith(
            isSuccess: true,
            awaitingConfirmation: false,
            paymentStatus: payment.statusLabel,
            paymentMethod: method,
          ),
        );
        return;
      }

      // User left Payme/Click without paying. Keep this checkout quote so
      // totals stay visible and Pay reopens the same order.
      final nextUrl = payment.redirectUrl.trim();
      setState(() {
        _rememberExternalPayment(
          pending.copyWith(
            paymentId: payment.id > 0 ? payment.id : pending.paymentId,
            redirectUrl: nextUrl.isNotEmpty ? nextUrl : pending.redirectUrl,
            paymentStatus: payment.statusLabel,
          ),
        );
      });
    } catch (_) {
      // Keep the unpaid order so the button can open payment again.
    } finally {
      if (mounted) {
        setState(() {
          _checkingExternalPayment = false;
          _isSubmittingOrder = false;
        });
      }
    }
  }

  Future<void> _openPaymentUrl(String rawUrl) async {
    final redirect = Uri.tryParse(rawUrl.trim());
    if (redirect == null || !redirect.hasScheme) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('auth.request_failed'.tr())),
      );
      return;
    }

    final opened = await launchUrl(
      redirect,
      mode: LaunchMode.externalApplication,
    );
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('auth.request_failed'.tr())),
      );
    }
  }

  /// Second tap after returning from Payme/Click reopens the same order.
  Future<void> _resumeExternalPayment() async {
    final pending = _externalPayment;
    final orderId = pending?.orderId;
    if (pending == null || orderId == null || orderId <= 0) return;

    setState(() => _isSubmittingOrder = true);
    try {
      final payment = await initializeOrderPayment(
        ref,
        orderId: orderId,
        provider: pending.provider,
        accessToken: pending.accessToken,
      );
      if (!mounted) return;

      if (payment.isPaid) {
        setState(_clearExternalPayment);
        await clearCartAfterOrder(ref);
        if (!mounted) return;
        context.push(
          RouteNames.paymentCompleted,
          extra: pending.copyWith(
            isSuccess: true,
            awaitingConfirmation: false,
            paymentStatus: payment.statusLabel,
            paymentMethod: payment.providerLabel.trim().isNotEmpty
                ? payment.providerLabel.trim()
                : pending.paymentMethod,
          ),
        );
        return;
      }

      final nextUrl = payment.redirectUrl.trim().isNotEmpty
          ? payment.redirectUrl.trim()
          : pending.redirectUrl;
      setState(() {
        _rememberExternalPayment(
          pending.copyWith(
            paymentId: payment.id > 0 ? payment.id : pending.paymentId,
            redirectUrl: nextUrl,
            paymentStatus: payment.statusLabel,
          ),
        );
      });
      await _openPaymentUrl(nextUrl);
    } on ApiException catch (error) {
      if (!mounted) return;
      if (pending.redirectUrl.trim().isNotEmpty) {
        await _openPaymentUrl(pending.redirectUrl);
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    } catch (_) {
      if (!mounted) return;
      if (pending.redirectUrl.trim().isNotEmpty) {
        await _openPaymentUrl(pending.redirectUrl);
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('auth.request_failed'.tr())),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmittingOrder = false);
      }
    }
  }

  @override
  void reassemble() {
    super.reassemble();
    _dismissSnackBars();
  }

  void _dismissSnackBars() {
    if (!mounted) return;
    ScaffoldMessenger.maybeOf(context)?.clearSnackBars();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _quoteTimer?.cancel();
    _addressController.dispose();
    _commentController.dispose();
    _promoController.dispose();
    super.dispose();
  }

  int _productsTotal(List<CartItem> items) {
    return items.fold<int>(0, (sum, item) => sum + item.lineTotal);
  }

  int _discountFromTotals(CartTotals? totals) {
    if (totals == null) {
      return 0;
    }

    final total = totals.discountTotal.amountValue;
    if (total > 0) {
      return total;
    }

    // Some responses only fill component fields.
    return totals.flashDiscount.amountValue +
        totals.loyaltyDiscount.amountValue +
        totals.promoDiscount.amountValue;
  }

  int _orderTotal({
    required int productsTotal,
    required int discountAmount,
    required int? remoteGrandTotal,
    required int deliveryFee,
  }) {
    if (remoteGrandTotal != null) {
      // Backend sometimes returns grand_total == subtotal while discount > 0.
      if (discountAmount > 0 && remoteGrandTotal == productsTotal) {
        final discounted = productsTotal - discountAmount;
        return (discounted < 0 ? 0 : discounted) + deliveryFee;
      }
      return remoteGrandTotal + deliveryFee;
    }

    final discounted = productsTotal - discountAmount;
    return (discounted < 0 ? 0 : discounted) + deliveryFee;
  }

  List<DeliveryMethod> _checkoutDeliveryMethods(List<DeliveryMethod> methods) {
    final visible = methods.where((method) {
      final id = method.id.trim().toLowerCase();
      final label = method.label.trim().toLowerCase();
      if (id == 'transasia' || id == 'emu') return false;
      if (label.contains('трансаз') || label.contains('транс аз')) {
        return false;
      }
      if (label.contains('emu') || label.contains('эмо')) return false;
      return true;
    }).toList();
    final indexed = visible.indexed.toList()
      ..sort((a, b) {
        final order =
            _deliveryMethodOrder(a.$2).compareTo(_deliveryMethodOrder(b.$2));
        if (order != 0) return order;
        return a.$1.compareTo(b.$1);
      });
    return [for (final entry in indexed) entry.$2];
  }

  int _deliveryMethodOrder(DeliveryMethod method) {
    final haystack =
        '${method.id} ${method.label}'.trim().toLowerCase();
    if (haystack.contains('yandex') || haystack.contains('яндекс')) return 0;
    if (haystack.contains('bts') || haystack.contains('бтс')) return 1;
    if (haystack.contains('detail')) return 2;
    return 3;
  }

  DeliveryMethod? _effectiveDeliveryMethod(List<DeliveryMethod> methods) {
    if (methods.isEmpty) {
      return null;
    }

    final selected = _selectedDeliveryMethod;
    if (selected != null &&
        methods.any((method) => method.id == selected.id)) {
      return selected;
    }

    return methods.first;
  }

  RemotePaymentMethod? _effectivePaymentMethod(
    List<RemotePaymentMethod> methods,
  ) {
    if (methods.isEmpty) {
      return null;
    }

    final selected = _selectedPaymentMethod;
    if (selected != null &&
        methods.any((method) => method.code == selected.code)) {
      return selected;
    }

    final preferred = widget.statusCheckout?.paymentMethodCode.trim() ?? '';
    if (preferred.isNotEmpty) {
      for (final method in methods) {
        if (method.code == preferred) return method;
      }
    }

    return methods.first;
  }

  List<RemotePaymentMethod> _checkoutPaymentMethods(
    List<RemotePaymentMethod> fromApi,
  ) {
    final methods = fromApi.where((method) {
      final code = method.code.trim().toLowerCase();
      return code == 'payme' || code == 'click';
    }).toList()
      ..sort(
        (a, b) => _paymentMethodOrder(a.code).compareTo(
          _paymentMethodOrder(b.code),
        ),
      );
    if (methods.isNotEmpty) return methods;

    return const [
      RemotePaymentMethod(code: 'click', label: 'Click'),
      RemotePaymentMethod(code: 'payme', label: 'Payme'),
    ];
  }

  int _paymentMethodOrder(String code) {
    return switch (code.trim().toLowerCase()) {
      'click' => 0,
      'payme' => 1,
      _ => 2,
    };
  }

  Widget _checkoutSection({
    required String title,
    required List<Widget> children,
  }) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: CheckoutScreen.contentPadding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(palette.title, title),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _sectionTitle(Color color, String text) {
    return Text(
      text,
      textHeightBehavior: CheckoutScreen._textHeightBehavior,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
        height: 1.2,
        color: color,
      ),
    );
  }

  void _selectPickupStore(PickupStore store) {
    setState(() {
      _selectedStoreId = store.id;
      _pickupPoint = store.point;
      _pickupAddress = store.displayAddress;
    });
  }

  Future<void> _applyPromoCode() async {
    if (_isApplyingPromo) return;

    FocusScope.of(context).unfocus();
    setState(() => _isApplyingPromo = true);

    try {
      await applyCartPromoCode(ref, _promoController.text);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('checkout.promo_applied'.tr())),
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
        setState(() => _isApplyingPromo = false);
      }
    }
  }

  Future<void> _removePromoCode() async {
    if (_isApplyingPromo) return;

    FocusScope.of(context).unfocus();
    setState(() => _isApplyingPromo = true);

    try {
      await removeCartPromoCode(ref);
      if (!mounted) return;
      _promoController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('checkout.promo_removed'.tr())),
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
        setState(() => _isApplyingPromo = false);
      }
    }
  }

  /// Addresses saved without a pin got the Tashkent-centre placeholder as
  /// coordinates. Pricing Yandex by it gives every address the same price,
  /// so treat it as "not pinned" and ask for the map instead.
  static GeoPoint? _realPoint(GeoPoint? point) {
    if (point == null) return null;
    const placeholder = SelectedMapLocation.defaultPickupPoint;
    if ((point.latitude - placeholder.latitude).abs() < 1e-6 &&
        (point.longitude - placeholder.longitude).abs() < 1e-6) {
      return null;
    }
    return point;
  }

  void _applyDeliveryAddress(DeliveryAddress address) {
    final line = address.checkoutAddressLine.trim();
    setState(() {
      _selectedAddressId = address.id;
      _deliveryAddress = line;
      _deliveryPoint = _realPoint(address.point);
      _deliveryPointPickedOnMap = false;
      _addressController.text = line;
      final comment = address.comment.trim();
      if (comment.isNotEmpty) {
        _commentController.text = comment;
      }
    });
    _scheduleDeliveryQuote();
  }

  void _syncSavedAddress(List<DeliveryAddress> addresses) {
    DeliveryAddress? current;
    for (final address in addresses) {
      if (address.id == _selectedAddressId && address.hasContent) {
        current = address;
        break;
      }
    }
    if (current != null) {
      // The chosen address was edited (e.g. in «Мои адреса»): take the new
      // text and pin so the Yandex price follows it.
      final edited = current;
      final changed =
          edited.checkoutAddressLine.trim() != (_deliveryAddress ?? '') ||
              _realPoint(edited.point) != _deliveryPoint;
      if (changed && !_deliveryPointPickedOnMap) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || _selectedAddressId != edited.id) return;
          _applyDeliveryAddress(edited);
        });
      }
      return;
    }

    DeliveryAddress? chosen;
    for (final address in addresses) {
      if (!address.hasContent) continue;
      if (address.isPrimary) {
        chosen = address;
        break;
      }
      chosen ??= address;
    }
    if (chosen == null) return;
    final next = chosen;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _selectedAddressId == next.id) return;
      _applyDeliveryAddress(next);
    });
  }

  DeliveryAddress? _selectedSavedAddress(List<DeliveryAddress> addresses) {
    for (final address in addresses) {
      if (address.id == _selectedAddressId && address.hasContent) {
        return address;
      }
    }
    return null;
  }

  Future<void> _openAddresses() async {
    _dismissSnackBars();
    final result = await CheckoutAddressesSheet.show(
      context,
      selectedId: _selectedAddressId,
    );
    if (!mounted) return;
    _dismissSnackBars();
    if (result == null) return;
    _applyDeliveryAddress(result);
  }

  CheckoutRecipient? _accountRecipient(UserProfile profile) {
    final name = profile.fullName.trim();
    final phone = profile.phone.trim();
    if (name.isEmpty && phone.isEmpty) return null;
    return CheckoutRecipient(
      id: 'account',
      name: name,
      phone: phone,
      isAccount: true,
    );
  }

  List<CheckoutRecipient> _recipientsOf(UserProfile profile) {
    final account = _accountRecipient(profile);
    return [
      if (account != null) account,
      ..._extraRecipients,
    ];
  }

  CheckoutRecipient? _selectedRecipient(UserProfile profile) {
    final recipients = _recipientsOf(profile);
    for (final recipient in recipients) {
      if (recipient.id == _selectedRecipientId) return recipient;
    }
    return recipients.isEmpty ? null : recipients.first;
  }

  Future<void> _openRecipients() async {
    final profile = ref.read(userProfileProvider);
    final result = await CheckoutRecipientsSheet.show(
      context,
      recipients: _recipientsOf(profile),
      selectedId: _selectedRecipient(profile)?.id,
    );
    if (result == null || !mounted) return;
    setState(() {
      _extraRecipients
        ..clear()
        ..addAll(result.extras);
      _selectedRecipientId = result.selectedId;
    });
  }

  CreateOrderRequest _buildOrderRequest(List<DeliveryMethod> methods) {
    final selectedMethod = _effectiveDeliveryMethod(methods);
    final isPickup = selectedMethod?.isPickup == true;
    final isBts = !isPickup && selectedMethod?.isBts == true;
    final bts = _bts;
    final btsCourier = isBts && bts.type == BtsDeliveryType.courier;
    final btsAddress = bts.address;
    final btsBranch = bts.branch;
    final deliveryAddress = isPickup
        ? (_pickupAddress ?? '')
        : isBts
            ? (btsCourier
                ? (btsAddress?.address ?? '')
                : [btsBranch?.name ?? '', btsBranch?.address ?? '']
                    .where((part) => part.trim().isNotEmpty)
                    .join(', '))
            : _addressController.text.trim();

    final GeoPoint? point;
    if (isPickup) {
      point = _pickupPoint;
    } else if (isBts) {
      // BTS: the server stores the address it got from the provider.
      point = btsCourier &&
              btsAddress?.latitude != null &&
              btsAddress?.longitude != null
          ? GeoPoint(
              latitude: btsAddress!.latitude!,
              longitude: btsAddress.longitude!,
            )
          : null;
    } else {
      point = _deliveryPoint;
    }
    final cart = ref.read(remoteCartProvider).asData?.value;
    final typedPromo = _promoController.text.trim();
    final promocode = typedPromo.isNotEmpty
        ? typedPromo
        : ((cart?.promoCodeId ?? 0) > 0 ? (cart?.promoCode.trim() ?? '') : '');

    final paymentMethods = _checkoutPaymentMethods(
      ref.read(remoteConfigProvider).asData?.value?.paymentMethods ?? const [],
    );

    final profile = ref.read(userProfileProvider);
    final recipient = _selectedRecipient(profile);

    return CreateOrderRequest(
      customerName: recipient?.name.trim().isNotEmpty == true
          ? recipient!.name.trim()
          : profile.fullName.trim(),
      customerPhone: recipient?.phone.trim().isNotEmpty == true
          ? recipient!.phone.trim()
          : profile.phone.trim(),
      customerEmail: profile.email.trim(),
      deliveryMethodCode: selectedMethod?.id ?? '',
      deliveryAddress: deliveryAddress,
      comment: _commentController.text.trim(),
      promocode: promocode,
      paymentMethodCode: _effectivePaymentMethod(paymentMethods)?.code ?? '',
      storeId: isPickup ? _selectedStoreId : null,
      latitude: point?.latitude,
      longitude: point?.longitude,
      deliveryQuoteId:
          selectedMethod?.calculatedAtCheckout == true ? _deliveryQuoteId : null,
      btsDeliveryType: isBts ? bts.type.apiValue : null,
      btsRegionCode: isBts ? bts.region?.code : null,
      btsCityCode: isBts ? bts.city?.code : null,
      btsBranchCode: isBts && !btsCourier ? btsBranch?.code : null,
      deliveryAddressToken:
          btsCourier ? btsAddress?.deliveryAddressToken : null,
    );
  }

  List<BtsDeliveryType> _btsTypes(DeliveryMethod method) {
    final types = [
      for (final type in BtsDeliveryType.values)
        if (method.btsDeliveryTypes.isEmpty ||
            method.btsDeliveryTypes.contains(type.apiValue))
          type,
    ];
    return types.isEmpty ? BtsDeliveryType.values : types;
  }

  String? _validateBts(DeliveryMethod method) {
    final types = _btsTypes(method);
    if (!types.contains(_bts.type)) {
      setState(() => _bts = _bts.copyWith(type: types.first));
    }
    final bts = _bts;
    if (bts.type == BtsDeliveryType.courier) {
      final address = bts.address;
      if (address == null) return 'checkout.error_bts_address'.tr();
      if (!address.isTokenFresh) {
        // The server keeps the address token for 10 minutes only.
        setState(() => _bts = _bts.copyWith(clearAddress: true));
        return 'checkout.error_bts_address_expired'.tr();
      }
    }
    if (bts.region == null) return 'checkout.error_bts_region'.tr();
    if (bts.city == null) return 'checkout.error_bts_city'.tr();
    if (bts.type == BtsDeliveryType.branch && bts.branch == null) {
      return 'checkout.error_bts_branch'.tr();
    }
    return null;
  }

  /// Under the address for Yandex — the same hint / action as the website:
  /// pin the address on the map, then «Рассчитать доставку Яндекс».
  Widget _buildQuoteHint(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? AppPalette.gradient600Start : AppColors.brand100;
    final address = (_deliveryAddress ?? _addressController.text).trim();
    final hasPoint = _deliveryPoint != null && address.isNotEmpty;

    if (_quotingDelivery || (hasPoint && _quotedDeliveryFee != null)) {
      return const SizedBox.shrink();
    }

    final String? hint;
    final String action;
    final VoidCallback onTap;
    if (!hasPoint) {
      hint = 'checkout.yandex_pin_hint'.tr();
      action = 'checkout.pick_on_map'.tr();
      onTap = () => _openMapPicker(isPickup: false);
    } else {
      hint = _quoteFailed ? 'checkout.delivery_quote_failed_hint'.tr() : null;
      action = 'checkout.calculate_yandex'.tr();
      onTap = () {
        _quoteFingerprint = '';
        _scheduleDeliveryQuote();
      };
    }

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hint != null)
            Text(
              hint,
              style: TextStyle(fontSize: 13, height: 1.3, color: palette.subtitle),
            ),
          TapArea(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text(
                action,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: accent,
                  decoration: TextDecoration.underline,
                  decorationColor: accent,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String? _validateOrderRequest(
    CreateOrderRequest request, {
    required bool isPickup,
  }) {
    if (widget.statusCheckout == null) {
      final recipient = _selectedRecipient(ref.read(userProfileProvider));
      if (recipient == null ||
          recipient.name.trim().isEmpty ||
          recipient.phone.trim().length < 9) {
        return 'checkout.error_recipient'.tr();
      }
    }
    if (request.deliveryMethodCode.trim().isEmpty) {
      return 'checkout.error_delivery_method'.tr();
    }
    final method = _currentDeliveryMethod();
    if (!isPickup && method != null && method.isBts) {
      return _validateBts(method);
    }
    if (isPickup) {
      if (_selectedStoreId == null &&
          (request.deliveryAddress.trim().isEmpty)) {
        return 'checkout.error_pickup'.tr();
      }
    } else if (request.deliveryAddress.trim().isEmpty) {
      return 'checkout.error_address'.tr();
    } else if (request.deliveryMethodCode.trim().toLowerCase() == 'yandex' &&
        (request.latitude == null || request.longitude == null)) {
      return 'checkout.error_map'.tr();
    }
    return null;
  }

  void _payStatus() {
    FocusScope.of(context).unfocus();

    final paymentMethods = _checkoutPaymentMethods(
      ref.read(remoteConfigProvider).asData?.value.paymentMethods ?? const [],
    );
    if (_effectivePaymentMethod(paymentMethods) == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('auth.request_failed'.tr())),
      );
      return;
    }

    AppToast.showSuccess(
      context,
      title: 'common.feature_developing_title'.tr(),
      subtitle: 'common.feature_developing_subtitle'.tr(),
    );
  }

  Future<void> _handlePayment() async {
    if (_isSubmittingOrder || _checkingExternalPayment) return;

    if (widget.statusCheckout != null) {
      _payStatus();
      return;
    }

    if (_externalPayment != null) {
      await _resumeExternalPayment();
      return;
    }

    final itemCount = ref.read(cartItemCountProvider);
    if (itemCount <= 0) return;

    FocusScope.of(context).unfocus();

    final deliveryMethods = _checkoutDeliveryMethods(
      ref.read(deliveryMethodsProvider).value ?? const <DeliveryMethod>[],
    );
    final selectedMethod = _effectiveDeliveryMethod(deliveryMethods);
    final isPickup = selectedMethod?.isPickup == true;
    final request = _buildOrderRequest(deliveryMethods);

    final validationError = _validateOrderRequest(
      request,
      isPickup: isPickup,
    );
    if (validationError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(validationError)),
      );
      return;
    }

    setState(() => _isSubmittingOrder = true);
    final checkoutQuote = _quoteFromCart(const PaymentResultPayload.failure());

    try {
      final result = await submitOrder(ref, request);

      final order = result.order;
      final orderNumber = order.orderNumber.isNotEmpty
          ? order.orderNumber
          : '${order.id}';
      final amount = order.totals.grandTotal.amountValue;
      final selectedLabel = _selectedPaymentMethod?.label.trim() ?? '';
      final paymentMethod = order.paymentMethod.trim().isNotEmpty
          ? order.paymentMethod.trim()
          : (selectedLabel.isNotEmpty
              ? selectedLabel
              : 'checkout.payment_on_order'.tr());
      final provider = request.paymentMethodCode.trim().toLowerCase();

      if (!mounted) return;

      if (paymentProviderOpensCheckout(provider)) {
        final payment = await initializeOrderPayment(
          ref,
          orderId: order.id,
          provider: provider,
          accessToken: order.accessToken,
        );
        if (!mounted) return;

        if (payment.isPaid) {
          context.push(
            RouteNames.paymentCompleted,
            extra: PaymentResultPayload.success(
              orderNumber: orderNumber,
              amount: amount,
              paymentMethod: payment.providerLabel.isNotEmpty
                  ? payment.providerLabel
                  : paymentMethod,
              paymentStatus: payment.statusLabel,
              date: order.createdAtDate ?? DateTime.now(),
            ),
          );
          return;
        }

        if (payment.isFailed) {
          context.push(
            RouteNames.paymentCompleted,
            extra: const PaymentResultPayload.failure(),
          );
          return;
        }

        if (payment.redirectUrl.trim().isEmpty || payment.id <= 0) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('auth.request_failed'.tr())),
          );
          return;
        }

        final pendingPayment = PaymentResultPayload.pending(
          orderNumber: orderNumber,
          amount: amount,
          paymentMethod: payment.providerLabel.isNotEmpty
              ? payment.providerLabel
              : paymentMethod,
          paymentStatus: payment.statusLabel,
          date: order.createdAtDate ?? DateTime.now(),
          paymentId: payment.id,
          orderId: order.id,
          redirectUrl: payment.redirectUrl,
          provider: provider,
          accessToken: order.accessToken,
        );
        setState(() {
          ref.read(pendingExternalCheckoutProvider.notifier).state =
              FrozenCheckoutQuote(
            payment: pendingPayment,
            itemCount: checkoutQuote.itemCount,
            productsTotal: checkoutQuote.productsTotal,
            discountAmount: checkoutQuote.discountAmount,
            previewImages: checkoutQuote.previewImages,
          );
          _externalPayment = pendingPayment;
        });
        if (!mounted) return;
        await _openPaymentUrl(payment.redirectUrl);
        return;
      }

      await clearCartAfterOrder(ref);
      if (!mounted) return;

      final paymentStatus = order.paymentStatus.label.trim().isNotEmpty
          ? order.paymentStatus.label.trim()
          : (order.paymentStatus.value.trim().isNotEmpty
              ? order.paymentStatus.value.trim()
              : 'checkout.payment_pending'.tr());

      context.push(
        RouteNames.paymentCompleted,
        extra: PaymentResultPayload.success(
          orderNumber: orderNumber,
          amount: amount,
          paymentMethod: paymentMethod,
          paymentStatus: paymentStatus,
          date: order.createdAtDate ?? DateTime.now(),
        ),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      final code = (error.errorCode ?? '').trim().toLowerCase();
      if (code == 'delivery_quote_required' ||
          (error.statusCode == 409 &&
              selectedMethod?.calculatedAtCheckout == true)) {
        // The Yandex quote expired (5 min) or the cart changed: get a fresh
        // price and let the customer confirm it before ordering again.
        setState(() {
          _quoteFingerprint = '';
          _deliveryQuoteId = null;
          _quotedDeliveryFee = null;
          _quotedDriveMinutes = null;
          _quotedRouteMeters = null;
        });
        _scheduleDeliveryQuote();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('checkout.delivery_quote_expired'.tr())),
        );
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            code == 'delivery_quote_unavailable'
                ? 'checkout.delivery_quote_unavailable'.tr()
                : error.message,
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('auth.request_failed'.tr())),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmittingOrder = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<int>(paymentReturnTickProvider, (previous, next) {
      if (previous == next) return;
      _confirmExternalPayment();
    });
    final statusCheckout = widget.statusCheckout;
    final isStatusCheckout = statusCheckout != null;
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final topPadding = MediaQuery.paddingOf(context).top;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final items = ref.watch(cartItemsProvider);
    final remoteCart = ref.watch(remoteCartProvider);
    final deliveryMethodsAsync = ref.watch(deliveryMethodsProvider);
    final remoteConfig = ref.watch(remoteConfigProvider).asData?.value;
    ref.watch(userProfileProvider);
    ref.watch(orderStoresProvider);
    final deliveryMethods = _checkoutDeliveryMethods(
      deliveryMethodsAsync.value ?? const <DeliveryMethod>[],
    );
    final selectedDeliveryMethod = _effectiveDeliveryMethod(deliveryMethods);
    final pickupMethods = deliveryMethods
        .where((method) => method.isPickup)
        .toList(growable: false);
    final courierMethods = deliveryMethods
        .where((method) => !method.isPickup)
        .toList(growable: false);
    final isPickupMode = _pickupMode ??
        (selectedDeliveryMethod?.isPickup ?? pickupMethods.isNotEmpty);
    final deliveryFee = _resolvedDeliveryFee(selectedDeliveryMethod);
    final cart = remoteCart.asData?.value;
    final frozenCheckout = ref.watch(pendingExternalCheckoutProvider);
    final itemCount =
        frozenCheckout?.itemCount ?? ref.watch(cartItemCountProvider);
    final productsTotal = frozenCheckout?.productsTotal ??
        (cart?.totals.subtotal.amountValue ?? _productsTotal(items));
    final discountAmount =
        frozenCheckout?.discountAmount ?? _discountFromTotals(cart?.totals);
    final hasPromoApplied = frozenCheckout != null
        ? frozenCheckout.discountAmount > 0
        : ((cart?.promoCodeId ?? 0) > 0 ||
            (cart?.totals.promoDiscount.amountValue ?? 0) > 0);
    final total = frozenCheckout != null
        ? (frozenCheckout.payment.amount ??
            _orderTotal(
              productsTotal: productsTotal,
              discountAmount: discountAmount,
              remoteGrandTotal: null,
              deliveryFee: deliveryFee,
            ))
        : _orderTotal(
            productsTotal: productsTotal,
            discountAmount: discountAmount,
            remoteGrandTotal: cart?.totals.grandTotal.amountValue,
            deliveryFee: deliveryFee,
          );
    final previewImages =
        frozenCheckout?.previewImages ?? _previewImagePaths(cart, items);
    final cartCurrency = (cart?.currency.trim().isNotEmpty == true)
        ? cart!.currency.trim()
        : (remoteConfig?.currency.trim().isNotEmpty == true
            ? remoteConfig!.currency.trim()
            : 'UZS');
    final currency = isStatusCheckout && statusCheckout.currency.trim().isNotEmpty
        ? statusCheckout.currency.trim()
        : cartCurrency;
    final deliveryPriceLabel = _deliveryPriceLabel(
      selectedDeliveryMethod,
      deliveryFee,
      currency,
    );
    final payableTotal = isStatusCheckout ? statusCheckout.amount : total;
    final deliveryDateLabel = selectedDeliveryMethod == null
        ? null
        : _etaLabelFor(selectedDeliveryMethod);
    final paymentMethods = _checkoutPaymentMethods(
      remoteConfig?.paymentMethods ?? const [],
    );
    final selectedPaymentMethod = _effectivePaymentMethod(paymentMethods);

    // Methods arrive after the saved address was applied: quote then.
    ref.listen(deliveryMethodsProvider, (previous, next) {
      if (previous?.hasValue != true && next.hasValue) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _scheduleDeliveryQuote();
        });
      }
    });

    ref.listen(orderStoresProvider, (previous, next) {
      next.whenData((stores) {
        if (stores.isEmpty || !mounted) return;
        if (_selectedStoreId != null &&
            stores.any((store) => store.id == _selectedStoreId)) {
          return;
        }

        _selectPickupStore(stores.first);
      });
    });

    return Scaffold(
      backgroundColor: context.scaffoldFill,
      body: Stack(
        children: [
          Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(4, topPadding + 4, 16, 12),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppBackButton(
                      onPressed: () => context.pop(),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'checkout.title'.tr(),
                            textHeightBehavior:
                                CheckoutScreen._textHeightBehavior,
                            style: AppTextStyles.h4.copyWith(
                              color: palette.title,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            isStatusCheckout
                                ? '${statusCheckout.title}, ${CartItemCard.formatPrice(statusCheckout.amount)} $currency'
                                : 'checkout.subtitle'.tr(
                                    namedArgs: {
                                      'count': '$itemCount',
                                      'total': CartItemCard.formatPrice(
                                        productsTotal,
                                      ),
                                    },
                                  ),
                            textHeightBehavior:
                                CheckoutScreen._textHeightBehavior,
                            style: AppTextStyles.captionS.copyWith(
                              color: AppColors.grey500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (!isStatusCheckout) ...[
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: _FulfillmentModeTab(
                          label: 'checkout.pickup_mode'.tr(),
                          fee: _modeFee(pickupMethods, selectedDeliveryMethod),
                          currency: currency,
                          isSelected: isPickupMode,
                          onTap: () => _selectFulfillmentMode(
                            pickup: true,
                            methods: deliveryMethods,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _FulfillmentModeTab(
                          label: 'checkout.courier_mode'.tr(),
                          fee: _modeFee(courierMethods, selectedDeliveryMethod),
                          feeLabel: selectedDeliveryMethod?.calculatedAtCheckout ==
                                      true &&
                                  !isPickupMode
                              ? deliveryPriceLabel
                              : null,
                          currency: currency,
                          isSelected: !isPickupMode,
                          onTap: () => _selectFulfillmentMode(
                            pickup: false,
                            methods: deliveryMethods,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                ],
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(0, 8, 0, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                if (!isStatusCheckout && previewImages.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: CheckoutScreen.contentPadding,
                    ),
                    child: SizedBox(
                      height: CheckoutScreen.productPreviewThumbSize,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: previewImages.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          return _CheckoutSelectedProductThumb(
                            path: previewImages[index],
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: CheckoutScreen.formSectionSpacing),
                ],
                if (!isStatusCheckout) ...[
                CheckoutRecipientCard(
                  recipient: _selectedRecipient(
                    ref.watch(userProfileProvider),
                  ),
                  avatarPath: ref.watch(userProfileProvider).avatarPath,
                  onTap: _openRecipients,
                ),
                const SizedBox(height: CheckoutScreen.formSectionSpacing),
                _checkoutSection(
                  title: isPickupMode
                      ? 'checkout.location'.tr()
                      : 'checkout.delivery_method'.tr(),
                  children: [
                    deliveryMethodsAsync.when(
                        loading: () => const PageLoadingShimmer.pickupTiles(),
                        error: (_, _) => Text(
                          'auth.request_failed'.tr(),
                          textHeightBehavior:
                              CheckoutScreen._textHeightBehavior,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w400,
                            color: palette.subtitle,
                          ),
                        ),
                        data: (_) {
                          final shown =
                              isPickupMode ? pickupMethods : courierMethods;

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (!isPickupMode && shown.isNotEmpty) ...[
                                const SizedBox(height: 16),
                                SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  clipBehavior: Clip.hardEdge,
                                  child: Row(
                                    children: [
                                      for (var index = 0;
                                          index < shown.length;
                                          index++) ...[
                                        if (index > 0)
                                          const SizedBox(width: 24),
                                        _CheckoutDeliveryOption(
                                          method: shown[index],
                                          priceLabel: _optionPriceLabel(
                                            shown[index],
                                            isSelected:
                                                selectedDeliveryMethod?.id ==
                                                    shown[index].id,
                                            currency: currency,
                                          ),
                                          etaLabel:
                                              _etaLabelFor(shown[index]),
                                          isSelected:
                                              selectedDeliveryMethod?.id ==
                                                  shown[index].id,
                                          onTap: () {
                                            setState(
                                              () => _selectedDeliveryMethod =
                                                  shown[index],
                                            );
                                            _scheduleDeliveryQuote();
                                          },
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                              const SizedBox(height: 16),
                              if (isPickupMode)
                                CheckoutPickupSection(
                                  point: _pickupPoint,
                                  address: _pickupAddress ??
                                      'checkout.pickup_address'.tr(),
                                  selectedStoreId: _selectedStoreId,
                                  onStoreSelected: _selectPickupStore,
                                  onOpenMap: () =>
                                      _openMapPicker(isPickup: true),
                                )
                              else ...[
                                if (selectedDeliveryMethod?.isBts == true)
                                  CheckoutBtsSection(
                                    selection: _bts,
                                    allowedTypes: _btsTypes(
                                      selectedDeliveryMethod!,
                                    ),
                                    onChanged: (value) =>
                                        setState(() => _bts = value),
                                  )
                                else
                                  Builder(
                                    builder: (context) {
                                      final addresses = ref
                                              .watch(deliveryAddressesProvider)
                                              .asData
                                              ?.value ??
                                          const <DeliveryAddress>[];
                                      _syncSavedAddress(addresses);
                                      return CheckoutAddressCard(
                                        address:
                                            _selectedSavedAddress(addresses),
                                        padding: EdgeInsets.zero,
                                        onTap: _openAddresses,
                                      );
                                    },
                                  ),
                                if (selectedDeliveryMethod
                                        ?.calculatedAtCheckout ==
                                    true)
                                  _buildQuoteHint(context),
                                const SizedBox(height: 16),
                                CheckoutInputField(
                                  label: 'checkout.comment'.tr(),
                                  controller: _commentController,
                                  hintText: 'checkout.comment_placeholder'.tr(),
                                  autofillHints: const <String>[],
                                ),
                              ],
                            ],
                          );
                        },
                      ),
                  ],
                ),
                const SizedBox(height: CheckoutScreen.formSectionSpacing),
                ],
                _checkoutSection(
                  title: 'payment.payment_method'.tr(),
                  children: [
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        for (final method in paymentMethods)
                          _CheckoutPaymentOption(
                            method: method,
                            isSelected:
                                selectedPaymentMethod?.code == method.code,
                            onTap: () => setState(
                              () => _selectedPaymentMethod = method,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
                if (!isStatusCheckout && deliveryDateLabel != null) ...[
                  const SizedBox(height: CheckoutScreen.formSectionSpacing),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: CheckoutScreen.contentPadding,
                    ),
                    child: Row(
                      children: [
                        SvgPicture.asset(
                          ResIcons.delevery,
                          width: 24,
                          height: 24,
                          colorFilter: const ColorFilter.mode(
                            CheckoutScreen.accentColor,
                            BlendMode.srcIn,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'checkout.delivery_on_time'.tr(),
                                textHeightBehavior:
                                    CheckoutScreen._textHeightBehavior,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w400,
                                  color: palette.subtitle,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                deliveryDateLabel,
                                textHeightBehavior:
                                    CheckoutScreen._textHeightBehavior,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: palette.title,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (!isStatusCheckout) ...[
                const SizedBox(height: CheckoutScreen.formSectionSpacing),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: CheckoutScreen.contentPadding,
                  ),
                  child: Column(
                    children: [
                      CheckoutInputField(
                        label: 'checkout.promo_code_label'.tr(),
                        controller: _promoController,
                        hintText: 'checkout.promo_placeholder'.tr(),
                        autofillHints: const <String>[],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: TapArea(
                          onTap: _isApplyingPromo
                              ? null
                              : (hasPromoApplied
                                  ? _removePromoCode
                                  : _applyPromoCode),
                          child: _isApplyingPromo
                              ? Center(
                                  child: SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: isDark
                                          ? AppPalette.gradient600Start
                                          : CheckoutScreen.accentColor,
                                    ),
                                  ),
                                )
                              : Text(
                                  hasPromoApplied
                                      ? 'checkout.promo_remove'.tr()
                                      : 'checkout.apply'.tr(),
                                  textAlign: TextAlign.center,
                                  textHeightBehavior:
                                      CheckoutScreen._textHeightBehavior,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    height: 1,
                                    color: isDark
                                        ? AppPalette.gradient600Start
                                        : CheckoutScreen.accentColor,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
                ],
                const SizedBox(height: CheckoutScreen.formSectionSpacing),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: CheckoutScreen.contentPadding,
                  ),
                  child: CheckoutSectionCard(
                  radius: CheckoutSectionCard.summaryCardRadius,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (isStatusCheckout)
                        CheckoutPriceRow(
                          label: statusCheckout.title,
                          value:
                              '${CartItemCard.formatPrice(statusCheckout.amount)} $currency',
                        )
                      else ...[
                        CheckoutPriceRow(
                          label: 'checkout.products'.tr(),
                          value:
                              '${CartItemCard.formatPrice(productsTotal)} $currency',
                        ),
                        const SizedBox(height: 12),
                        CheckoutPriceRow(
                          label: 'checkout.discount'.tr(),
                          value:
                              '${CartItemCard.formatPrice(discountAmount)} $currency',
                        ),
                        const SizedBox(height: 12),
                        CheckoutPriceRow(
                          label: 'checkout.delivery'.tr(),
                          value: deliveryPriceLabel,
                        ),
                      ],
                    ],
                  ),
                  ),
                ),
                const SizedBox(height: 12),
                const Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: CheckoutScreen.contentPadding,
                  ),
                  child: CheckoutLegalNotice(),
                ),
                const SizedBox(height: 16),
                ],
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppBottomSheetTheme.backgroundColor(context),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(CheckoutScreen.bottomPanelTopRadius),
                topRight: Radius.circular(CheckoutScreen.bottomPanelTopRadius),
              ),
            ),
            child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    CheckoutScreen.contentPadding,
                    CheckoutScreen.bottomPanelPadding,
                    CheckoutScreen.contentPadding,
                    bottomPadding + CheckoutScreen.bottomPanelPadding,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'checkout.total'.tr(
                          namedArgs: {
                            'amount': CartItemCard.formatPrice(payableTotal),
                            'currency': currency,
                          },
                        ),
                        textHeightBehavior: CheckoutScreen._textHeightBehavior,
                        style: AppTextStyles.h4.copyWith(
                          fontFamily:
                              Theme.of(context).platform == TargetPlatform.iOS
                                  ? '.SF Pro Text'
                                  : null,
                          color: isDark
                              ? AppPalette.gradient600Start
                              : AppColors.brand100,
                        ),
                      ),
                      const SizedBox(height: 16),
                      AppPrimaryButton(
                        label: _isSubmittingOrder
                            ? 'checkout.placing_order'.tr()
                            : 'checkout.place_order'.tr(),
                        onPressed: _isSubmittingOrder || _quotingDelivery
                            ? null
                            : _handlePayment,
                        enabled: !_isSubmittingOrder,
                        fontSize: 16,
                      ),
                    ],
                  ),
                ),
          ),
        ],
          ),
          if (_isSubmittingOrder)
            Positioned.fill(
              child: AbsorbPointer(
                child: ColoredBox(
                  color: const Color(0x99000000),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: isDark
                          ? AppPalette.gradient600Start
                          : CheckoutScreen.accentColor,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  List<String> _previewImagePaths(
    CartSnapshot? cart,
    List<CartItem> items,
  ) {
    if (cart != null && cart.items.isNotEmpty) {
      return [
        for (final item in cart.items) item.imageUrl,
      ];
    }

    return [
      for (final item in items) item.imagePath,
    ];
  }
}

class _CheckoutSelectedProductThumb extends StatelessWidget {
  const _CheckoutSelectedProductThumb({required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    const size = CheckoutScreen.productPreviewThumbSize;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: isDark ? context.palette.surface : AppColors.white,
        borderRadius: BorderRadius.circular(
          CheckoutScreen.productPreviewThumbRadius,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: ProductImageBackdrop(
        backgroundColor:
            isDark ? Colors.transparent : const Color(0xFFF6F6F6),
        logoSize: size,
        child: path.trim().isEmpty
            ? const SizedBox.shrink()
            : _CheckoutProductImage(path: path),
      ),
    );
  }
}

class _CheckoutProductImage extends StatelessWidget {
  const _CheckoutProductImage({required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    final resolved = AppConfig.resolveMediaUrl(path);
    final isNetwork = resolved.startsWith('http://') ||
        resolved.startsWith('https://');

    const size = CheckoutScreen.productPreviewThumbSize;

    if (isNetwork) {
      return CachedNetworkImage(
        imageUrl: resolved,
        width: size,
        height: size,
        fit: BoxFit.contain,
        memCacheWidth: NetworkImageCache.pixels(context, size),
        maxWidthDiskCache: NetworkImageCache.pixels(context, size),
        placeholder: (_, __) => const SizedBox.shrink(),
        errorWidget: (_, __, ___) => const SizedBox.shrink(),
      );
    }

    return Image.asset(
      path,
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => const SizedBox.shrink(),
    );
  }
}

class _CheckoutRadio extends StatelessWidget {
  const _CheckoutRadio({
    required this.isSelected,
    required this.selectedColor,
    required this.isDark,
  });

  final bool isSelected;
  final Color selectedColor;
  final bool isDark;

  static const size = 20.0;

  @override
  Widget build(BuildContext context) {
    final idle = isDark ? AppColors.grey500 : AppColors.grey400;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isSelected ? selectedColor : idle,
          width: isSelected ? 5 : 2,
        ),
      ),
    );
  }
}

class _FulfillmentModeTab extends StatelessWidget {
  const _FulfillmentModeTab({
    required this.label,
    required this.fee,
    this.feeLabel,
    required this.currency,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final int fee;
  final String? feeLabel;
  final String currency;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pending = fee < 0;
    final isFree = !pending && fee <= 0;
    final price = feeLabel ??
        (pending
            ? 'checkout.delivery_by_address'.tr()
            : isFree
                ? 'checkout.free'.tr()
                : '${CartItemCard.formatPrice(fee)} $currency');

    final selectedForeground = isDark
        ? AppPalette.primaryButtonTextColor
        : AppColors.white;
    final idleTitle = isDark ? context.palette.subtitle : AppColors.grey600;
    final idlePrice = isFree
        ? AppColors.success200
        : (isDark ? AppColors.grey400 : AppColors.grey500);

    return TapArea(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: 52,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: isSelected && !isDark ? AppColors.brand100 : null,
            gradient: isSelected && isDark ? AppPalette.gradient600 : null,
            borderRadius: BorderRadius.circular(16),
            border: isSelected
                ? null
                : Border.all(
                    color: isDark ? AppColors.grey700 : AppColors.grey200,
                  ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    height: 1.05,
                    color: isSelected ? selectedForeground : idleTitle,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  price,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    height: 1.05,
                    color: isSelected ? selectedForeground : idlePrice,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CheckoutDeliveryOption extends StatelessWidget {
  const _CheckoutDeliveryOption({
    required this.method,
    required this.priceLabel,
    required this.etaLabel,
    required this.isSelected,
    required this.onTap,
  });

  final DeliveryMethod method;
  final String priceLabel;
  final String? etaLabel;
  final bool isSelected;
  final VoidCallback onTap;

  static const _accentColor = Color(0xFFC09360);
  static const _innerGap = 8.0;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedAccent = isDark ? AppPalette.gradient600Start : _accentColor;
    final label = method.label.trim().isEmpty ? method.id : method.label;
    final eta = etaLabel?.trim() ?? '';
    final details = [priceLabel.trim(), eta].where((part) => part.isNotEmpty);

    return TapArea(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CheckoutRadio(
            isSelected: isSelected,
            selectedColor: selectedAccent,
            isDark: isDark,
          ),
          const SizedBox(width: _innerGap),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  height: 1.2,
                  color: isDark ? AppColors.white : context.palette.title,
                ),
              ),
              if (details.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  details.join(' · '),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    height: 1.2,
                    color: context.palette.subtitle,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _CheckoutPaymentOption extends StatelessWidget {
  const _CheckoutPaymentOption({
    required this.method,
    required this.isSelected,
    required this.onTap,
  });

  final RemotePaymentMethod method;
  final bool isSelected;
  final VoidCallback onTap;

  static const _accentColor = Color(0xFFC09360);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedAccent =
        isDark ? AppPalette.gradient600Start : _accentColor;
    final localLogo = _localLogoAsset(method);
    final networkLogo = AppConfig.resolveMediaUrl(method.logoUrl);
    final hasNetworkLogo = networkLogo.startsWith('http://') ||
        networkLogo.startsWith('https://');

    Widget logo;
    if (localLogo != null) {
      logo = Image.asset(
        localLogo,
        height: 24,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
      );
    } else if (hasNetworkLogo) {
      logo = CachedNetworkImage(
        imageUrl: networkLogo,
        height: 24,
        fit: BoxFit.contain,
        memCacheWidth: NetworkImageCache.pixels(context, 120),
        maxWidthDiskCache: NetworkImageCache.pixels(context, 120),
        errorWidget: (_, _, _) => _label(context),
      );
    } else {
      logo = _label(context);
    }

    return TapArea(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? AppColors.grey800 : AppColors.grey100)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? selectedAccent
                : (isDark ? AppColors.grey700 : AppColors.grey200),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: logo,
        ),
      ),
    );
  }

  String? _localLogoAsset(RemotePaymentMethod method) {
    final haystack = '${method.code} ${method.label}'.toLowerCase();
    if (haystack.contains('payme')) return ResImages.payme;
    if (haystack.contains('click')) return ResImages.click;
    return null;
  }

  Widget _label(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tint = isDark ? AppColors.white : context.palette.title;
    final code = method.code.trim().toLowerCase();
    final icon = switch (code) {
      'cod' || 'cash' || 'cash_on_delivery' => Icons.payments_outlined,
      _ => null,
    };

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 24, color: tint),
          const SizedBox(width: 8),
        ],
        Text(
          method.label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            height: 1.2,
            color: context.palette.subtitle,
          ),
        ),
      ],
    );
  }
}
