class LocalizedText {
  const LocalizedText(this._values);

  final Map<String, String> _values;

  bool get isEmpty => _values.isEmpty;

  String resolve({String? languageCode}) {
    if (_values.isEmpty) {
      return '';
    }

    final lang = languageCode?.toLowerCase();
    if (lang != null) {
      final exact = _values[lang];
      if (exact != null && exact.isNotEmpty) {
        return exact;
      }
    }

    for (final fallback in ['ru', 'uz', 'en', 'default']) {
      final value = _values[fallback];
      if (value != null && value.isNotEmpty) {
        return value;
      }
    }

    for (final value in _values.values) {
      if (value.isNotEmpty) {
        return value;
      }
    }

    return '';
  }

  factory LocalizedText.fromDynamic(dynamic value) {
    if (value == null) {
      return const LocalizedText({});
    }

    if (value is String) {
      final trimmed = value.trim();
      if (trimmed.isEmpty) {
        return const LocalizedText({});
      }

      return LocalizedText({'default': trimmed});
    }

    if (value is Map) {
      final map = <String, String>{};
      for (final entry in value.entries) {
        final text = entry.value?.toString().trim() ?? '';
        if (text.isNotEmpty) {
          map[entry.key.toString().toLowerCase()] = text;
        }
      }
      return LocalizedText(map);
    }

    return const LocalizedText({});
  }

  static LocalizedText fromCategoryJson(Map<String, dynamic> json) {
    final name = LocalizedText.fromDynamic(json['name']);
    if (!name.isEmpty) {
      return name;
    }

    final title = LocalizedText.fromDynamic(json['title']);
    if (!title.isEmpty) {
      return title;
    }

    final translations = json['translations'];
    if (translations is Map<String, dynamic>) {
      final map = <String, String>{};
      for (final entry in translations.entries) {
        final langData = entry.value;
        if (langData is! Map<String, dynamic>) {
          continue;
        }

        final localized = LocalizedText.fromDynamic(
          langData['title'] ?? langData['name'],
        );
        if (!localized.isEmpty) {
          map[entry.key.toString().toLowerCase()] = localized.resolve();
        }
      }

      if (map.isNotEmpty) {
        return LocalizedText(map);
      }
    }

    return const LocalizedText({});
  }
}
