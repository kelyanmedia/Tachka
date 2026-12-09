import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/maps/geo_point.dart';

import '../../../auth/presentation/providers/auth_session_provider.dart';
import '../../../checkout/presentation/models/selected_map_location.dart';
import '../../data/models/create_profile_address_request.dart';
import '../../data/models/profile_address.dart';
import '../models/delivery_address.dart';
import '../models/user_profile.dart';
import 'user_profile_provider.dart';

final deliveryAddressesProvider =
    AsyncNotifierProvider<DeliveryAddressesNotifier, List<DeliveryAddress>>(
  DeliveryAddressesNotifier.new,
);

final profileAddressByIdProvider =
    FutureProvider.family<ProfileAddress?, int>((ref, addressId) async {
  final session = ref.watch(authSessionProvider);
  if (session.isGuest) {
    return null;
  }

  return ref.read(profileRepositoryProvider).fetchAddressById(addressId);
});

class DeliveryAddressesNotifier extends AsyncNotifier<List<DeliveryAddress>> {
  final Set<String> _remoteIds = {};

  @override
  Future<List<DeliveryAddress>> build() async {
    final session = ref.watch(authSessionProvider);
    if (session.isGuest) {
      _remoteIds.clear();
      return const [DeliveryAddress(id: 'local-1')];
    }

    final remote =
        await ref.read(profileRepositoryProvider).fetchAddresses();
    _remoteIds
      ..clear()
      ..addAll(remote.map((address) => address.id));

    if (remote.isEmpty) {
      return const [DeliveryAddress(id: 'local-1')];
    }

    return remote
        .map((address) => address.toDeliveryAddress())
        .toList(growable: false);
  }

  bool _isNewAddress(DeliveryAddress address) {
    return !_remoteIds.contains(address.id);
  }

  Future<void> _refreshFromRemote() async {
    final remote =
        await ref.read(profileRepositoryProvider).fetchAddresses();
    _remoteIds
      ..clear()
      ..addAll(remote.map((address) => address.id));

    state = AsyncData(
      remote.isEmpty
          ? const [DeliveryAddress(id: 'local-1')]
          : remote
              .map((address) => address.toDeliveryAddress())
              .toList(growable: false),
    );
  }

  /// Prefer a loaded remote profile so address create does not send empty phone.
  Future<UserProfile> _resolvedProfile() async {
    var profile = ref.read(userProfileProvider);
    if (profile.phone.trim().isNotEmpty && profile.fullName.trim().isNotEmpty) {
      return profile;
    }

    try {
      final remote = await ref.read(remoteUserProfileProvider.future);
      if (remote != null) {
        profile = remote.toUserProfile();
        ref.read(userProfileOverrideProvider.notifier).state = profile;
      }
    } catch (_) {}

    return profile;
  }

  CreateProfileAddressRequest _toWriteRequest({
    required DeliveryAddress address,
    required UserProfile profile,
    required GeoPoint defaultPoint,
  }) {
    final point = address.point ?? defaultPoint;
    final parsed = _parseAddressLine(address.text);
    final city = address.city.trim().isNotEmpty
        ? address.city.trim()
        : parsed.city;
    final street = parsed.street.trim().isNotEmpty
        ? parsed.street.trim()
        : address.text.trim();

    return CreateProfileAddressRequest(
      title: address.title.trim().isNotEmpty
          ? address.title.trim()
          : 'profile.address_default_title'.tr(),
      city: city,
      street: street,
      apartment: address.apartment.trim(),
      entrance: address.entrance.trim(),
      floor: address.floor.trim(),
      recipientName: profile.fullName,
      phone: profile.phone,
      comment: address.comment.trim(),
      country: 'UZ',
      latitude: point.latitude,
      longitude: point.longitude,
    );
  }

  /// API requires non-empty `city`. Map lines look like
  /// "Uzbekistan, Tashkent, Amir Temur Square".
  static ({String city, String street}) parseAddressLine(String raw) {
    return _parseAddressLine(raw);
  }

