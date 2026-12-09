# Carpro Mobile App — API List for Backend

**App:** carpro_uz (Flutter)  
**Base URL:** `https://carpro.uz/api`  
**Date:** 2026-07-25  

**Summary**
- Implemented in app: **~41 endpoints**
- Still needed to complete app: **~17 endpoints** (includes product video)

---

## Список для бэкенда (что ещё нужно) — RU

Краткий чеклист для разработки. Можно копировать и отправлять.

### Высокий приоритет
1. **Профиль** — обновление данных + аватар  
   - `PATCH /v1/auth/me` (или `/v1/user/profile`) — имя, дата рождения, телефон, email  
   - `POST /v1/user/avatar` — загрузка аватара (multipart)

2. **Адреса доставки — CRUD**  
   - `GET /v1/user/addresses` — список  
   - `POST /v1/user/addresses` — создать (`address`/`text`, `latitude`, `longitude`)  
   - `PATCH /v1/user/addresses/{id}` — обновить  
   - `DELETE /v1/user/addresses/{id}` — удалить

3. **Платежи — инициализация + статус**  
   - `POST /v1/orders/{orderNumber}/pay` (или `/v1/payments/initiate`) — начать оплату  
   - `GET /v1/orders/{orderNumber}/payment-status` (или `/v1/payments/{id}`) — статус оплаты

4. **Видеообзор товара**  
   - `GET /v1/products/{slug}/videos` — список видео  
   - или поля в карточке товара: `video_url`, `video_thumbnail`, `videos[]`

### Средний приоритет
5. **Мои промокоды**  
   - `GET /v1/user/promo-codes` — список  
   - `GET /v1/user/promo-codes/{id}` — детали (опционально)

6. **Мои отзывы (список)**  
   - `GET /v1/profile/reviews` — отзывы текущего пользователя

7. **Отмена заказа**  
   - `POST /v1/orders/{orderNumber}/cancel`

8. **Удалить промокод из корзины**  
   - `DELETE /v1/cart/promo`

9. **Фильтры каталога / facets**  
   - `GET /v1/products/filters` (или `/v1/facets`) — бренды, объёмы, применение, диапазон цен  
   - плюс query-параметры в `GET /v1/products` / `GET /v1/search`: `brand`, `volume`, `application`

### Опционально
10. **Смена пароля** (для авторизованного пользователя)  
    - `POST /v1/auth/change-password`

11. **Очистить корзину**  
    - `DELETE /v1/cart`

---

## Base URL / conventions (EN details below)

| Item | Detail |
|------|--------|
| Auth | `Authorization: Bearer <access_token>` |
| Guest cart | `X-Guest-Token: <guest_token>` (from cart `meta.guest_token`) |
| Envelope | `{ "message"?, "data", "meta"? }` |
| Money | `{ "amount", "currency", "formatted" }` (usually `UZS`) |
| Pagination `meta` | `current_page`, `last_page`, `per_page`, `total` |

---

## 1. Auth (DONE — 9)

| # | Method | Path | Purpose | Request body | Response notes |
|---|--------|------|---------|--------------|----------------|
| 1 | `POST` | `/v1/auth/register` | Register | `name`, `email`, `phone`, `password` | `data.token`, `data.user` |
| 2 | `POST` | `/v1/auth/login` | Login | `login`, `password` | `data.token`, `data.user` |
| 3 | `POST` | `/v1/auth/otp/request` | Send OTP | `phone` | `data.phone`, optional `debug_code` |
| 4 | `POST` | `/v1/auth/otp/verify` | Verify OTP | `phone`, `code`, `name` | `data.token`, `data.user` |
| 5 | `POST` | `/v1/auth/forgot-password` | Forgot password OTP | `phone` | message + phone |
| 6 | `POST` | `/v1/auth/reset-password` | Reset password | `phone`, `code`, `password`, `password_confirmation` | `message` |
| 7 | `POST` | `/v1/auth/refresh` | Refresh token | (Bearer) | `data.token`, `data.user` |
| 8 | `GET` | `/v1/auth/me` | Current user | — | `data`: `id`, `name`, `phone`, `email`, `phone_verified` |
| 9 | `POST` | `/v1/auth/logout` | Logout | — | `message` |
| 9b | `DELETE` | `/v1/auth/account` | Delete account (App Store) | Bearer | `message` — permanently deletes user |

