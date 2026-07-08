# Project Plan — Flutter E-Commerce App (UAS Praktikum Pemrograman Mobile)

## 1. Ringkasan Teknis

| Item | Detail |
|---|---|
| Framework | Flutter (Dart) |
| Base URL API | `https://api-tb-f2wk.onrender.com/api` |
| Auth | Bearer Token (JWT) — `access_token` dari `/auth/login`, disimpan via `SharedPreferences` |
| Backend | Express.js + Supabase (read-only bagi kita, **dilarang akses DB langsung**) |
| State Management | Provider / Riverpod (pilih salah satu, dipakai konsisten di seluruh app) |
| HTTP Client | `dio` (direkomendasikan karena interceptor untuk auto-attach token & refresh-handling lebih mudah dari `http`) |

> Catatan penting: Swagger menyebut server `http://localhost:3000`, tapi dokumen soal UAS menyebut base URL produksi `https://api-tb-f2wk.onrender.com/api`. **Gunakan base URL dari soal UAS**, bukan dari Swagger server default. Render free-tier biasanya cold-start lambat (~30-50 detik) — wajib ada timeout & retry handling (lihat bagian 7).

---

## 2. Arsitektur Aplikasi

Pendekatan: **layered / feature-first**, dengan pemisahan jelas antara:
- `core/` — hal yang dipakai lintas fitur (network client, storage, theme, utils, routing)
- `data/` — models + services (komunikasi API) + repositories
- `features/` — UI per modul (auth, products, cart, orders, reviews, admin, wishlist)
- `providers/` (atau `state/`) — state management per fitur

State mengalir: `UI (Widget)` → `Provider/Notifier` → `Repository` → `ApiService (dio)` → `REST API`

---

## 3. Struktur Folder Project

