import 'package:easy_localization/easy_localization.dart';

import '../../data/models/delivery_method.dart';

String? deliveryEtaDateLabel(
  DeliveryMethod method, {
  required String languageCode,
  DateTime? now,
}) {
  final id = method.id.trim().toLowerCase();
  if (id.contains('detail')) {
    return 'checkout.delivery_same_day'.tr();
  }

  final explicit = method.etaLabel.trim();
  if (explicit.isNotEmpty) return explicit;

  final minDays = method.minEtaDays;
  final maxDays = method.maxEtaDays;
  if (minDays == null && maxDays == null) return null;

  final startDays = (minDays ?? maxDays ?? 0).clamp(0, 365);
  final endDays = (maxDays ?? minDays ?? 0).clamp(0, 365);
  final fromOffset = startDays <= endDays ? startDays : endDays;
  final toOffset = startDays <= endDays ? endDays : startDays;

  final today = now ?? DateTime.now();
  final from = DateTime(today.year, today.month, today.day)
      .add(Duration(days: fromOffset));
  final to = DateTime(today.year, today.month, today.day)
      .add(Duration(days: toOffset));

  final locale = switch (languageCode) {
    'ru' => 'ru',
    'uz' => 'uz',
    _ => 'en',
  };

  if (from == to) {
    return DateFormat('d MMM', locale).format(from);
  }

  if (from.year == to.year && from.month == to.month) {
    if (languageCode == 'en') {
      return '${DateFormat('MMM d', locale).format(from)}–${to.day}';
    }
    return '${from.day}–${to.day} ${DateFormat('MMM', locale).format(to)}';
  }

  return '${DateFormat('d MMM', locale).format(from)} – ${DateFormat('d MMM', locale).format(to)}';
}

String? deliveryEtaNote(DeliveryMethod method) {
  final note = method.etaNote.trim();
  if (note.isNotEmpty) return note;

  final minDays = method.minEtaDays;
  final maxDays = method.maxEtaDays;
  if (minDays == null && maxDays == null) return null;

  final start = minDays ?? maxDays ?? 0;
  final end = maxDays ?? minDays ?? 0;
  if (start == end) {
    return 'checkout.delivery_in_days_single'.tr(
      namedArgs: {'days': '$start'},
    );
  }

  return 'checkout.delivery_in_days'.tr(
    namedArgs: {
      'min': '${start <= end ? start : end}',
      'max': '${start <= end ? end : start}',
    },
  );
}
