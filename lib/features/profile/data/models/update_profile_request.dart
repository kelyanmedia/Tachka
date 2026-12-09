class UpdateProfileRequest {
  const UpdateProfileRequest({
    required this.name,
    required this.phone,
    required this.email,
    required this.locale,
    required this.subscribeNews,
    this.birthday,
  });

  final String name;
  final DateTime? birthday;
  final String phone;
  final String email;
  final String locale;
  final bool subscribeNews;

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'birthday': birthday == null
          ? null
          : _formatDate(birthday!),
      'phone': phone,
      'email': email,
      'locale': locale,
      'subscribe_news': subscribeNews,
    };
  }

  static String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}