```
ecommerce_app/
├── android/
├── ios/
├── assets/
│   ├── images/
│   │   └── empty_cart.png          # ilustrasi empty state
│   └── icons/
├── lib/
│   ├── main.dart
│   ├── app.dart                     # MaterialApp, theme, routing
│   │
│   ├── core/
│   │   ├── config/
│   │   │   └── api_config.dart      # base URL, endpoint constants
│   │   ├── network/
│   │   │   ├── dio_client.dart      # dio instance + interceptors (token, logging)
│   │   │   ├── api_exception.dart   # custom exception class
│   │   │   └── api_result.dart      # wrapper sukses/gagal (Either-like)
│   │   ├── storage/
│   │   │   ├── token_storage.dart   # simpan/hapus access_token (SharedPreferences)
│   │   │   └── local_db.dart        # init Hive/SQLite (untuk wishlist)
│   │   ├── theme/
│   │   │   ├── app_theme.dart       # light & dark ThemeData
│   │   │   └── app_colors.dart
│   │   ├── routing/
│   │   │   └── app_router.dart      # named routes / go_router config
│   │   ├── utils/
│   │   │   ├── currency_formatter.dart   # format Rupiah (intl)
│   │   │   ├── date_formatter.dart
│   │   │   ├── validators.dart      # validasi email, password, alamat, dll
│   │   │   └── debouncer.dart       # untuk search bar (debounce ketik)
│   │   └── widgets/                 # shared widgets lintas fitur
│   │       ├── loading_indicator.dart
│   │       ├── error_view.dart      # tampilan error + tombol retry
│   │       ├── empty_state_view.dart
│   │       ├── app_shimmer.dart     # loading skeleton
│   │       ├── confirm_dialog.dart
│   │       └── custom_app_bar.dart
│   │
│   ├── data/
│   │   ├── models/
│   │   │   ├── user_model.dart
│   │   │   ├── role_model.dart
│   │   │   ├── category_model.dart
│   │   │   ├── product_model.dart
│   │   │   ├── cart_item_model.dart
│   │   │   ├── cart_model.dart
│   │   │   ├── order_model.dart
│   │   │   ├── order_item_model.dart
│   │   │   ├── review_model.dart
│   │   │   ├── dashboard_stats_model.dart
│   │   │   ├── top_product_model.dart
│   │   │   ├── pagination_model.dart
│   │   │   └── api_response_model.dart   # wrapper { success, message, data }
│   │   │
│   │   ├── services/                # 1 service = 1 grup endpoint, hanya urusan HTTP
│   │   │   ├── auth_service.dart        # register, login, profile (get/put), logout
│   │   │   ├── category_service.dart    # GET /categories
│   │   │   ├── product_service.dart     # GET /products, GET /products/:id
│   │   │   ├── cart_service.dart        # GET/POST/PUT/DELETE /cart
│   │   │   ├── order_service.dart       # POST/GET /orders, GET /orders/:id
│   │   │   ├── review_service.dart      # GET/POST/DELETE /reviews
│   │   │   └── dashboard_service.dart   # GET /dashboard/* (admin)
│   │   │
│   │   └── repositories/            # opsional tapi disarankan: business logic + cache ringan
│   │       ├── auth_repository.dart
│   │       ├── product_repository.dart
│   │       ├── cart_repository.dart
│   │       ├── order_repository.dart
│   │       ├── review_repository.dart
│   │       ├── dashboard_repository.dart
│   │       └── wishlist_repository.dart  # akses Hive/SQLite lokal
│   │
│   ├── providers/                   # atau state/ kalau pakai Riverpod
│   │   ├── auth_provider.dart       # status login, current user, auto-login check
│   │   ├── product_provider.dart    # list produk, search, filter, sort, pagination
│   │   ├── category_provider.dart
│   │   ├── cart_provider.dart       # isi cart + badge counter
│   │   ├── order_provider.dart
│   │   ├── review_provider.dart
│   │   ├── dashboard_provider.dart
│   │   ├── theme_provider.dart      # dark mode toggle + persist
│   │   └── wishlist_provider.dart
│   │
│   └── features/
│       ├── splash/
│       │   └── splash_screen.dart       # cek token tersimpan → auto-login / ke login
│       │
│       ├── auth/
│       │   ├── screens/
│       │   │   ├── register_screen.dart
│       │   │   ├── login_screen.dart
│       │   │   └── profile_screen.dart
│       │   └── widgets/
│       │       ├── auth_text_field.dart
│       │       └── profile_form.dart
│       │
│       ├── home/
│       │   └── home_screen.dart         # bottom nav: Beranda, Kategori, Keranjang, Pesanan, Profil
│       │
│       ├── products/
│       │   ├── screens/
│       │   │   ├── product_list_screen.dart
│       │   │   └── product_detail_screen.dart
│       │   └── widgets/
│       │       ├── product_card.dart
│       │       ├── product_search_bar.dart
│       │       ├── category_filter_chips.dart
│       │       ├── sort_dropdown.dart
│       │       ├── rating_stars.dart
│       │       └── review_form.dart
│       │
│       ├── cart/
│       │   ├── screens/
│       │   │   └── cart_screen.dart
│       │   └── widgets/
│       │       ├── cart_item_tile.dart
│       │       ├── quantity_stepper.dart
│       │       └── cart_summary_bar.dart
│       │
│       ├── checkout/
│       │   ├── screens/
│       │   │   ├── checkout_screen.dart
│       │   │   └── checkout_success_screen.dart
│       │   └── widgets/
│       │       └── order_summary_card.dart
│       │
│       ├── orders/
│       │   ├── screens/
│       │   │   ├── order_history_screen.dart
│       │   │   └── order_detail_screen.dart
│       │   └── widgets/
│       │       ├── order_card.dart
│       │       └── order_status_badge.dart
│       │
│       ├── admin/                       # OPSI A: Admin Dashboard
│       │   ├── screens/
│       │   │   ├── admin_dashboard_screen.dart
│       │   │   ├── admin_top_products_screen.dart
│       │   │   └── admin_order_management_screen.dart
│       │   └── widgets/
│       │       ├── stat_card.dart
│       │       ├── top_products_chart.dart   # fl_chart
│       │       └── order_status_dropdown.dart
│       │
│       └── wishlist/                    # OPSI B: Fitur User Lanjutan (jika dipilih)
│           ├── screens/
│           │   └── wishlist_screen.dart
│           └── widgets/
│               └── wishlist_button.dart
│
├── test/
│   ├── unit/
│   │   ├── currency_formatter_test.dart
│   │   └── validators_test.dart
│   └── widget/
│       └── product_card_test.dart
│
├── release/                          # tempat APK hasil build
│   └── app-release.apk
│
├── pubspec.yaml
├── analysis_options.yaml
└── README.md
```

