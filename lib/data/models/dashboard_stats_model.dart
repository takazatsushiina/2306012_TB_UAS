class DashboardStatsModel {
  final int totalProducts;
  final int totalOrders;
  final int totalUsers;
  final double totalRevenue;
  final Map<String, int> ordersByStatus;

  DashboardStatsModel({
    required this.totalProducts,
    required this.totalOrders,
    required this.totalUsers,
    required this.totalRevenue,
    required this.ordersByStatus,
  });

  factory DashboardStatsModel.fromJson(Map<String, dynamic> json) {
    final statusMap = <String, int>{};
    if (json['orders_by_status'] is Map) {
      (json['orders_by_status'] as Map).forEach((key, value) {
        statusMap[key.toString()] = value is int ? value : 0;
      });
    }

    return DashboardStatsModel(
      totalProducts: json['total_products'] ?? 0,
      totalOrders: json['total_orders'] ?? 0,
      totalUsers: json['total_users'] ?? 0,
      totalRevenue: json['total_revenue'] != null
          ? (json['total_revenue'] as num).toDouble()
          : 0,
      ordersByStatus: statusMap,
    );
  }

  /// Jumlah pesanan dengan status pending
  int get pendingOrders => ordersByStatus['pending'] ?? 0;
}
