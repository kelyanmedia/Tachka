import 'package:carpro_uz/app/theme/app_palette.dart';
import 'package:carpro_uz/core/localization/locale_utils.dart';
import 'package:carpro_uz/features/categories/presentation/pages/category_detail_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await EasyLocalization.ensureInitialized();
  });

  testWidgets('CategoryDetailScreen builds without error', (tester) async {
    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: LocaleUtils.supportedLocales,
        path: 'assets/translations',
        fallbackLocale: const Locale('ru'),
        child: ProviderScope(
          child: MaterialApp(
            theme: ThemeData(
              extensions: const [AppPalette.dark],
            ),
            home: const CategoryDetailScreen(categoryId: 'protect'),
          ),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(CategoryDetailScreen), findsOneWidget);
  });
}