---

## 4. Mapping Endpoint → Service → Layar

| Endpoint | Service | Provider | Layar Terkait |
|---|---|---|---|
| `POST /auth/register` | `auth_service` | `auth_provider` | Register |
| `POST /auth/login` | `auth_service` | `auth_provider` | Login |
| `GET /auth/profile` | `auth_service` | `auth_provider` | Profil |
| `PUT /auth/profile` | `auth_service` | `auth_provider` | Profil (edit) |
| `GET /categories` | `category_service` | `category_provider` | Filter kategori di list produk |
| `GET /products` | `product_service` | `product_provider` | Daftar produk (search, filter, sort, pagination) |
| `GET /products/:id` | `product_service` | `product_provider` | Detail produk |
| `GET /reviews/product/:productId` | `review_service` | `review_provider` | Detail produk (list ulasan) |
| `POST /reviews/product/:productId` | `review_service` | `review_provider` | Form ulasan di detail produk |
| `DELETE /reviews/:id` | `review_service` | `review_provider` | Hapus ulasan milik sendiri |
| `GET /cart` | `cart_service` | `cart_provider` | Keranjang, badge counter |
| `POST /cart` | `cart_service` | `cart_provider` | Tombol "Tambah ke Keranjang" |
| `PUT /cart/:id` | `cart_service` | `cart_provider` | +/- quantity |
| `DELETE /cart/:id` | `cart_service` | `cart_provider` | Hapus item |
| `DELETE /cart` | `cart_service` | `cart_provider` | Kosongkan keranjang |
| `POST /orders` | `order_service` | `order_provider` | Checkout |
| `GET /orders` | `order_service` | `order_provider` | Riwayat pesanan |
| `GET /orders/:id` | `order_service` | `order_provider` | Detail pesanan |
| `PUT /orders/:id/status` | `order_service` | `dashboard_provider`/`order_provider` | Admin — manajemen pesanan |
| `GET /orders/admin/all` | `order_service` | `dashboard_provider` | Admin — semua pesanan |
| `GET /dashboard/stats` | `dashboard_service` | `dashboard_provider` | Admin — statistik |
| `GET /dashboard/top-products` | `dashboard_service` | `dashboard_provider` | Admin — produk terlaris |
| `GET /dashboard/recent-orders` | `dashboard_service` | `dashboard_provider` | Admin — pesanan terbaru (opsional ditampilkan) |
| `GET /dashboard/low-stock` | `dashboard_service` | `dashboard_provider` | (Opsional, tidak diminta soal tapi tersedia di API) |

> Catatan: endpoint `POST/PUT/DELETE /categories` dan `POST/PUT/DELETE/POST .../image /products` ada di Swagger tapi **tidak diminta** soal UAS (soal hanya minta baca produk & kategori). Tidak perlu diimplementasikan kecuali ingin nilai plus.

---

## 5. Detail Teknis per Modul