**User object:** `id`, `name`, `phone`, `email`, `phone_verified`

---

## 2. Catalog / Home / Content (DONE — 15)

| # | Method | Path | Purpose | Query / notes |
|---|--------|------|---------|---------------|
| 10 | `GET` | `/v1/home` | Home sections | `data.bestsellers`, `data.new_arrivals`, `data.recommendations` |
| 11 | `GET` | `/v1/categories` | Categories tree | `id`, `slug`, `name`, `description`, `image`, `is_featured`, `children[]` |
| 12 | `GET` | `/v1/products` | Product list | `page`, `category_slug`, `category`, `category_id`, `search`, `min_price`, `max_price` |
| 13 | `GET` | `/v1/products/{slug}` | Product detail | Full product payload |
| 14 | `GET` | `/v1/products/{slug}/reviews` | Product reviews | `page` |
| 15 | `POST` | `/v1/products/{slug}/reviews` | Create review | body: `rating`, `body` |
| 16 | `GET` | `/v1/search` | Search | `q`, `page`, category + price filters |
| 17 | `GET` | `/v1/banners` | Banners | `title`, `subtitle`, `image`, CTA urls |
| 18 | `GET` | `/v1/promotions` | Promotions | `slug`, `title`, `description`, `image`, `cta_url` |
| 19 | `GET` | `/v1/partners` | Partners | `name`, `description`, `logo`, `website_url` |
| 20 | `GET` | `/v1/blog/articles` | Blog list | posts or slug list |
| 21 | `GET` | `/v1/blog/articles/{slug}` | Blog detail | title, body, image, category, tags |
| 22 | `GET` | `/v1/blog/categories` | Blog categories | `slug`, `label` |
| 23 | `GET` | `/v1/config` | App config | locales, currency, payment_methods, maintenance, min_app_version |
| 24 | `GET` | `/v1/user/status` | Loyalty status | tier code/label/icon (`start` / `silver` / `gold`) |

### Product fields used by app
`id`, `slug`, `name`, `subtitle`, `short_description`, `price`, `old_price`, `image`, `images[]`, `availability{value,label}`, `rating`, `reviews_count`, `is_bestseller`, `is_new`, `is_recommended`, `is_on_promo`, `category{id,slug,name}`, `brand{id,slug,name}`, `description`, `variants[{id,volume,price,stock,is_default}]`, `specifications[{name,value}]`, optional `silver_price` / `gold_price`, `purchased_count`

**Video (needed — currently mocked in app):** prefer either nested on product detail **or** dedicated endpoint (see R17 below):
- Option A (on product detail): `video_url` + `video_thumbnail` / `video_thumbnail_url`
- Option B (list): `videos[]` with `{ id, url, thumbnail_url, title }`
- Option C (endpoint): `GET /v1/products/{slug}/videos`

### Review fields used by app
`id`, `rating`, `body`/`text`, author name, images, `verified_purchase`

---

## 3. Cart (DONE — 5)

| # | Method | Path | Purpose | Request |
|---|--------|------|---------|---------|
| 25 | `GET` | `/v1/cart` | Get cart | — |
| 26 | `POST` | `/v1/cart/items` | Add item | `product_id`, `product_variant_id`, `quantity` |
| 27 | `PATCH` | `/v1/cart/items/{id}` | Update qty | `quantity` |
| 28 | `DELETE` | `/v1/cart/items/{id}` | Remove item | — |
| 29 | `POST` | `/v1/cart/promo` | Apply promo | `code` |

**Cart snapshot:** `id`, `currency`, `items[]`, `totals`, `item_count`, `promo_code_id`, optional `meta.guest_token`  
**Totals:** `subtotal`, discounts, `grand_total`

---

## 4. Orders & Checkout (DONE — 5)

| # | Method | Path | Purpose | Notes |
|---|--------|------|---------|-------|
| 30 | `GET` | `/v1/orders/delivery-methods` | Delivery methods | code/label + fee |
| 31 | `GET` | `/v1/orders/stores` | Pickup stores | name, address, lat/lng, phone |
| 32 | `GET` | `/v1/orders` | Orders list | `page` |
| 33 | `POST` | `/v1/orders` | Create order | see body below |
| 34 | `GET` | `/v1/orders/{orderNumber}` | Order detail | by order number (e.g. `CP-000003`) |

