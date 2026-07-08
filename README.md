# E-Commerce App — Praktikum Pemrograman Mobile (UAS)

# Mahasiswa 

- Nama : Muhammad Aditia Heryadi 
- Nim : 2306012 
- Kelas : Informatika A

---

# Laporan Fitur Admin Dashboard & Manajemen Toko

Aplikasi E-Commerce ini dilengkapi dengan modul **Admin Dashboard** yang komprehensif untuk memantau statistik bisnis, mengelola siklus pesanan pelanggan, dan menganalisis produk terlaris secara *real-time*. Fitur ini dirancang dengan pendekatan **Layered / Feature-First Architecture** serta didukung oleh *State Management* **Provider (`DashboardProvider`)** dan sistem *fallback* yang tangguh.

---

## 1. Hak Akses & Navigasi (Role-Based Access Control)

Akses menuju fitur admin dibatasi sepenuhnya hanya untuk pengguna dengan hak akses administrator (`role == 'admin'` / `user.isAdmin`):
- **Entry Point Dinamis**: Pada layar Profil (`ProfileScreen`), menu **"Admin Dashboard"** akan otomatis muncul apabila pengguna yang masuk teridentifikasi sebagai administrator.
- **Routing Terpusat**: Seluruh navigasi fitur admin dikelola secara modular melalui `AppRouter`:
  - `/admin` → `AdminDashboardScreen`
  - `/admin/orders` → `AdminOrderManagementScreen`
  - `/admin/top-products` → `AdminTopProductsScreen`

---

## 2. Fitur Utama Modul Admin

### A. Statistik & Pemantauan Ringkas (`AdminDashboardScreen`)
Layar utama dashboard memberikan gambaran umum kinerja toko yang diambil langsung dari endpoint `GET /dashboard/stats`:
1. **Kartu Statistik Khusus (Stat Cards)**:
   - **Total Produk** (`totalProducts`): Jumlah seluruh katalog produk yang tersedia.
   - **Total Pesanan** (`totalOrders`): Akumulasi seluruh pesanan yang masuk.
   - **Total Pengguna** (`totalUsers`): Jumlah pelanggan terdaftar di platform.
   - **Pendapatan Toko** (`totalRevenue`): Akumulasi pendapatan toko yang secara otomatis dikonversi dan diformat ke dalam mata uang Rupiah (`Rp `) menggunakan helper `CurrencyFormatter`.
   - **Pesanan Pending** (`pendingOrders`): Indikator penting untuk menyoroti pesanan baru yang memerlukan penanganan atau pemrosesan segera oleh admin.
2. **Ringkasan Status Pesanan (`ordersByStatus`)**:
   - Menampilkan *chip* visual berwarna untuk memilah jumlah pesanan aktif berdasarkan statusnya saat ini: **Menunggu (`pending`)**, **Diproses (`processing`)**, **Dikirim (`shipped`)**, **Selesai (`delivered`)**, dan **Dibatalkan (`cancelled`)**.
3. **Pratinjau Grafik & Akses Cepat**:
   - Menampilkan pratinjau grafik produk terlaris serta tombol aksi cepat (*Quick Actions*) untuk menuju halaman detail pengelolaan pesanan maupun produk terlaris.
4. **Pull-to-Refresh**:
   - Mendukung pembaruan data serentak (*Stats*, *Top Products*, dan *Recent Orders*) hanya dengan menarik layar ke bawah (`RefreshIndicator` memanggil `loadDashboard()`).

---

### B. Manajemen & Transisi Status Pesanan (`AdminOrderManagementScreen`)
Layar khusus untuk mengelola seluruh transaksi pesanan pelanggan dari endpoint `GET /orders/admin/all`:
1. **Penyaringan Pesanan Berdasarkan Status (Filter Chips)**:
   - Admin dapat menyaring daftar pesanan secara cepat melalui *ChoiceChip* horizontal dengan opsi: **Semua**, **Menunggu**, **Diproses**, **Dikirim**, **Selesai**, dan **Dibatalkan**.
2. **Infinite Scrolling & Pagination**:
   - Daftar pesanan dimuat secara bertahap menggunakan sistem *pagination* (`page` & `limit`). Ketika admin menggulir layar mendekati bagian bawah, sistem akan otomatis memuat halaman berikutnya (`loadMoreOrders()`).
3. **Pembaruan Status Langsung (Inline Status Dropdown)**:
   - Melalui komponen khusus `OrderStatusDropdown`, admin dapat langsung memperbarui status pesanan tanpa perlu membuka halaman detail terlebih dahulu (`PUT /orders/:id/status`).