### 5.1 Autentikasi
- Endpoint register pakai field `email`, `password`, `full_name` (bukan `name`) — sesuaikan key JSON body dengan field di Swagger.
- Response login berisi `access_token`, `refresh_token`, dan objek `user` (termasuk `role`: `"customer"`/`"admin"`). **Simpan juga `role` user** di local storage untuk menentukan apakah user diarahkan ke Home biasa atau (jika ditambahkan) opsi masuk ke Admin Dashboard.
- API tidak menyediakan refresh-token-flow otomatis di endpoint lain → kalau token expired (401), arahkan user logout otomatis dan kembali ke Login (interceptor dio `onError` → cek status 401 → clear token → redirect).
- Validasi password minimal 6 karakter sesuai soal (server mungkin punya aturan sendiri, tangani pesan error dari API apa adanya).
- Auto-login: di `splash_screen.dart`, cek token tersimpan → jika ada, panggil `GET /auth/profile` untuk validasi token masih hidup → kalau sukses ke Home, kalau 401 ke Login.

### 5.2 Katalog Produk
- Query params yang didukung API: `search`, `category_id` (UUID, bukan nama kategori), `sort` (`price_asc|price_desc|newest`), `page`, `limit`.
- Response list produk sudah membawa objek `categories` nested (id, name, slug) — tidak perlu request terpisah untuk nama kategori per produk.
- Response punya object `pagination`: `{ page, limit, total, totalPages }` → pakai ini untuk infinite scroll (load more saat `page < totalPages`).
- Search bar wajib pakai **debounce** (300–500ms) supaya tidak request API di setiap ketikan.
- Detail produk: `average_rating` dan `total_reviews` sudah disediakan langsung oleh `GET /products/:id`, tidak perlu hitung manual di client.
- Format harga: gunakan `intl` `NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ')`.

### 5.3 Keranjang
- Perhatikan: response `GET /cart` di Swagger contoh hanya menunjukkan `cart_id, total_items, grand_total` di level atas — **list item kemungkinan ada di field tambahan (mis. `items`)** yang tidak terlihat lengkap di contoh Swagger. **Wajib hit endpoint langsung via Postman/Swagger "Try it out" sebelum coding model** untuk konfirmasi struktur asli field item (nama produk, gambar, harga satuan, subtotal per item).
- `POST /cart` body: `{ product_id, quantity }`. Jika produk sudah ada di cart, quantity ditambahkan otomatis oleh server (tidak perlu logic merge di client).
- Validasi stok terjadi di server (400 jika stok tidak cukup) — tangkap pesan error dan tampilkan ke user, jangan asumsikan stok di client selalu akurat.
- Badge counter sebaiknya bind ke `total_items` dari cart provider (refresh setelah setiap add/update/delete).

### 5.4 Checkout & Pesanan
- `POST /orders` hanya butuh `shipping_address` (wajib, validasi ≥10 karakter sesuai soal) dan `notes` (opsional). Tidak ada pemilihan item — checkout otomatis dari **seluruh isi keranjang**.
- Setelah checkout sukses: cart otomatis dikosongkan oleh server → refresh cart provider agar badge counter ikut update.
- Status pesanan dari API: `pending, processing, shipped, delivered, cancelled` — siapkan mapping warna konsisten, contoh:
  - pending → orange/amber
  - processing → blue
  - shipped → purple/indigo
  - delivered → green
  - cancelled → red
- Nomor pesanan ditampilkan dari 8 karakter pertama field `id` (UUID) sesuai instruksi soal.
- `GET /orders` & `GET /orders/admin/all` keduanya mendukung `page` & `limit` → pagination sama seperti produk.

### 5.5 Ulasan (Reviews)
- 1 user hanya bisa 1 ulasan per produk (constraint unik di server, respon 409 jika dobel) — tangani pesan error spesifik ini ke user ("Anda sudah memberi ulasan untuk produk ini").
- Form ulasan hanya tampil kalau user sudah login (cek via `auth_provider`).
- Tombol hapus ulasan hanya tampil pada ulasan milik user sendiri sendiri (`reviewer.id == currentUser.id`).

