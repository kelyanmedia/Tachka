import '../../data/models/delivery_method.dart';

/// Delivery time as the backend configures it: «1–2 дня», «2–5 дней».
///
/// Taken only from `min_eta_days` / `max_eta_days` of
/// `GET /orders/delivery-methods` — no carrier is hard-coded here, and no
/// calendar dates are made up (they looked like a promised fixed date).
String? deliveryEtaLabel(
  DeliveryMethod method, {
  required String languageCode,
}) {
  final explicit = method.etaLabel.trim();
  if (explicit.isNotEmpty) return explicit;

  final minDays = method.minEtaDays;
  final maxDays = method.maxEtaDays;
  if (minDays == null && maxDays == null) return null;

  final a = (minDays ?? maxDays!).clamp(0, 365);
  final b = (maxDays ?? minDays!).clamp(0, 365);
  return formatEtaDays(
    a <= b ? a : b,
    a <= b ? b : a,
    languageCode: languageCode,
  );
}

String formatEtaDays(int min, int max, {required String languageCode}) {
  final lang = switch (languageCode) {
    'ru' => 'ru',
    'uz' => 'uz',
    _ => 'en',
  };

  if (max <= 0) {
    return switch (lang) {
      'ru' => 'Сегодня',
      'uz' => 'Bugun',
      _ => 'Today',
    };
  }

  if (min <= 0) {
    return switch (lang) {
      'ru' => 'до $max ${_ruDaysGenitive(max)}',
      'uz' => '$max kungacha',
      _ => 'up to $max ${max == 1 ? 'day' : 'days'}',
    };
  }

  final range = min == max ? '$max' : '$min–$max';
  return switch (lang) {
    'ru' => '$range ${_ruDays(max)}',
    'uz' => '$range kun',
    _ => '$range ${max == 1 ? 'day' : 'days'}',
  };
}

/// 1 день, 2 дня, 5 дней, 21 день.
String _ruDays(int n) {
  final mod10 = n % 10;
  final mod100 = n % 100;
  if (mod10 == 1 && mod100 != 11) return 'день';
  if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) return 'дня';
  return 'дней';
}

/// до 1 дня, до 2 дней, до 21 дня.
String _ruDaysGenitive(int n) {
  return n % 10 == 1 && n % 100 != 11 ? 'дня' : 'дней';
}
