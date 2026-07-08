import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../core/config/api_config.dart';
import '../../core/network/dio_client.dart';
import '../../core/network/api_exception.dart';

class DashboardService {
  final DioClient _client = DioClient.instance;

  Future<Map<String, dynamic>> getStats() async {
    try {
      final response = await _client.get(ApiConfig.dashboardStats);
      return response.data;
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<Map<String, dynamic>> getTopProducts({int limit = 5}) async {
    try {
      final response = await _client.get(
        ApiConfig.dashboardTopProducts,
        queryParameters: {'limit': limit},
      );
      debugPrint('[DashboardService] top-products raw: ${response.data}');
      return response.data;
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<Map<String, dynamic>> getRecentOrders({int limit = 5}) async {
    try {
      final response = await _client.get(
        ApiConfig.dashboardRecentOrders,
        queryParameters: {'limit': limit},
      );
      return response.data;
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<Map<String, dynamic>> getLowStock({int threshold = 10}) async {
    try {
      final response = await _client.get(
        ApiConfig.dashboardLowStock,
        queryParameters: {'threshold': threshold},
      );
      return response.data;
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}
