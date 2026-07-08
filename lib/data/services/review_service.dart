import 'package:dio/dio.dart';
import '../../core/config/api_config.dart';
import '../../core/network/dio_client.dart';
import '../../core/network/api_exception.dart';

class ReviewService {
  final DioClient _client = DioClient.instance;

  Future<Map<String, dynamic>> getByProduct(
    String productId, {
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final response = await _client.get(
        ApiConfig.reviewsByProduct(productId),
        queryParameters: {'page': page, 'limit': limit},
      );
      return response.data;
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<Map<String, dynamic>> create({
    required String productId,
    required int rating,
    String? comment,
  }) async {
    try {
      final data = <String, dynamic>{'rating': rating};
      if (comment != null && comment.isNotEmpty) data['comment'] = comment;

      final response = await _client.post(
        ApiConfig.reviewsByProduct(productId),
        data: data,
      );
      return response.data;
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<Map<String, dynamic>> delete(String id) async {
    try {
      final response = await _client.delete(ApiConfig.deleteReview(id));
      return response.data;
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}
