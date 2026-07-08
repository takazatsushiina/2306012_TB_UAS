import '../../core/network/api_exception.dart';
import '../../core/network/api_result.dart';
import '../models/dashboard_stats_model.dart';
import '../models/top_product_model.dart';
import '../models/order_model.dart';
import '../services/dashboard_service.dart';

class DashboardRepository {
  final DashboardService _service = DashboardService();

  Future<ApiResult<DashboardStatsModel>> getStats() async {
    try {
      final response = await _service.getStats();
      final stats = DashboardStatsModel.fromJson(response['data']);
      return ApiResult.success(stats);
    } on ApiException catch (e) {
      return ApiResult.failure(e.message, statusCode: e.statusCode);
    } catch (e) {
      return ApiResult.failure('Gagal memuat statistik: $e');
    }
  }

  Future<ApiResult<List<TopProductModel>>> getTopProducts(
      {int limit = 5}) async {
    try {
      final response = await _service.getTopProducts(limit: limit);

      // Coba berbagai kemungkinan format respons API
      List<dynamic> dataList = [];
      if (response['data'] is List) {
        dataList = response['data'] as List<dynamic>;
      } else if (response['products'] is List) {
        dataList = response['products'] as List<dynamic>;
      } else if (response['top_products'] is List) {
        dataList = response['top_products'] as List<dynamic>;
      } else if (response['data'] is Map && response['data']['products'] is List) {
        dataList = response['data']['products'] as List<dynamic>;
      } else if (response.values.first is List) {
        // Fallback: ambil value pertama yang berupa List
        dataList = response.values.first as List<dynamic>;
      }

      final products =
          dataList.map((e) => TopProductModel.fromJson(e as Map<String, dynamic>)).toList();
      return ApiResult.success(products);
    } on ApiException catch (e) {
      return ApiResult.failure(e.message, statusCode: e.statusCode);
    } catch (e) {
      return ApiResult.failure('Gagal memuat produk terlaris: $e');
    }
  }

  Future<ApiResult<List<OrderModel>>> getRecentOrders({int limit = 5}) async {
    try {
      final response = await _service.getRecentOrders(limit: limit);
      final dataList = response['data'] as List<dynamic>? ?? [];
      final orders =
          dataList.map((e) => OrderModel.fromJson(e)).toList();
      return ApiResult.success(orders);
    } on ApiException catch (e) {
      return ApiResult.failure(e.message, statusCode: e.statusCode);
    } catch (e) {
      return ApiResult.failure('Gagal memuat pesanan terbaru: $e');
    }
  }
}
