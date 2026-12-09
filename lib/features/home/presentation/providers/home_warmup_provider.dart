import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_session_restore_provider.dart';
import '../../../banners/presentation/providers/banners_provider.dart';
import '../../../blog/providers/blog_provider.dart';
import '../../../categories/presentation/providers/categories_provider.dart';
import '../../../promotions/presentation/providers/promotions_provider.dart';
import 'home_products_provider.dart';

/// Starts Home API calls as soon as the session is restored, so the first
/// Home frame does not wait to *begin* fetching.
final homeWarmupProvider = Provider<void>((ref) {
  unawaited(_warmHome(ref));
});

Future<void> _warmHome(Ref ref) async {
  try {
    await ref.read(authSessionRestoreProvider.future);
  } catch (_) {
    return;
  }

  ref.read(homeFeedProvider);
  ref.read(bannersProvider);
  ref.read(categoriesProvider);
  ref.read(promotionsProvider);
  ref.read(blogArticlesProvider);
}
