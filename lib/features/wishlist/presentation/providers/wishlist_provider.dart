import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../../core/localization/app_locale_code_provider.dart';
import '../../../../core/network/dio_provider.dart';
import '../../../auth/presentation/providers/auth_session_provider.dart';
import '../../../home/presentation/models/home_models.dart';
import '../../../products/data/models/products_page_result.dart';
import '../../../products/presentation/mappers/product_mapper.dart';
import '../../data/favorites_api.dart';
import '../../data/favorites_repository.dart';

final favoritesApiProvider = Provider<FavoritesApi>((ref) {
  return FavoritesApi(ref.watch(dioProvider));
});

final favoritesRepositoryProvider = Provider<FavoritesRepository>((ref) {
  return FavoritesRepository(ref.watch(favoritesApiProvider));
});

final favoritesProvider = FutureProvider<ProductsPageResult>((ref) async {
  if (ref.watch(authSessionProvider).isGuest) {
    return const ProductsPageResult(
      products: [],
      meta: ProductsPageMeta(
        currentPage: 1,
        lastPage: 1,
        perPage: 0,
        total: 0,
      ),
    );
  }

  return ref.read(favoritesRepositoryProvider).fetchFavorites();
});

/// Local ID overrides until the favorites API matches the last toggle.
final wishlistOverridesProvider = StateProvider<Set<String>?>((ref) => null);

/// Products liked (or still pending) that are not in the last API list yet.
final wishlistOptimisticProductsProvider =
    StateProvider<Map<String, HomeProductItem>>((ref) => const {});

final wishlistProductIdsProvider = Provider<Set<String>>((ref) {
  final overrides = ref.watch(wishlistOverridesProvider);
  if (overrides != null) {
    return overrides;
  }

  final favorites = ref.watch(favoritesProvider);
  final cachedIds = favorites.value?.products
      .map((product) => product.routeId)
      .toSet();

  return favorites.maybeWhen(
    data: (result) =>
        result.products.map((product) => product.routeId).toSet(),
    orElse: () => cachedIds ?? const {},
  );
});

final wishlistProductsProvider = Provider<AsyncValue<List<HomeProductItem>>>(
  (ref) {
    final favorites = ref.watch(favoritesProvider);
    final overrides = ref.watch(wishlistOverridesProvider);
    final optimistic = ref.watch(wishlistOptimisticProductsProvider);
    final languageCode = ref.watch(appLocaleCodeProvider);

    List<HomeProductItem> merge(List<HomeProductItem> apiProducts) {
      var products = apiProducts;
      if (overrides != null) {
        products =
            products.where((product) => overrides.contains(product.id)).toList();
      }

      final ids = products.map((product) => product.id).toSet();
      final extras = optimistic.values.where((product) {
        if (ids.contains(product.id)) return false;
        if (overrides != null && !overrides.contains(product.id)) return false;
        return true;
      });

      if (extras.isEmpty) return products;
      return [...extras, ...products];
    }

    final apiProducts = favorites.value?.products
            .map(
              (product) => mapAppProductToHomeItem(
                product,
                languageCode: languageCode,
              ),
            )
            .toList(growable: false) ??
        const <HomeProductItem>[];
    final products = merge(apiProducts);

    if (products.isEmpty &&
        (favorites.isLoading || !favorites.hasValue) &&
        !favorites.hasError) {
      return const AsyncLoading();
    }

    if (products.isEmpty && favorites.hasError && !favorites.hasValue) {
      return AsyncError(favorites.error!, favorites.stackTrace!);
    }

    return AsyncData(products);
  },
);

final wishlistCountProvider = Provider<int>((ref) {
  final favorites = ref.watch(favoritesProvider);
  final apiTotal = favorites.maybeWhen(
    data: (result) => result.meta.total,
    orElse: () => null,
  );

  if (ref.watch(wishlistOverridesProvider) == null &&
      apiTotal != null &&
      apiTotal > 0) {
    return apiTotal;
  }

  return ref.watch(wishlistProductIdsProvider).length;
});

