import '../../core/network/api_exception.dart';
import '../../core/network/api_result.dart';
import '../models/order_model.dart';
import '../models/pagination_model.dart';
import '../services/order_service.dart';

class OrderRepository {
  final OrderService _service = OrderService();

  Map<String, dynamic> _toMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    if (data is List && data.isNotEmpty) {
      final first = data.first;
      if (first is Map<String, dynamic>) return first;
      if (first is Map) return Map<String, dynamic>.from(first);
    }
    return <String, dynamic>{};
  }

  Future<ApiResult<OrderModel>> createOrder({
    required String shippingAddress,
    String? notes,
  }) async {
    try {
      final response = await _service.createOrder(
        shippingAddress: shippingAddress,
        notes: notes,
      );
      final order = OrderModel.fromJson(_toMap(response['data'] ?? response));
      return ApiResult.success(order);
    } on ApiException catch (e) {
      return ApiResult.failure(e.message, statusCode: e.statusCode);
    } catch (e) {
      return ApiResult.failure('Gagal membuat pesanan: $e');
    }
  }

  Future<ApiResult<({List<OrderModel> orders, PaginationModel? pagination})>>
      getMyOrders({int page = 1, int limit = 10}) async {
    try {
      final response =
          await _service.getMyOrders(page: page, limit: limit);
      final rawData = response['data'] ?? response;
      final dataList = rawData is List
          ? rawData
          : (rawData is Map && rawData['orders'] is List
              ? rawData['orders'] as List
              : <dynamic>[]);
      final orders =
          dataList.map((e) => OrderModel.fromJson(_toMap(e))).toList();
      final pagination = response['pagination'] != null
          ? PaginationModel.fromJson(_toMap(response['pagination']))
          : null;
      return ApiResult.success((orders: orders, pagination: pagination));
    } on ApiException catch (e) {
      return ApiResult.failure(e.message, statusCode: e.statusCode);
    } catch (e) {
      return ApiResult.failure('Gagal memuat pesanan: $e');
    }
  }

  Future<ApiResult<OrderModel>> getOrderById(String id) async {
    try {
      final response = await _service.getOrderById(id);
      final order = OrderModel.fromJson(_toMap(response['data'] ?? response));
      return ApiResult.success(order);
    } on ApiException catch (e) {
      return ApiResult.failure(e.message, statusCode: e.statusCode);
    } catch (e) {
      return ApiResult.failure('Gagal memuat detail pesanan: $e');
    }
  }

  Future<ApiResult<({List<OrderModel> orders, PaginationModel? pagination})>>
      getAllOrders({
    String? status,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final response = await _service.getAllOrders(
        status: status,
        page: page,
        limit: limit,
      );
      final rawData = response['data'] ?? response;
      final dataList = rawData is List
          ? rawData
          : (rawData is Map && rawData['orders'] is List
              ? rawData['orders'] as List
              : <dynamic>[]);
      final orders =
          dataList.map((e) => OrderModel.fromJson(_toMap(e))).toList();
      final pagination = response['pagination'] != null
          ? PaginationModel.fromJson(_toMap(response['pagination']))
          : null;
      return ApiResult.success((orders: orders, pagination: pagination));
    } on ApiException catch (e) {
      return ApiResult.failure(e.message, statusCode: e.statusCode);
    } catch (e) {
      return ApiResult.failure('Gagal memuat semua pesanan: $e');
    }
  }

  Future<ApiResult<String>> updateOrderStatus({
    required String orderId,
    required String status,
  }) async {
    try {
      final response = await _service.updateOrderStatus(
        orderId: orderId,
        status: status,
      );
      return ApiResult.success(response['message'] ?? 'Status berhasil diubah');
    } on ApiException catch (e) {
      return ApiResult.failure(e.message, statusCode: e.statusCode);
    } catch (e) {
      return ApiResult.failure('Gagal mengubah status pesanan: $e');
    }
  }
}