### Create order body
```json
{
  "customer_name": "string",
  "customer_phone": "string",
  "customer_email": "string",
  "delivery_method_code": "bts|pickup|transasia|emu|...",
  "delivery_address": "string",
  "comment": "string",
  "promocode": "string",
  "store_id": 1,
  "latitude": 41.31,
  "longitude": 69.24
}
```
(`store_id` / coords are optional; sent for pickup and map-selected delivery.)

### Order fields used by app
`id`, `order_number`, `status{value,label}`, `payment_status{value,label}`, `payment_method`, `delivery_method_code`, `delivery_address`, `comment`, `customer{name,phone,email}`, `totals{items_total,discount_total,delivery_fee,grand_total}`, `created_at`, `items[]`, `tracking[]`

---

## 5. Wishlist (DONE — 2)

| # | Method | Path | Purpose | Request |
|---|--------|------|---------|---------|
| 35 | `GET` | `/v1/favorites` | List favorites | `page` |
| 36 | `POST` | `/v1/favorites/toggle` | Toggle favorite | `product_id` → `data.in_wishlist` |

---

## 6. Notifications & Push (DONE — 5)

| # | Method | Path | Purpose | Notes |
|---|--------|------|---------|-------|
| 37 | `GET` | `/v1/notifications` | List | optional `type=order_status\|promotion`; `unread` count |
| 38 | `POST` | `/v1/notifications/{id}/read` | Mark one read | — |
| 39 | `POST` | `/v1/notifications/read-all` | Mark all read | — |
| 40 | `POST` | `/v1/devices` | Register FCM device | `device_id`, `platform`, `push_token`, `app_version` |
| 41 | `DELETE` | `/v1/devices/{deviceId}` | Unregister device | returns `{ "message": "Устройство удалено" }` |

---

## 7. STILL REQUIRED (not wired in app yet — ~17)

Please implement these so mobile can remove mocks / local-only storage.

### A. Profile (HIGH)

| # | Method | Suggested path | Purpose | Request / response |
|---|--------|----------------|---------|-------------------|
| R1 | `PATCH` | `/v1/auth/me` or `/v1/user/profile` | Update profile | `name`, `birth_date`, `phone`, `email` |
| R2 | `POST` | `/v1/user/avatar` | Upload avatar | multipart image |

**Current app state:** My Data saves only in memory.

### B. Delivery addresses (HIGH)

| # | Method | Suggested path | Purpose | Fields |
|---|--------|----------------|---------|--------|
| R3 | `GET` | `/v1/user/addresses` | List addresses | — |
| R4 | `POST` | `/v1/user/addresses` | Create | `text`/`address`, `latitude`, `longitude` |
| R5 | `PATCH` | `/v1/user/addresses/{id}` | Update | same fields |
| R6 | `DELETE` | `/v1/user/addresses/{id}` | Delete | — |

**Current app state:** SharedPreferences only (`id`, `text`, `latitude`, `longitude`).

### C. Promo wallet (MEDIUM)

| # | Method | Suggested path | Purpose | Fields needed by UI |
|---|--------|----------------|---------|---------------------|
| R7 | `GET` | `/v1/user/promo-codes` | User promo list | `code`, title, description, `min_order_amount`, `max_uses`, `status`, `valid_until` |
| R8 | `GET` | `/v1/user/promo-codes/{id}` | Promo detail | same (optional if included in list) |

**Current app state:** wired to `GET /v1/promo-codes` (`discount`, `min_order_amount`, `expires_at`, `is_used`, `is_active`).

### D. My reviews (MEDIUM)

| # | Method | Suggested path | Purpose | Fields |
|---|--------|----------------|---------|--------|
| R9 | `GET` | `/v1/profile/reviews` | Reviews written by user | product, rating, body, status, photos |

**Current app state:** wired to `GET /v1/profile/reviews`.  
(Create review already exists: `POST /v1/products/{slug}/reviews`)

### E. Payments (HIGH)

