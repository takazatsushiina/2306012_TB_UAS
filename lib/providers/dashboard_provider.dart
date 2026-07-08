import 'package:flutter/material.dart';
import '../data/models/dashboard_stats_model.dart';
import '../data/models/top_product_model.dart';
import '../data/models/order_model.dart';
import '../data/models/pagination_model.dart';
import '../data/repositories/dashboard_repository.dart';
import '../data/repositories/order_repository.dart';

class DashboardProvider extends ChangeNotifier {
  final DashboardRepository _dashRepo = DashboardRepository();
  final OrderRepository _orderRepo = OrderRepository();

  // Stats
  DashboardStatsModel? _stats;
  bool _isLoadingStats = false;

  // Top Products
  List<TopProductModel> _topProducts = [];
  bool _isLoadingTopProducts = false;

  // Top Products from Delivered Orders (fallback/complement)
  List<TopProductModel> _topProductsFromDelivered = [];
  bool _isLoadingTopProductsFromDelivered = false;

  // Recent Orders
  List<OrderModel> _recentOrders = [];
  bool _isLoadingRecentOrders = false;

  // Admin All Orders
  List<OrderModel> _allOrders = [];
  PaginationModel? _ordersPagination;
  bool _isLoadingOrders = false;
  String? _filterStatus;
  int _ordersPage = 1;

  String? _errorMessage;

  DashboardStatsModel? get stats => _stats;
  bool get isLoadingStats => _isLoadingStats;
  List<TopProductModel> get topProducts => _topProducts;
  bool get isLoadingTopProducts => _isLoadingTopProducts;
  List<TopProductModel> get topProductsFromDelivered => _topProductsFromDelivered;
  bool get isLoadingTopProductsFromDelivered => _isLoadingTopProductsFromDelivered;
  List<OrderModel> get recentOrders => _recentOrders;
  bool get isLoadingRecentOrders => _isLoadingRecentOrders;
  List<OrderModel> get allOrders => _allOrders;
  bool get isLoadingOrders => _isLoadingOrders;
  bool get hasMoreOrders => _ordersPagination?.hasMore ?? false;
  String? get filterStatus => _filterStatus;
  String? get errorMessage => _errorMessage;

  Future<void> loadStats() async {
    _isLoadingStats = true;
    notifyListeners();

    final result = await _dashRepo.getStats();
    result.when(
      success: (stats) => _stats = stats,
      failure: (msg, _) => _errorMessage = msg,
    );

    _isLoadingStats = false;
    notifyListeners();
  }

  Future<void> loadTopProducts() async {
    _isLoadingTopProducts = true;
    notifyListeners();

    final result = await _dashRepo.getTopProducts(limit: 5);
    await result.when(
      success: (products) async {
        debugPrint('[TopProducts] API: ${products.length} produk');
        if (products.isNotEmpty) {
          _topProducts = products;
        } else {
          // API mengembalikan kosong — hitung manual dari pesanan delivered
          debugPrint('[TopProducts] API kosong, fallback ke delivered orders...');
          _topProducts = await _computeTopProductsFromDelivered(limit: 5);
          debugPrint('[TopProducts] Fallback: ${_topProducts.length} produk');
        }
      },
      failure: (msg, _) async {
        debugPrint('[TopProducts] GAGAL: $msg, fallback ke delivered orders...');
        _topProducts = await _computeTopProductsFromDelivered(limit: 5);
      },
    );

    _isLoadingTopProducts = false;
    notifyListeners();
  }

