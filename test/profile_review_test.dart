import 'package:flutter_test/flutter_test.dart';

import 'package:carpro_uz/features/profile/data/models/profile_review.dart';

void main() {
  test('parses /v1/profile/reviews response schema', () {
    final items = ProfileReview.listFromResponse({
      'data': [
        {
          'id': '42',
          'product': {
            'id': '7',
            'slug': 'drivetrain-degreaser',
            'name': 'Drivetrain Degreaser',
            'image': '/storage/products/degreaser.png',
          },
          'order_number': 'CP-1001',
          'rating': 5,
          'body': 'Отличный продукт',
          'is_verified_purchase': true,
          'likes_count': 2,
          'status': {
            'value': 'moderation',
            'label': 'На модерации',
          },
          'rejection_reason': null,
          'admin_reply': null,
          'photos': ['/storage/reviews/1.jpg'],
          'published_at': null,
          'created_at': '2026-08-01T10:00:00Z',
        },
      ],
      'meta': {'current_page': 1, 'total': 1},
    });

    expect(items, hasLength(1));
    final review = items.first.toPresentation();
    expect(review.id, '42');
    expect(review.productSlug, 'drivetrain-degreaser');
    expect(review.title, 'Drivetrain Degreaser');
    expect(review.rating, 5);
    expect(review.text, 'Отличный продукт');
    expect(review.statusLabel, 'На модерации');
    expect(review.isPending, isTrue);
    expect(review.isNetworkImage, isTrue);
    expect(review.orderNumber, 'CP-1001');
  });
}
