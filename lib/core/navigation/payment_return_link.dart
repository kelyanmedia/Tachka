import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../app/router/app_router.dart';
import '../../app/router/route_names.dart';
import '../../features/cart/presentation/providers/cart_provider.dart';
import '../../features/checkout/presentation/models/payment_result_payload.dart';
import '../../features/orders/presentation/providers/delivery_methods_provider.dart';

/// `carpro://payment?payment_id=57&order=CP-000057`
///
/// Click/Payme `return_url` should be this link so the redirect opens the app.
const paymentReturnScheme = 'carpro';
const paymentReturnHost = 'payment';

/// Checkout listens to this and re-checks the payment already in progress.
final paymentReturnTickProvider = StateProvider<int>((ref) => 0);

bool isPaymentReturnLink(Uri uri) {
  return uri.scheme.toLowerCase() == paymentReturnScheme &&
      uri.host.toLowerCase() == paymentReturnHost;
}

int? paymentReturnId(Uri uri) {
  final raw = uri.queryParameters['payment_id']?.trim() ?? '';
  final id = int.tryParse(raw);
  if (id == null || id <= 0) return null;
  return id;
}

String? paymentReturnOrderNumber(Uri uri) {
  final order = uri.queryParameters['order']?.trim() ?? '';
  if (order.isEmpty) return null;
  return order;
}

/// Opens the installed app from a payment redirect and shows the result.
class PaymentReturnListener extends ConsumerStatefulWidget {
  const PaymentReturnListener({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<PaymentReturnListener> createState() =>
      _PaymentReturnListenerState();
}

class _PaymentReturnListenerState extends ConsumerState<PaymentReturnListener> {
  StreamSubscription<Uri>? _subscription;
  String? _lastUri;
  DateTime? _lastAt;

  @override
  void initState() {
    super.initState();
    final links = AppLinks();
    _subscription = links.uriLinkStream.listen(_onUri, onError: (_) {});
    links.getInitialLink().then((uri) {
      if (!mounted || uri == null) return;
      _onUri(uri);
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  void _onUri(Uri uri) {
    if (!isPaymentReturnLink(uri)) return;
    final key = uri.toString();
    final now = DateTime.now();
    if (_lastUri == key &&
        _lastAt != null &&
        now.difference(_lastAt!) < const Duration(seconds: 2)) {
      return;
    }
    _lastUri = key;
    _lastAt = now;

    final path = ref.read(appRouterProvider).state.uri.path;
    if (path == RouteNames.checkout) {
      ref.read(paymentReturnTickProvider.notifier).state++;
      return;
    }
    if (path == RouteNames.paymentCompleted) return;
    unawaited(_openPaymentResult(uri));
  }

  Future<void> _openPaymentResult(Uri uri) async {
    final paymentId = paymentReturnId(uri);
    if (paymentId == null) return;

    try {
      final payment = await ref
          .read(ordersRepositoryProvider)
          .fetchPayment(paymentId: paymentId);
      if (!mounted) return;

      final orderNumber = paymentReturnOrderNumber(uri);
      var amount = 0;
      DateTime? date;
      var resolvedOrderNumber = orderNumber ?? '';
      if (orderNumber != null) {
        try {
          final order = await ref
              .read(ordersRepositoryProvider)
              .fetchOrderByNumber(orderNumber);
          if (!mounted) return;
          amount = order.totals.grandTotal.amountValue;
          date = order.createdAtDate;
          if (order.orderNumber.trim().isNotEmpty) {
            resolvedOrderNumber = order.orderNumber.trim();
          }
        } catch (_) {
          // Status still comes from the payment.
        }
      }

      if (!mounted) return;
      final router = ref.read(appRouterProvider);
      final path = router.state.uri.path;
      if (path == RouteNames.checkout) {
        ref.read(paymentReturnTickProvider.notifier).state++;
        return;
      }
      if (path == RouteNames.paymentCompleted) return;

      if (payment.isPaid) {
        await clearCartAfterOrder(ref);
        if (!mounted) return;
      }

      router.push(
        RouteNames.paymentCompleted,
        extra: PaymentResultPayload(
          isSuccess: payment.isPaid,
          awaitingConfirmation: false,
          orderNumber: resolvedOrderNumber.isEmpty ? null : resolvedOrderNumber,
          amount: amount,
          paymentMethod: payment.providerLabel.trim(),
          paymentStatus: payment.statusLabel,
          date: date ?? DateTime.now(),
          paymentId: payment.id > 0 ? payment.id : paymentId,
          orderId: payment.orderId > 0 ? payment.orderId : null,
          provider: payment.providerValue,
        ),
      );
    } catch (_) {
      // The user can open the app and pay again from checkout.
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
