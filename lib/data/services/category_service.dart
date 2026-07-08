import 'package:dio/dio.dart';
import '../../core/config/api_config.dart';
import '../../core/network/dio_client.dart';
import '../../core/network/api_exception.dart';

class CategoryService {
  final DioClient _client = DioClient.instance;

  Future<Map<String, dynamic>> getAll() async {
    try {
      final response = await _client.get(ApiConfig.categories);
      return response.data;
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}
