import '../../core/network/api_exception.dart';
import '../../core/network/api_result.dart';
import '../models/product_model.dart';
import '../models/pagination_model.dart';
import '../services/product_service.dart';

class ProductRepository {
  final ProductService _service = ProductService();

  Future<ApiResult<({List<ProductModel> products, PaginationModel? pagination})>>
      getAll({
    String? search,
    String? categoryId,
    String? sort,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final response = await _service.getAll(
        search: search,
        categoryId: categoryId,
        sort: sort,
        page: page,
        limit: limit,
      );

      final dataList = response['data'] as List<dynamic>? ?? [];
      final products =
          dataList.map((e) => ProductModel.fromJson(e)).toList();
      final pagination = response['pagination'] != null
          ? PaginationModel.fromJson(response['pagination'])
          : null;

      return ApiResult.success((products: products, pagination: pagination));
    } on ApiException catch (e) {
      return ApiResult.failure(e.message, statusCode: e.statusCode);
    } catch (e) {
      return ApiResult.failure('Gagal memuat produk: $e');
    }
  }

  Future<ApiResult<ProductModel>> getById(String id) async {
    try {
      final response = await _service.getById(id);
      final product = ProductModel.fromJson(response['data']);
      return ApiResult.success(product);
    } on ApiException catch (e) {
      return ApiResult.failure(e.message, statusCode: e.statusCode);
    } catch (e) {
      return ApiResult.failure('Gagal memuat detail produk: $e');
    }
  }
}
