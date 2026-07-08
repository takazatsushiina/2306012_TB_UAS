import 'package:dio/dio.dart';
import '../../core/config/api_config.dart';
import '../../core/network/dio_client.dart';
import '../../core/network/api_exception.dart';

class CartService {
  final DioClient _client = DioClient.instance;

  Future<Map<String, dynamic>> getCart() async {
    try {
      final response = await _client.get(ApiConfig.cart);
      return response.data;
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<Map<String, dynamic>> addItem({
    required String productId,
    int quantity = 1,
  }) async {
    try {
      final response = await _client.post(
        ApiConfig.cart,
        data: {
          'product_id': productId,
          'quantity': quantity,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<Map<String, dynamic>> updateItem({
    required String itemId,
    required int quantity,
  }) async {
    try {
      final response = await _client.put(
        ApiConfig.cartItem(itemId),
        data: {'quantity': quantity},
      );
      return response.data;
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<Map<String, dynamic>> deleteItem(String itemId) async {
    try {
      final response = await _client.delete(ApiConfig.cartItem(itemId));
      return response.data;
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<Map<String, dynamic>> clearCart() async {
    try {
      final response = await _client.delete(ApiConfig.cart);
      return response.data;
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}