  static ({String city, String street}) _parseAddressLine(String raw) {
    const defaultCity = 'Tashkent';
    const knownCities = <String, String>{
      'tashkent': 'Tashkent',
      'ташкент': 'Tashkent',
      'toshkent': 'Tashkent',
      'samarkand': 'Samarkand',
      'самарканд': 'Samarkand',
      'samarqand': 'Samarqand',
      'bukhara': 'Bukhara',
      'бухара': 'Bukhara',
      'buxoro': 'Buxoro',
      'andijan': 'Andijan',
      'андижан': 'Andijan',
      'andijon': 'Andijon',
      'namangan': 'Namangan',
      'наманган': 'Namangan',
      'fergana': 'Fergana',
      'фергана': 'Fergana',
      'fargona': "Farg'ona",
      "farg'ona": "Farg'ona",
      'nukus': 'Nukus',
      'нукус': 'Nukus',
    };
    const countries = {
      'uzbekistan',
      'узбекистан',
      'oʻzbekiston',
      "o'zbekiston",
      'uz',
    };

    final text = raw.trim();
    if (text.isEmpty) {
      return (city: defaultCity, street: defaultCity);
    }

    final parts = text
        .split(',')
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .toList(growable: false);

    if (parts.length == 1) {
      final only = parts.first;
      final known = knownCities[only.toLowerCase()];
      if (known != null) {
        return (city: known, street: known);
      }
      return (city: defaultCity, street: only);
    }

    var cityIndex = -1;
    var city = '';
    for (var i = 0; i < parts.length; i++) {
      final known = knownCities[parts[i].toLowerCase()];
      if (known != null) {
        cityIndex = i;
        city = known;
        break;
      }
    }

    if (cityIndex < 0) {
      // Country, City, Street… or City, Street…
      final firstIsCountry = countries.contains(parts.first.toLowerCase());
      cityIndex = firstIsCountry && parts.length >= 2 ? 1 : 0;
      city = parts[cityIndex];
    }

    final streetParts = <String>[
      for (var i = 0; i < parts.length; i++)
        if (i != cityIndex && !countries.contains(parts[i].toLowerCase()))
          parts[i],
    ];

    final street =
        streetParts.isNotEmpty ? streetParts.join(', ') : text;

    return (
      city: city.trim().isEmpty ? defaultCity : city.trim(),
      street: street,
    );
  }

  Future<String?> deleteAddress(String id) async {
    final session = ref.read(authSessionProvider);
    if (session.isGuest || !_remoteIds.contains(id)) {
      final current = [
        for (final address in state.asData?.value ?? const <DeliveryAddress>[])
          if (address.id != id) address,
      ];
      state = AsyncData(
        current.isEmpty ? const [DeliveryAddress(id: 'local-1')] : current,
      );
      return null;
    }

    final addressId = int.tryParse(id);
    if (addressId == null) {
      return null;
    }

    final result =
        await ref.read(profileRepositoryProvider).deleteAddress(addressId);
    _remoteIds.remove(id);
    await _refreshFromRemote();
    return result.message;
  }

  Future<String?> setPrimaryAddress(String id) async {
    final session = ref.read(authSessionProvider);
    if (session.isGuest || !_remoteIds.contains(id)) {
      return null;
    }

    final addressId = int.tryParse(id);
    if (addressId == null) {
      return null;
    }

    final result = await ref
        .read(profileRepositoryProvider)
        .setPrimaryAddress(addressId);
    await _refreshFromRemote();
    return result.message;
  }

