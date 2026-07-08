/// Konfigurasi koneksi ke REST API E-Commerce.
/// Base URL: https://api-tb-f2wk.onrender.com/api
/// Swagger: https://api-tb-f2wk.onrender.com/api-docs
///
/// Menggantikan pola Supabase (SupabaseConfig + Tables).
/// Semua endpoint dipusatkan di sini agar tidak ada typo di banyak tempat.
class ApiConfig {
  ApiConfig._();

  // ─── Konfigurasi Server ────────────────────────────────────────────────────

  static const String baseUrl = 'https://api-tb-f2wk.onrender.com/api';

  /// Akun uji — Admin (sudah ada di server):
  ///   email   : admin@admin.com
  ///   password: admin123
  ///
  /// Akun uji — Customer (harus register dulu via aplikasi):
  ///   email   : mahasiswa@test.com
  ///   password: test123456

  // Timeouts (Render free-tier cold start ~30-50 detik)
  static const Duration connectTimeout = Duration(seconds: 60);
  static const Duration receiveTimeout = Duration(seconds: 60);

  // ─── Endpoint: Auth ────────────────────────────────────────────────────────
  // Menggantikan Tables.profiles + Tables.roles dari Supabase

  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String logout = '/auth/logout';
  static const String profile = '/auth/profile';

  // ─── Endpoint: Categories ──────────────────────────────────────────────────
  // Menggantikan Tables.categories dari Supabase

  static const String categories = '/categories';

  // ─── Endpoint: Products ────────────────────────────────────────────────────
  // Menggantikan Tables.products dari Supabase
  // Query params: search, category_id, sort (price_asc|price_desc|newest), page, limit

  static const String products = '/products';
  static String productDetail(String id) => '/products/$id';

  // ─── Endpoint: Reviews ─────────────────────────────────────────────────────
  // Menggantikan Tables.reviews dari Supabase

  static String reviewsByProduct(String productId) =>
      '/reviews/product/$productId';
  static String deleteReview(String id) => '/reviews/$id';

  // ─── Endpoint: Cart ────────────────────────────────────────────────────────
  // Menggantikan Tables.carts + Tables.cartItems dari Supabase
  // GET /cart          → daftar item keranjang
  // POST /cart         → tambah item { product_id, quantity }
  // PUT /cart/:id      → ubah quantity
  // DELETE /cart/:id   → hapus satu item
  // DELETE /cart       → kosongkan seluruh keranjang

  static const String cart = '/cart';
  static String cartItem(String id) => '/cart/$id';

  // ─── Endpoint: Orders ──────────────────────────────────────────────────────
  // Menggantikan Tables.orders + Tables.orderItems dari Supabase
  // Checkout: POST /orders { shipping_address, notes? }
  // Status valid: pending → processing|cancelled
  //               processing → shipped|cancelled
  //               shipped → delivered

  static const String orders = '/orders';
  static String orderDetail(String id) => '/orders/$id';
  static String orderStatus(String id) => '/orders/$id/status';
  static const String adminOrders = '/orders/admin/all';

  // ─── Endpoint: Dashboard (Admin) ───────────────────────────────────────────
  // Tidak ada padanan langsung di Supabase (ini endpoint khusus backend Express)

  static const String dashboardStats = '/dashboard/stats';
  static const String dashboardTopProducts = '/dashboard/top-products';
  static const String dashboardRecentOrders = '/dashboard/recent-orders';
  static const String dashboardLowStock = '/dashboard/low-stock';
}
