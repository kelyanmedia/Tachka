import 'dart:math' as math;

import '../../../../core/maps/geo_point.dart';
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

  final withinDays = _withinDaysOverride[method.id];
  if (withinDays != null) {
    return formatWithinDays(withinDays, languageCode: languageCode);
  }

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

/// Methods whose time the shop promises as «в течение N дней» regardless of
/// the backend range (Detail Shop is configured as 3–7 days there).
const _withinDaysOverride = <String, int>{'detail_shop': 3};

/// «В течение 3 дней» / «3 kun ichida» / «Within 3 days».
String formatWithinDays(int days, {required String languageCode}) {
  return switch (languageCode) {
    'ru' => 'В течение $days ${_ruDaysGenitive(days)}',
    'uz' => '$days kun ichida',
    _ => 'Within $days ${days == 1 ? 'day' : 'days'}',
  };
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

  // «до 7 дней» / «3–7 дней» read as «в течение недели» (Detail Shop).
  if (max == 7) {
    return switch (lang) {
      'ru' => 'В течение недели',
      'uz' => 'Bir hafta ichida',
      _ => 'Within a week',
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

/// Extra time on top of the courier's drive: the courier gets to the store,
/// picks up the order and hands it over.
const yandexHandoverMinutes = 20;

/// Yandex courier time for the chosen address: the drive (from the quote when
/// the server sends it, otherwise estimated from the store) + 20 minutes.
int? yandexEtaMinutes({
  int? quotedDriveMinutes,
  int? routeMeters,
  GeoPoint? from,
  GeoPoint? to,
}) {
  int? drive = quotedDriveMinutes;
  if (drive == null || drive <= 0) {
    double? meters = routeMeters?.toDouble();
    if ((meters == null || meters <= 0) && from != null && to != null) {
      // Streets are ~1.4× longer than the straight line in Tashkent.
      meters = _haversineMeters(from, to) * 1.4;
    }
    if (meters == null || meters <= 0) return null;
    // ~25 km/h average for a city courier.
    drive = (meters / 1000 / 25 * 60).ceil();
  }
  final total = drive + yandexHandoverMinutes;
  // Round up to 5 minutes — an estimate, not a promise to the minute.
  return ((total + 4) ~/ 5) * 5;
}

String formatEtaMinutes(int minutes, {required String languageCode}) {
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  final lang = switch (languageCode) {
    'ru' => 'ru',
    'uz' => 'uz',
    _ => 'en',
  };
  final (h, m) = switch (lang) {
    'ru' => ('ч', 'мин'),
    'uz' => ('soat', 'daqiqa'),
    _ => ('h', 'min'),
  };
  if (hours == 0) return '≈ $rest $m';
  if (rest == 0) return '≈ $hours $h';
  return '≈ $hours $h $rest $m';
}

double _haversineMeters(GeoPoint a, GeoPoint b) {
  const earth = 6371000.0;
  double rad(double deg) => deg * math.pi / 180;
  final dLat = rad(b.latitude - a.latitude);
  final dLon = rad(b.longitude - a.longitude);
  final h = math.pow(math.sin(dLat / 2), 2) +
      math.cos(rad(a.latitude)) *
          math.cos(rad(b.latitude)) *
          math.pow(math.sin(dLon / 2), 2);
  return 2 * earth * math.asin(math.sqrt(h));
}
