class CreateProductReviewRequest {
  const CreateProductReviewRequest({
    required this.rating,
    required this.body,
  });

  final int rating;
  final String body;

  Map<String, dynamic> toJson() {
    return {
      'rating': rating,
      'body': body,
      // Some environments accept `text` instead of / in addition to `body`.
      'text': body,
    };
  }
}
