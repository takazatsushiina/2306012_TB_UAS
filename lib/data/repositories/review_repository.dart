import '../../core/network/api_exception.dart';
import '../../core/network/api_result.dart';
import '../models/review_model.dart';
import '../models/pagination_model.dart';
import '../services/review_service.dart';

class ReviewRepository {
  final ReviewService _service = ReviewService();

  Future<ApiResult<({List<ReviewModel> reviews, PaginationModel? pagination})>>
      getByProduct(String productId, {int page = 1, int limit = 10}) async {
    try {
      final response =
          await _service.getByProduct(productId, page: page, limit: limit);
      final dataList = response['data'] as List<dynamic>? ?? [];
      final reviews =
          dataList.map((e) => ReviewModel.fromJson(e)).toList();
      final pagination = response['pagination'] != null
          ? PaginationModel.fromJson(response['pagination'])
          : null;
      return ApiResult.success((reviews: reviews, pagination: pagination));
    } on ApiException catch (e) {
      return ApiResult.failure(e.message, statusCode: e.statusCode);
    } catch (e) {
      return ApiResult.failure('Gagal memuat ulasan: $e');
    }
  }

  Future<ApiResult<String>> create({
    required String productId,
    required int rating,
    String? comment,
  }) async {
    try {
      final response = await _service.create(
        productId: productId,
        rating: rating,
        comment: comment,
      );
      return ApiResult.success(response['message'] ?? 'Ulasan berhasil ditambahkan');
    } on ApiException catch (e) {
      // 409 = already reviewed
      if (e.statusCode == 409) {
        return ApiResult.failure(
          'Anda sudah memberi ulasan untuk produk ini',
          statusCode: 409,
        );
      }
      return ApiResult.failure(e.message, statusCode: e.statusCode);
    } catch (e) {
      return ApiResult.failure('Gagal menambahkan ulasan: $e');
    }
  }

  Future<ApiResult<String>> delete(String id) async {
    try {
      final response = await _service.delete(id);
      return ApiResult.success(response['message'] ?? 'Ulasan berhasil dihapus');
    } on ApiException catch (e) {
      return ApiResult.failure(e.message, statusCode: e.statusCode);
    } catch (e) {
      return ApiResult.failure('Gagal menghapus ulasan: $e');
    }
  }
}
