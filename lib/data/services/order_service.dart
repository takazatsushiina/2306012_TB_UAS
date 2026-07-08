import 'package:dio/dio.dart';
import '../../core/config/api_config.dart';
import '../../core/network/dio_client.dart';
import '../../core/network/api_exception.dart';

class OrderService {
  final DioClient _client = DioClient.instance;

  Future<Map<String, dynamic>> createOrder({
    required String shippingAddress,
    String? notes,
  }) async {
    try {
      final data = <String, dynamic>{
        'shipping_address': shippingAddress,
      };
      if (notes != null && notes.isNotEmpty) data['notes'] = notes;

      final response = await _client.post(ApiConfig.orders, data: data);
      return response.data;
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<Map<String, dynamic>> getMyOrders({
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final response = await _client.get(
        ApiConfig.orders,
        queryParameters: {'page': page, 'limit': limit},
      );
      return response.data;
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<Map<String, dynamic>> getOrderById(String id) async {
    try {
      final response = await _client.get(ApiConfig.orderDetail(id));
      return response.data;
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<Map<String, dynamic>> getAllOrders({
    String? status,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'limit': limit,
      };
      if (status != null && status.isNotEmpty) queryParams['status'] = status;

      final response = await _client.get(
        ApiConfig.adminOrders,
        queryParameters: queryParams,
      );
      return response.data;
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<Map<String, dynamic>> updateOrderStatus({
    required String orderId,
    required String status,
  }) async {
    try {
      final response = await _client.put(
        ApiConfig.orderStatus(orderId),
        data: {'status': status},
      );
      return response.data;
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}
