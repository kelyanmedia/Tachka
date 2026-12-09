# CARPRO Uzbekistan (carpro_uz)

Flutter mobile app for **CARPRO Uzbekistan** — professional car care chemistry: catalog, cart, checkout, orders, loyalty, blog, and push notifications.

| | |
|---|---|
| **Package** | `carpro_uz` |
| **Bundle / application id** | `uz.carpro.shop` |
| **Version** | `1.0.5+5` |
| **API** | `https://carpro.uz/api` |
| **Website** | `https://carpro.uz` |

---

## Stack

- **Flutter** (SDK `^3.10.1`)
- **State:** Riverpod
- **Navigation:** go_router
- **HTTP:** Dio
- **Locales:** easy_localization (`ru` / `uz` / `en`)
- **Maps:** Yandex MapKit
- **Push:** Firebase Messaging + local notifications
- **Storage:** flutter_secure_storage, shared_preferences

---

## Project structure

```
lib/
  app/           # router, theme, localization wiring
  core/          # network, config, firebase, storage, shared widgets
  features/      # feature modules (auth, home, catalog, cart, checkout, …)
assets/
  images/ icons/ translations/
docs/
  API_CONTRACT_FOR_BACKEND.md
android/ ios/
```

Each feature typically follows: `data/` (API + models) → `presentation/` (pages, providers, widgets).

---

## Prerequisites

- Flutter SDK matching the project (`flutter --version`)
- Xcode 15+ (iOS), Android Studio / SDK (Android)
- CocoaPods (`cd ios && pod install`)
- Firebase: `GoogleService-Info.plist` (iOS), `google-services.json` (Android)
- Yandex MapKit API key configured in iOS `AppDelegate` / `Info.plist` and Android as needed

---

## Setup

```bash
flutter pub get
cd ios && pod install && cd ..
```

### Run

```bash
# Default production API
flutter run

# Optional API override
flutter run --dart-define=API_BASE_URL=https://staging.example.com/api
```

### Tests

```bash
flutter test
```

### Build (test / release)

```bash
# Android APK / App Bundle
flutter build apk --release
flutter build appbundle --release

# iOS (archive via Xcode or)
flutter build ipa --release
```

Bump version in `pubspec.yaml` (`version: x.y.z+build`) before uploading TestFlight / Play Console.

---

## Configuration

| Item | Where |
|------|--------|
| API base URL | `lib/core/config/app_config.dart` (`API_BASE_URL` dart-define override) |
| Theme (light / dark) | `lib/app/theme/` — `AppPalette`, theme providers |
| Routes | `lib/app/router/` |
| Translations | `assets/translations/{ru,uz,en}.json` |
| Backend API notes | `docs/API_CONTRACT_FOR_BACKEND.md` |

---

## Main features

- Onboarding, auth (login / register / OTP / password recovery)
- Home, categories, search, product detail (reviews, video when available)
- Cart (guest + authenticated), checkout, map address picker
- Orders list, order detail, order tracking map
- Profile: data, addresses, promo codes, reviews, language, theme, delete account
- Loyalty / status tiers
- Blog, notifications inbox
- Push notifications (FCM)
- Light & dark mode

---

## TestFlight / beta notes

Known backend gaps that affect testers (UI is kept as designed):

1. **Payment** — order create works; full online payment initiate/status may be incomplete  
2. **Delete account** — `DELETE /v1/auth/account` may 404 (session still cleared locally)  
3. **Loyalty buy** — purchase API not live (“feature developing”)  
4. **Product video** — needs `video_review` (or `/videos`) filled on backend  
5. **Order tracking** — map/ETA may use placeholders until coords/arrival are provided  
6. **Push on iOS** — test on a **physical device**; APNs key must be set in Firebase  

---

## APIs still needed (high level)

See also `docs/API_CONTRACT_FOR_BACKEND.md` (partially outdated — profile/addresses/promo are already wired).

**Priority for production:**

1. Payment initiate + status  
2. `DELETE /v1/auth/account`  
3. Loyalty purchase (tier / tariff)  
4. Product `video_review` or `GET /v1/products/{slug}/videos`  
5. Order tracking: coordinates + arrival / ETA  
6. Product silver/gold prices + howto (if required by design)

---

## Conventions

- Prefer `context.palette` and `context.scaffoldFill` for theme-aware colors  
- Do not change UI to work around missing APIs without product approval  
- Feature folders stay self-contained; shared UI lives under `lib/core/widgets` and `lib/app/theme`

---

## License

Private project — not published to pub.dev (`publish_to: 'none'`).