### 5.6 Admin Dashboard (Opsi A)
- Wajib cek `role == admin` sebelum mengizinkan akses ke rute admin (baik dari hasil login maupun re-check via `/auth/profile`).
- Transisi status sesuai aturan server:
  - `pending → processing | cancelled`
  - `processing → shipped | cancelled`
  - `shipped → delivered`
  - `delivered` dan `cancelled` = final, tidak bisa diubah lagi.
  - Implementasikan validasi ini juga di sisi client (disable opsi status yang tidak valid di dropdown) agar UX lebih baik, meski server juga akan menolak (400) jika transisi salah.
- Chart produk terlaris bisa pakai `fl_chart` (BarChart) dari hasil `GET /dashboard/top-products`.

### 5.7 Fitur Lanjutan (Opsi B, jika dipilih sebagai pengganti Admin)
- Wishlist: simpan **product_id + snapshot data ringan (nama, harga, gambar)** secara lokal via Hive/SQLite — bukan dari API, jadi harus standalone dari status login/token.
- Dark Mode: simpan preferensi di `SharedPreferences`, load saat `app.dart` start sebelum `MaterialApp` dirender (hindari flicker tema).
- Notifikasi lokal: trigger di handler sukses `POST /orders` menggunakan `flutter_local_notifications`, perlu setup permission khusus Android 13+ (`POST_NOTIFICATIONS`) dan inisialisasi channel.

---

## 6. State Management — Pola yang Disarankan

Gunakan `ChangeNotifier` (Provider) atau `StateNotifier` (Riverpod) per fitur dengan pola state standar:

```dart
enum ViewStatus { initial, loading, loadingMore, success, error, empty }

class ProductState {
  final ViewStatus status;
  final List<Product> products;
  final String? errorMessage;
  final int currentPage;
  final bool hasMore;
}
```

Pola ini dipakai konsisten di semua provider (product, cart, order, review, dashboard) supaya UI bisa generically menampilkan: loading skeleton (`shimmer`), error view + retry, empty state, atau data.

---

## 7. Penanganan Masalah Teknis & Edge Case

1. **Render.com cold start** — server gratisan biasanya "tidur" jika idle lama, request pertama bisa 30-50 detik. Set `dio` `connectTimeout`/`receiveTimeout` minimal 60 detik, dan tampilkan loading state yang jelas (bukan dianggap error/crash).
2. **Token expired (401)** — interceptor global di `dio_client.dart`: jika 401 di endpoint manapun (kecuali login/register), otomatis clear token + redirect ke Login.
3. **No internet connection** — bedakan `DioException` jenis `connectionError`/`connectionTimeout` (tampilkan "Tidak ada koneksi internet") vs error response dari server (tampilkan `message` dari body JSON API).
4. **Response wrapper konsisten** — hampir semua response API berbentuk `{ success, message, data }`, kadang dengan tambahan `pagination`. Buat 1 model generik `ApiResponse<T>` yang dipakai semua service agar parsing konsisten dan tidak duplikasi kode.
5. **UUID di semua ID** — `category_id`, `product_id`, `cart_item_id`, `order_id` semuanya UUID string, bukan integer. Pastikan model & routing parameter pakai `String`, bukan `int`.
6. **Pagination default** — kalau tidak dikirim, server pakai `page=1, limit=10`. Tetap kirim eksplisit dari client agar predictable.
7. **Soft delete produk** — produk yang dihapus admin tidak benar-benar hilang (`is_active=false`), tapi soal kita hanya konsumsi produk aktif lewat `GET /products` (yang sudah otomatis filter aktif), jadi aman tanpa penanganan khusus tambahan.
8. **Format tanggal** — semua `created_at`/`updated_at` dari API dalam format ISO 8601 UTC. Konversi ke local time & format Indonesia dengan `intl` (`DateFormat('dd MMM yyyy, HH:mm', 'id_ID')`), termasuk `Intl.defaultLocale` & `initializeDateFormatting` di `main.dart`.
9. **Empty state per layar** — minimal disiapkan untuk: keranjang kosong, hasil pencarian produk kosong, riwayat pesanan kosong, ulasan produk kosong, wishlist kosong (jika Opsi B).
10. **Gambar produk** — gunakan `cached_network_image` dengan `placeholder` (shimmer) dan `errorWidget` (fallback icon) karena `image_url` dari API bisa saja invalid/kosong pada sebagian data dummy.
11. **Akun uji**: Admin (`admin@admin.com` / `admin123`, sudah ada) dan Customer (`mahasiswa@test.com` / `test123456`, **harus register dulu via aplikasi/API** sebelum dipakai login) — cantumkan langkah ini di README agar dosen bisa cepat menguji.
12. **Downtime API** — jika server down saat development/demo, dokumentasikan via screenshot sesuai instruksi soal; jangan buat backend/mock sendiri sebagai pengganti permanen (dilarang soal).

