import 'package:carpro_uz/app/router/tab_slide_transition.dart';
import 'package:carpro_uz/features/home/presentation/widgets/product_image_viewer_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> openViewer(
    WidgetTester tester, {
    required List<String> images,
    int initialIndex = 0,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => ProductImageViewerSheet.show(
                  context: context,
                  images: images,
                  initialIndex: initialIndex,
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byType(ProductImageViewerSheet), findsOneWidget);
  }

  Future<void> swipe(WidgetTester tester, Offset delta) async {
    await tester.fling(find.byType(PageView), delta, 400);
    await tester.pumpAndSettle();
  }

  const one = ['assets/images/missing_1.png'];
  const two = ['assets/images/missing_1.png', 'assets/images/missing_2.png'];

  testWidgets('swipe down closes the photo', (tester) async {
    await openViewer(tester, images: one);
    await swipe(tester, const Offset(0, 250));
    expect(find.byType(ProductImageViewerSheet), findsNothing);
  });

  testWidgets('swipe up closes the photo', (tester) async {
    await openViewer(tester, images: one);
    await swipe(tester, const Offset(0, -250));
    expect(find.byType(ProductImageViewerSheet), findsNothing);
  });

  testWidgets('short vertical drag snaps back and keeps the photo open',
      (tester) async {
    await openViewer(tester, images: one);
    await tester.timedDrag(
      find.byType(PageView),
      const Offset(0, 40),
      const Duration(milliseconds: 800),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ProductImageViewerSheet), findsOneWidget);
  });

  testWidgets('swipe right on a single photo closes it', (tester) async {
    await openViewer(tester, images: one);
    await swipe(tester, const Offset(300, 0));
    expect(find.byType(ProductImageViewerSheet), findsNothing);
  });

  testWidgets('swipe left on a single photo closes it', (tester) async {
    await openViewer(tester, images: one);
    await swipe(tester, const Offset(-300, 0));
    expect(find.byType(ProductImageViewerSheet), findsNothing);
  });

  testWidgets('swipe left between photos pages instead of closing',
      (tester) async {
    await openViewer(tester, images: two);
    await swipe(tester, const Offset(-300, 0));
    expect(find.byType(ProductImageViewerSheet), findsOneWidget);
    final page = tester
        .widget<PageView>(find.byType(PageView))
        .controller!
        .page;
    expect(page, 1);

    // Last photo: one more swipe left closes the viewer.
    await swipe(tester, const Offset(-300, 0));
    expect(find.byType(ProductImageViewerSheet), findsNothing);
  });

  testWidgets('swipe right on the first photo closes it', (tester) async {
    await openViewer(tester, images: two);
    await swipe(tester, const Offset(300, 0));
    expect(find.byType(ProductImageViewerSheet), findsNothing);
  });

  group('TabSlideTransition direction', () {
    test('right tab slides from the right, left tab from the left', () {
      TabSlideTransition.registerTab(0);
      TabSlideTransition.registerTab(4);
      expect(TabSlideTransition.direction, 1);
      TabSlideTransition.registerTab(2);
      expect(TabSlideTransition.direction, -1);
      // Rebuilding the same tab keeps the last direction.
      TabSlideTransition.registerTab(2);
      expect(TabSlideTransition.direction, -1);
      TabSlideTransition.registerTab(3);
      expect(TabSlideTransition.direction, 1);
    });
  });
}