final isProductInWishlistProvider = Provider.family<bool, String>((ref, id) {
  return ref.watch(wishlistProductIdsProvider).contains(id);
});

final wishlistControllerProvider = Provider<WishlistController>((ref) {
  return WishlistController(ref);
});

class WishlistController {
  const WishlistController(this._ref);

  final Ref _ref;

  void refresh() => refreshWishlist(_ref);

  Future<bool> toggle(HomeProductItem product) => toggleWishlist(_ref, product);
}

void refreshWishlist(Ref ref) {
  if (ref.read(authSessionProvider).isGuest) return;
  ref.invalidate(favoritesProvider);
  unawaited(ref.read(favoritesProvider.future).then((result) {
    _syncLocalWishlistAfterFetch(ref, result);
  }));
}

void _applyWishlistOverride(Ref ref, Set<String> ids) {
  ref.read(wishlistOverridesProvider.notifier).state = ids;
}

void _setOptimisticProduct(
  Ref ref,
  HomeProductItem product, {
  required bool liked,
}) {
  final extras = Map<String, HomeProductItem>.from(
    ref.read(wishlistOptimisticProductsProvider),
  );
  if (liked) {
    extras[product.id] = product;
  } else {
    extras.remove(product.id);
  }
  ref.read(wishlistOptimisticProductsProvider.notifier).state = extras;
}

void _syncLocalWishlistAfterFetch(Ref ref, ProductsPageResult result) {
  final apiIds = result.products.map((product) => product.routeId).toSet();
  final extras = Map<String, HomeProductItem>.from(
    ref.read(wishlistOptimisticProductsProvider),
  );
  extras.removeWhere((id, _) => apiIds.contains(id));
  ref.read(wishlistOptimisticProductsProvider.notifier).state = extras;

  final overrides = ref.read(wishlistOverridesProvider);
  if (overrides == null) return;

  final pendingLikes = overrides.difference(apiIds);
  final pendingUnlikes = apiIds.difference(overrides);
  if (pendingLikes.isEmpty && pendingUnlikes.isEmpty) {
    ref.read(wishlistOverridesProvider.notifier).state = null;
  }
}

void _toggleWishlistLocally(Ref ref, HomeProductItem product) {
  final ids = Set<String>.from(ref.read(wishlistProductIdsProvider));
  final liked = !ids.contains(product.id);
  if (liked) {
    ids.add(product.id);
  } else {
    ids.remove(product.id);
  }
  _applyWishlistOverride(ref, ids);
  _setOptimisticProduct(ref, product, liked: liked);
}

Future<bool> toggleWishlist(Ref ref, HomeProductItem product) async {
  final wasInWishlist =
      ref.read(wishlistProductIdsProvider).contains(product.id);
  final productId = product.productId;

  if (productId == null || productId <= 0) {
    _toggleWishlistLocally(ref, product);
    return !wasInWishlist;
  }

  final previousIds = Set<String>.from(ref.read(wishlistProductIdsProvider));
  final optimisticIds = Set<String>.from(previousIds);
  if (optimisticIds.contains(product.id)) {
    optimisticIds.remove(product.id);
  } else {
    optimisticIds.add(product.id);
  }
  _applyWishlistOverride(ref, optimisticIds);
  _setOptimisticProduct(ref, product, liked: !wasInWishlist);

  try {
    final result =
        await ref.read(favoritesRepositoryProvider).toggleFavorite(productId);

    final syncedIds = Set<String>.from(previousIds);
    if (result.inWishlist) {
      syncedIds.add(product.id);
    } else {
      syncedIds.remove(product.id);
    }
    _applyWishlistOverride(ref, syncedIds);
    _setOptimisticProduct(ref, product, liked: result.inWishlist);

    ref.invalidate(favoritesProvider);
    unawaited(ref.read(favoritesProvider.future).then((page) {
      _syncLocalWishlistAfterFetch(ref, page);
    }));

    // true = added by this tap
    return !wasInWishlist && result.inWishlist;
  } catch (_) {
    _applyWishlistOverride(ref, previousIds);
    _setOptimisticProduct(ref, product, liked: wasInWishlist);
    return false;
  }
}