  Future<String?> save(List<DeliveryAddress> addresses) async {
    final session = ref.read(authSessionProvider);
    final cleaned = [
      for (final address in addresses)
        if (address.text.trim().isNotEmpty || address.point != null)
          DeliveryAddress(
            id: address.id,
            title: address.title.trim(),
            text: address.text.trim(),
            city: address.city.trim(),
            apartment: address.apartment.trim(),
            entrance: address.entrance.trim(),
            floor: address.floor.trim(),
            comment: address.comment.trim(),
            point: address.point,
            isPrimary: address.isPrimary,
          ),
    ];

    if (session.isGuest) {
      state = AsyncData(
        cleaned.isEmpty ? const [DeliveryAddress(id: 'local-1')] : cleaned,
      );
      return null;
    }

    final keptIds = cleaned.map((address) => address.id).toSet();
    final toDelete = _remoteIds.difference(keptIds).toList(growable: false);
    final toCreate = cleaned.where(_isNewAddress).toList(growable: false);
    final toUpdate = cleaned
        .where((address) => !_isNewAddress(address))
        .toList(growable: false);

    if (toCreate.isEmpty && toUpdate.isEmpty && toDelete.isEmpty) {
      state = AsyncData(
        cleaned.isEmpty ? const [DeliveryAddress(id: 'local-1')] : cleaned,
      );
      return null;
    }

    final profile = await _resolvedProfile();
    final defaultPoint = SelectedMapLocation.defaultPickupPoint;
    final repository = ref.read(profileRepositoryProvider);
    String? lastMessage;

    for (final id in toDelete) {
      final addressId = int.tryParse(id);
      if (addressId == null) continue;
      final result = await repository.deleteAddress(addressId);
      if (result.message.isNotEmpty) {
        lastMessage = result.message;
      }
      _remoteIds.remove(id);
    }

    for (final address in toUpdate) {
      final addressId = int.tryParse(address.id);
      if (addressId == null) continue;

      final result = await repository.updateAddress(
        addressId,
        _toWriteRequest(
          address: address,
          profile: profile,
          defaultPoint: defaultPoint,
        ),
      );
      if (result.message.isNotEmpty) {
        lastMessage = result.message;
      }
    }

    for (final address in toCreate) {
      final result = await repository.createAddress(
        _toWriteRequest(
          address: address,
          profile: profile,
          defaultPoint: defaultPoint,
        ),
      );
      lastMessage = result.message.isNotEmpty ? result.message : lastMessage;
      _remoteIds.add(result.address.id);
    }

    await _refreshFromRemote();
    return lastMessage;
  }

  /// Create or update a single address and refresh the list.
  Future<String?> upsertAddress(DeliveryAddress address) async {
    final session = ref.read(authSessionProvider);
    final prepared = DeliveryAddress(
      id: address.id,
      title: address.title.trim(),
      text: address.text.trim(),
      city: address.city.trim(),
      apartment: address.apartment.trim(),
      entrance: address.entrance.trim(),
      floor: address.floor.trim(),
      comment: address.comment.trim(),
      point: address.point,
      isPrimary: address.isPrimary,
    );

    if (prepared.text.isEmpty && prepared.point == null) {
      return null;
    }

    if (session.isGuest) {
      final current = [
        for (final item in state.asData?.value ?? const <DeliveryAddress>[])
          if (item.text.trim().isNotEmpty ||
              item.point != null ||
              item.city.trim().isNotEmpty)
            item,
      ];
      final index = current.indexWhere((item) => item.id == prepared.id);
      if (index >= 0) {
        current[index] = prepared;
      } else {
        current.add(prepared);
      }
      state = AsyncData(List<DeliveryAddress>.unmodifiable(current));
      return null;
    }

    final profile = await _resolvedProfile();
    final defaultPoint = SelectedMapLocation.defaultPickupPoint;
    final repository = ref.read(profileRepositoryProvider);
    String? message;

    if (_isNewAddress(prepared)) {
      final result = await repository.createAddress(
        _toWriteRequest(
          address: prepared,
          profile: profile,
          defaultPoint: defaultPoint,
        ),
      );
      message = result.message.isNotEmpty ? result.message : null;
      _remoteIds.add(result.address.id);
    } else {
      final addressId = int.tryParse(prepared.id);
      if (addressId == null) return null;

      final result = await repository.updateAddress(
        addressId,
        _toWriteRequest(
          address: prepared,
          profile: profile,
          defaultPoint: defaultPoint,
        ),
      );
      message = result.message.isNotEmpty ? result.message : null;
    }

    await _refreshFromRemote();
    return message;
  }
}