  /// Helper: hitung top produk dari pesanan delivered
  Future<List<TopProductModel>> _computeTopProductsFromDelivered({int limit = 5}) async {
    final Map<String, Map<String, dynamic>> productMap = {};

    final result = await _orderRepo.getAllOrders(status: 'delivered', page: 1, limit: 100);
    await result.when(
      success: (data) async {
        for (final order in data.orders) {
          for (final item in order.items) {
            final id = item.productId ?? item.productName ?? 'unknown';
            if (productMap.containsKey(id)) {
              productMap[id]!['totalSold'] = (productMap[id]!['totalSold'] as int) + item.quantity;
              productMap[id]!['totalRevenue'] = (productMap[id]!['totalRevenue'] as double) + (item.subtotal ?? 0);
            } else {
              productMap[id] = {
                'productId': item.productId,
                'name': item.productName ?? 'Produk',
                'imageUrl': item.productImageUrl,
                'totalSold': item.quantity,
                'totalRevenue': item.subtotal ?? 0.0,
              };
            }
          }
        }
      },
      failure: (_, __) async {},
    );

    // Fallback kedua: getRecentOrders
    if (productMap.isEmpty) {
      final fallback = await _dashRepo.getRecentOrders(limit: 50);
      fallback.when(
        success: (orders) {
          for (final order in orders.where((o) => o.status.toLowerCase() == 'delivered')) {
            for (final item in order.items) {
              final id = item.productId ?? item.productName ?? 'unknown';
              if (productMap.containsKey(id)) {
                productMap[id]!['totalSold'] = (productMap[id]!['totalSold'] as int) + item.quantity;
                productMap[id]!['totalRevenue'] = (productMap[id]!['totalRevenue'] as double) + (item.subtotal ?? 0);
              } else {
                productMap[id] = {
                  'productId': item.productId,
                  'name': item.productName ?? 'Produk',
                  'imageUrl': item.productImageUrl,
                  'totalSold': item.quantity,
                  'totalRevenue': item.subtotal ?? 0.0,
                };
              }
            }
          }
        },
        failure: (_, __) {},
      );
    }

    final sorted = productMap.values.toList()
      ..sort((a, b) => (b['totalSold'] as int).compareTo(a['totalSold'] as int));

    return sorted.take(limit).map((e) => TopProductModel(
      productId: e['productId']?.toString(),
      name: e['name'] as String,
      imageUrl: e['imageUrl']?.toString(),
      totalSold: e['totalSold'] as int,
      totalRevenue: (e['totalRevenue'] as double?) ?? 0,
    )).toList();
  }

  /// Hitung produk terlaris dari pesanan yang sudah selesai (delivered).
  /// Mengambil semua pesanan berstatus delivered lalu mengagregat qty per produk.
  Future<void> loadTopProductsFromDelivered() async {
    _isLoadingTopProductsFromDelivered = true;
    notifyListeners();

    // Ambil semua pesanan delivered — coba page 1-3 agar dapat data cukup
    final Map<String, Map<String, dynamic>> productMap = {};

    for (int page = 1; page <= 3; page++) {
      final result = await _orderRepo.getAllOrders(
        status: 'delivered',
        page: page,
        limit: 50,
      );
      bool hasData = false;
      await result.when(
        success: (data) async {
          for (final order in data.orders) {
            for (final item in order.items) {
              final id = item.productId ?? item.productName ?? 'unknown';
              if (productMap.containsKey(id)) {
                productMap[id]!['totalSold'] =
                    (productMap[id]!['totalSold'] as int) + item.quantity;
                productMap[id]!['totalRevenue'] =
                    (productMap[id]!['totalRevenue'] as double) +
                        (item.subtotal ?? 0);
              } else {
                productMap[id] = {
                  'productId': item.productId,
                  'name': item.productName ?? 'Produk',
                  'imageUrl': item.productImageUrl,
                  'totalSold': item.quantity,
                  'totalRevenue': item.subtotal ?? 0.0,
                };
              }
            }
          }
          hasData = data.orders.isNotEmpty;
        },
        failure: (_, __) async {},
      );
      if (!hasData) break;
    }

    // Fallback: jika getAllOrders gagal, coba getRecentOrders
    if (productMap.isEmpty) {
      final fallback = await _dashRepo.getRecentOrders(limit: 50);
      fallback.when(
        success: (orders) {
          for (final order in orders.where((o) => o.status.toLowerCase() == 'delivered')) {
            for (final item in order.items) {
              final id = item.productId ?? item.productName ?? 'unknown';
              if (productMap.containsKey(id)) {
                productMap[id]!['totalSold'] =
                    (productMap[id]!['totalSold'] as int) + item.quantity;
                productMap[id]!['totalRevenue'] =
                    (productMap[id]!['totalRevenue'] as double) +
                        (item.subtotal ?? 0);
              } else {
                productMap[id] = {
                  'productId': item.productId,
                  'name': item.productName ?? 'Produk',
                  'imageUrl': item.productImageUrl,
                  'totalSold': item.quantity,
                  'totalRevenue': item.subtotal ?? 0.0,
                };
              }
            }
          }
        },
        failure: (_, __) {},
      );
    }

    // Sort descending by totalSold
    final sorted = productMap.values.toList()
      ..sort((a, b) => (b['totalSold'] as int).compareTo(a['totalSold'] as int));

    _topProductsFromDelivered = sorted.map((e) => TopProductModel(
      productId: e['productId']?.toString(),
      name: e['name'] as String,
      imageUrl: e['imageUrl']?.toString(),
      totalSold: e['totalSold'] as int,
      totalRevenue: (e['totalRevenue'] as double?) ?? 0,
    )).toList();

    _isLoadingTopProductsFromDelivered = false;
    notifyListeners();
  }