4. **Validasi Alur Status Pesanan**:
   - Sistem mematuhi aturan siklus pesanan yang logis:
     - `pending` → dapat diubah ke `processing` atau `cancelled`
     - `processing` → dapat diubah ke `shipped` atau `cancelled`
     - `shipped` → dapat diubah ke `delivered`
     - `delivered` & `cancelled` bersifat final (tidak dapat diubah kembali).
   - Setiap perubahan status memberikan umpan balik langsung kepada admin berupa konfirmasi visual melalui `SnackBar` (Sukses/Gagal).
5. **Detail Informasi Kartu Pesanan**:
   - Setiap kartu pesanan menampilkan nomor pesanan (`#orderNumber`), nama pembeli (`customerName`), tanggal dan waktu transaksi (`DateFormatter.formatFull`), total item pesanan, serta total nominal transaksi.

---

### C. Analisis Produk Terlaris & Grafik Penjualan (`AdminTopProductsScreen`)
Layar analisis mendalam mengenai performa penjualan produk yang diambil dari endpoint `GET /dashboard/top-products`:
1. **Grafik Batang Interaktif (Bar Chart via `fl_chart`)**:
   - Visualisasi tingkat penjualan produk terlaris dalam bentuk grafik batang.
   - **Interactive Touch Tooltip**: Saat batang grafik ditekan (*touched*), *tooltip* interaktif akan muncul menampilkan nama lengkap produk serta jumlah unit yang berhasil terjual.
2. **Sistem Agregasi Cerdas / Auto-Fallback (`Delivered Orders Computation`)**:
   - Jika endpoint API `/dashboard/top-products` mengembalikan data kosong atau mengalami kendala, aplikasi dilengkapi algoritma cadangan (`_computeTopProductsFromDelivered`) yang menghitung dan mengagregasi total penjualan (`totalSold`) dan total pendapatan (`totalRevenue`) secara manual dari seluruh riwayat pesanan yang berstatus selesai (`delivered`).
3. **Daftar Peringkat Produk (Ranked List)**:
   - Menampilkan klasemen produk terlaris dengan lencana/badge khusus:
     - 🥇 **Peringkat 1** (Lencana Emas)
     - 🥈 **Peringkat 2** (Lencana Perak)
     - 🥉 **Peringkat 3** (Lencana Perunggu)
     - **#4 dst.** (Lencana urutan standar)
   - Menyajikan informasi terperinci meliputi nama produk, ID produk, jumlah unit terjual (`terjual`), dan kontribusi pendapatan produk tersebut terhadap toko.

---

## 3. Struktur & Komponen UI Modular (`features/admin/`)

Kode fitur admin diorganisasikan dengan rapi di dalam direktori `lib/features/admin/`:
```text
lib/features/admin/
├── screens/
│   ├── admin_dashboard_screen.dart        # Layar utama dashboard & statistik
│   ├── admin_order_management_screen.dart # Layar pengelolaan & filter pesanan
│   └── admin_top_products_screen.dart     # Layar grafik & klasemen produk terlaris
└── widgets/
    ├── stat_card.dart                     # Widget kartu statistik metrik dashboard
    ├── top_products_chart.dart            # Widget pratinjau grafik batang produk terlaris
    └── order_status_dropdown.dart         # Widget dropdown interaktif transisi status
```

---

## 4. Keunggulan Teknis & Resilience Handling

1. **Auto-Fallback Mechanism pada Network Timeout**:
   - Mengingat server *free-tier* (misalnya Render) memiliki latensi *cold-start* atau potensi *timeout*, `DashboardProvider` dirancang dengan ketahanan tinggi:
     - Jika `GET /orders/admin/all` bermasalah saat pemuatan awal, sistem otomatis mencoba mengambil data dari `GET /dashboard/recent-orders` atau `GET /orders` (`getMyOrders`) sehingga fitur manajemen pesanan tetap fungsional.
2. **Manajemen State Komprehensif (`DashboardProvider`)**:
   - Memisahkan secara jelas *state* pemuatan (`isLoadingStats`, `isLoadingTopProducts`, `isLoadingOrders`), penanganan error dengan pesan yang informatif (`errorMessage` + `ErrorView` untuk coba lagi), serta tampilan saat data kosong (`EmptyStateView`).
3. **Sinkronisasi Data Lintas Komponen**:
   - Saat admin berhasil memperbarui status pesanan pada `AdminOrderManagementScreen`, `DashboardProvider` akan otomatis memperbarui daftar pesanan lokal sekaligus memuat ulang statistik dashboard (`loadStats()`), sehingga angka pada metrik seperti *Pesanan Pending* atau *Orders by Status* selalu presisi dan akurat.