---

## 8. Dependencies (`pubspec.yaml`) — Rencana

```yaml
dependencies:
  flutter:
    sdk: flutter
  dio: ^5.x                     # HTTP client
  provider: ^6.x                # atau flutter_riverpod
  shared_preferences: ^2.x      # token & preferensi (dark mode dll)
  cached_network_image: ^3.x
  intl: ^0.19.x                 # format Rupiah & tanggal
  flutter_rating_bar: ^4.x
  shimmer: ^3.x
  fl_chart: ^0.x                # chart admin dashboard
  hive: ^2.x                    # jika pilih Opsi B (wishlist)
  hive_flutter: ^1.x
  flutter_local_notifications: ^17.x   # jika pilih Opsi B (notifikasi)
  go_router: ^14.x              # (opsional) routing lebih rapi daripada Navigator manual

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^4.x
  hive_generator: ^2.x          # jika pakai Hive dengan TypeAdapter
  build_runner: ^2.x
```

---

## 9. Urutan Pengerjaan yang Disarankan

1. **Setup awal**: project skeleton, `dio_client` + `api_config`, model `ApiResponse<T>`, theme dasar, routing.
2. **Modul Auth**: register → login → simpan token → auto-login → profil (get/update) → logout. *(Test dulu pakai akun customer yang sudah register via API/Postman.)*
3. **Modul Produk**: list (tanpa filter dulu) → tambahkan search/filter/sort → pagination → detail produk → ulasan (list + tambah).
4. **Modul Keranjang**: tambah dari detail produk → halaman cart (list, +/-, hapus, kosongkan) → badge counter di nav.
5. **Modul Checkout & Pesanan**: checkout dari cart → riwayat pesanan → detail pesanan.
6. **Fitur Tambahan**: pilih Opsi A (Admin Dashboard) atau Opsi B (Wishlist/Dark Mode/Notifikasi).
7. **Polish**: loading state (shimmer) & error/empty state di semua layar, dark mode (jika belum dari opsi B), responsive check di beberapa ukuran layar.
8. **Build & dokumentasi**: `flutter build apk --release`, README, screenshot, video demo.

---

## 10. Hal yang Wajib Dicek di Swagger Sebelum Implementasi

- Struktur lengkap response `GET /cart` (field item belum sepenuhnya terlihat di contoh dokumentasi yang diberikan).
- Struktur lengkap response `GET /orders`, `GET /orders/:id` (field `items` per order, snapshot harga, dll — Swagger snippet untuk Orders tidak menampilkan contoh body lengkap pada potongan dokumentasi yang dibaca).
- Struktur response `GET /dashboard/top-products` dan `GET /dashboard/recent-orders` (untuk menentukan field yang dipakai di chart/list admin).

Gunakan tombol **"Try it out"** di `https://api-tb-f2wk.onrender.com/api-docs` dengan token admin/customer asli untuk memverifikasi field-field di atas sebelum membuat model Dart-nya, supaya tidak salah parsing.