| # | Method | Suggested path | Purpose | Notes |
|---|--------|----------------|---------|-------|
| R10 | `POST` | `/v1/orders/{orderNumber}/pay` or `/v1/payments/initiate` | Start payment | return payment URL / provider payload |
| R11 | `GET` | `/v1/orders/{orderNumber}/payment-status` or `/v1/payments/{id}` | Payment status | pending/paid/failed |

**Current app state:** creates order then shows success screen without real payment API.

### F. Orders extras (MEDIUM)

| # | Method | Suggested path | Purpose |
|---|--------|----------------|---------|
| R12 | `POST` | `/v1/orders/{order}/cancel` | Cancel order — **wired** (`cancel_reason`) |

### G. Cart extras (MEDIUM)

| # | Method | Suggested path | Purpose |
|---|--------|----------------|---------|
| R13 | `DELETE` | `/v1/cart/promo` | Remove applied promo — **wired** |
| R14 | `DELETE` | `/v1/cart` | Clear cart (optional) |

### H. Catalog filters (MEDIUM)

| # | Method | Suggested path | Purpose |
|---|--------|----------------|---------|
| R15 | `GET` | `/v1/catalog/filters` | Brands, categories, availability, attributes + price range | **Wired in app** |

Also extend product/search list query with:
- `brand` / `brands`
- `attributes`
- `availability`
- `price_min` / `price_max`
- `sort` (`popular`, `price_asc`, `price_desc`, `new`)

**Current app state:** filter UI loads facets from `/v1/catalog/filters` and sends params to `/v1/products`.

### I. Optional auth

| # | Method | Suggested path | Purpose |
|---|--------|----------------|---------|
| R16 | `POST` | `/v1/auth/change-password` | Change password while logged in |

### J. Product video review (HIGH)

App shows **«Видеообзор»** on product detail. Currently uses a mock MP4. Need real video from backend.

| # | Method | Suggested path | Purpose | Response |
|---|--------|----------------|---------|----------|
| R17 | `GET` | `/v1/products/{slug}/videos` | Product video review(s) | `data[]` videos |

**Video item fields:**
```json
{
  "id": 1,
  "url": "https://cdn.example.com/videos/product.mp4",
  "thumbnail_url": "https://cdn.example.com/videos/product.jpg",
  "title": "Видеообзор"
}
```

**Alternative (also OK):** include on product detail `GET /v1/products/{slug}`:
```json
{
  "video_url": "https://...",
  "video_thumbnail": "https://...",
  "videos": [
    { "id": 1, "url": "https://...", "thumbnail_url": "https://...", "title": "..." }
  ]
}
```

**Current app state:** mock video URL (`BigBuckBunny.mp4`) hardcoded for UI testing.

---

## 8. Mobile status by feature

| Feature | Status | Notes |
|---------|--------|-------|
| Auth | Done | |
| Home / banners / promotions | Done | |
| Categories / products / search | Done | filters incomplete |
| Product reviews create/list | Done | my-reviews list missing |
| Product video review | Missing | mock MP4; need `videos` API or fields on product |
| Cart | Done | |
| Wishlist | Done | |
| Checkout create order | Partial | payment missing |
| Orders list/detail | Partial | cancel missing |
| Notifications + push tokens | Done | |
| Blog / partners / config / loyalty | Done | |
| Profile edit | Missing | local only |
| Addresses | Missing | local SharedPreferences |
| My promo codes | Wired | `GET /v1/promo-codes` |
| My reviews | Wired | `GET /v1/profile/reviews` |
| Payment gateway | Missing | |

---

## 9. Notes for backend

1. Paths are under `/api` → full example: `https://carpro.uz/api/v1/auth/login`
2. Support **Bearer** auth and **guest cart token**
3. Product list sends both `category_slug` and `category` with same slug
4. Search uses `q`; category product list uses `search`
5. Order detail is fetched by **order_number** (e.g. `CP-000003`), not only numeric id
6. Relative media URLs should resolve under `https://carpro.uz`
7. Please confirm payment provider flow (redirect URL vs in-app SDK)

---

## Quick counts

| | Count |
|--|------:|
| Already used by mobile | **41** |
| Still required to complete | **~17** |
| Total for full production app | **~58** |

If anything above already exists on backend with different paths/names, share the OpenAPI/Swagger and mobile can be remapped.
