import '../../core/network/api_exception.dart';
import '../../core/network/api_result.dart';
import '../models/cart_model.dart';
import '../services/cart_service.dart';

class CartRepository {
  final CartService _service = CartService();

  Future<ApiResult<CartModel>> getCart() async {
    try {
      final response = await _service.getCart();
      final cart = CartModel.fromJson(response['data']);
      return ApiResult.success(cart);
    } on ApiException catch (e) {
      return ApiResult.failure(e.message, statusCode: e.statusCode);
    } catch (e) {
      return ApiResult.failure('Gagal memuat keranjang: $e');
    }
  }

  Future<ApiResult<String>> addItem({
    required String productId,
    int quantity = 1,
  }) async {
    try {
      final response = await _service.addItem(
        productId: productId,
        quantity: quantity,
      );
      return ApiResult.success(response['message'] ?? 'Berhasil ditambahkan');
    } on ApiException catch (e) {
      return ApiResult.failure(e.message, statusCode: e.statusCode);
    } catch (e) {
      return ApiResult.failure('Gagal menambahkan ke keranjang: $e');
    }
  }

  Future<ApiResult<String>> updateItem({
    required String itemId,
    required int quantity,
  }) async {
    try {
      final response = await _service.updateItem(
        itemId: itemId,
        quantity: quantity,
      );
      return ApiResult.success(response['message'] ?? 'Berhasil diupdate');
    } on ApiException catch (e) {
      return ApiResult.failure(e.message, statusCode: e.statusCode);
    } catch (e) {
      return ApiResult.failure('Gagal mengubah quantity: $e');
    }
  }

  Future<ApiResult<String>> deleteItem(String itemId) async {
    try {
      final response = await _service.deleteItem(itemId);
      return ApiResult.success(response['message'] ?? 'Berhasil dihapus');
    } on ApiException catch (e) {
      return ApiResult.failure(e.message, statusCode: e.statusCode);
    } catch (e) {
      return ApiResult.failure('Gagal menghapus item: $e');
    }
  }

  Future<ApiResult<String>> clearCart() async {
    try {
      final response = await _service.clearCart();
      return ApiResult.success(
          response['message'] ?? 'Keranjang dikosongkan');
    } on ApiException catch (e) {
      return ApiResult.failure(e.message, statusCode: e.statusCode);
    } catch (e) {
      return ApiResult.failure('Gagal mengosongkan keranjang: $e');
    }
  }
}
