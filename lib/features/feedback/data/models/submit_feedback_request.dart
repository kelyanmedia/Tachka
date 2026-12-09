class SubmitFeedbackRequest {
  const SubmitFeedbackRequest({
    required this.name,
    required this.phone,
    required this.message,
    required this.source,
  });

  final String name;
  final String phone;
  final String message;
  final String source;

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'phone': phone,
      'message': message,
      'source': source,
    };
  }
}
