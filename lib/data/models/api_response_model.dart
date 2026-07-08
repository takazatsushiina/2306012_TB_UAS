import 'pagination_model.dart';

class ApiResponseModel<T> {
  final bool success;
  final String message;
  final T? data;
  final PaginationModel? pagination;

  ApiResponseModel({
    required this.success,
    required this.message,
    this.data,
    this.pagination,
  });

  factory ApiResponseModel.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic)? fromJsonT,
  ) {
    return ApiResponseModel<T>(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null && fromJsonT != null
          ? fromJsonT(json['data'])
          : json['data'] as T?,
      pagination: json['pagination'] != null
          ? PaginationModel.fromJson(json['pagination'])
          : null,
    );
  }
}