  Future<void> loadRecentOrders() async {
    _isLoadingRecentOrders = true;
    notifyListeners();

    final result = await _dashRepo.getRecentOrders(limit: 5);
    result.when(
      success: (orders) => _recentOrders = orders,
      failure: (msg, _) => _errorMessage = msg,
    );

    _isLoadingRecentOrders = false;
    notifyListeners();
  }

  Future<void> loadDashboard() async {
    await Future.wait([
      loadStats(),
      loadTopProducts(),
      loadRecentOrders(),
    ]);
  }

  Future<void> loadAllOrders({bool refresh = false}) async {
    if (refresh) {
      _ordersPage = 1;
      _allOrders = [];
    }

    _isLoadingOrders = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _orderRepo.getAllOrders(
      status: _filterStatus,
      page: _ordersPage,
      limit: 10,
    );

    await result.when(
      success: (data) async {
        if (_ordersPage == 1) {
          _allOrders = data.orders;
        } else {
          _allOrders.addAll(data.orders);
        }
        _ordersPagination = data.pagination;
      },
      failure: (msg, _) async {
        _errorMessage = msg;

        // Fallback otomatis: Jika endpoint backend /orders/admin/all bermasalah di server Render
        // (misal: server cold-start atau timeout), ambil data pesanan melalui getRecentOrders
        // agar fitur kelola pesanan tetap berfungsi.
        if (_ordersPage == 1) {
          final fallbackResult = await _dashRepo.getRecentOrders(limit: 50);
          await fallbackResult.when(
            success: (orders) async {
              var filtered = orders;
              if (_filterStatus != null && _filterStatus!.isNotEmpty) {
                filtered = filtered
                    .where((o) =>
                        o.status.toLowerCase() == _filterStatus!.toLowerCase())
                    .toList();
              }
              _allOrders = filtered;
              _errorMessage = null;
            },
            failure: (_, __) async {
              final myOrdersResult =
                  await _orderRepo.getMyOrders(page: 1, limit: 50);
              await myOrdersResult.when(
                success: (data) async {
                  var filtered = data.orders;
                  if (_filterStatus != null && _filterStatus!.isNotEmpty) {
                    filtered = filtered
                        .where((o) =>
                            o.status.toLowerCase() ==
                            _filterStatus!.toLowerCase())
                        .toList();
                  }
                  _allOrders = filtered;
                  _errorMessage = null;
                },
                failure: (m, _) async {},
              );
            },
          );
        }
      },
    );

    _isLoadingOrders = false;
    notifyListeners();
  }

  void setOrderFilter(String? status) {
    _filterStatus = status;
    loadAllOrders(refresh: true);
  }

  Future<void> loadMoreOrders() async {
    if (!hasMoreOrders || _isLoadingOrders) return;
    _ordersPage++;
    await loadAllOrders();
  }

  Future<bool> updateOrderStatus(String orderId, String status) async {
    final result = await _orderRepo.updateOrderStatus(
      orderId: orderId,
      status: status,
    );

    return result.when(
      success: (_) {
        // Update local order
        final idx = _allOrders.indexWhere((o) => o.id == orderId);
        if (idx != -1) {
          loadAllOrders(refresh: true);
        }
        loadStats(); // refresh stats too
        return true;
      },
      failure: (msg, _) {
        _errorMessage = msg;
        notifyListeners();
        return false;
      },
    );
  }
}
