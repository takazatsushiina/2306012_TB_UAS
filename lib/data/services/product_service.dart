import 'package:dio/dio.dart';
import '../../core/config/api_config.dart';
import '../../core/network/dio_client.dart';
import '../../core/network/api_exception.dart';

class ProductService {
  final DioClient _client = DioClient.instance;

  Future<Map<String, dynamic>> getAll({
    String? search,
    String? categoryId,
    String? sort,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'limit': limit,
      };
      if (search != null && search.isNotEmpty) queryParams['search'] = search;
      if (categoryId != null && categoryId.isNotEmpty) {
        queryParams['category_id'] = categoryId;
      }
      if (sort != null && sort.isNotEmpty) queryParams['sort'] = sort;

      final response = await _client.get(
        ApiConfig.products,
        queryParameters: queryParams,
      );
      return response.data;
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<Map<String, dynamic>> getById(String id) async {
    try {
      final response = await _client.get(ApiConfig.productDetail(id));
      return response.data;
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}
