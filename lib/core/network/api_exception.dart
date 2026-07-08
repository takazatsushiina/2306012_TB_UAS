class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic data;

  ApiException({
    required this.message,
    this.statusCode,
    this.data,
  });

  factory ApiException.fromDioError(dynamic error) {
    String message = 'Terjadi kesalahan. Silakan coba lagi.';
    int? statusCode;
    dynamic data;

    try {
      if (error.response != null) {
        statusCode = error.response?.statusCode;
        data = error.response?.data;

        if (error.response?.data is Map<String, dynamic>) {
          message = error.response?.data['message'] ?? message;
        }
      } else {
        final type = error.type.toString();
        if (type.contains('connectionTimeout') ||
            type.contains('receiveTimeout') ||
            type.contains('sendTimeout')) {
          message =
              'Koneksi timeout. Server mungkin sedang cold start, coba lagi dalam beberapa detik.';
        } else if (type.contains('connectionError')) {
          message =
              'Tidak ada koneksi internet. Periksa koneksi Anda dan coba lagi.';
        } else if (type.contains('cancel')) {
          message = 'Permintaan dibatalkan.';
        } else {
          message = 'Tidak dapat terhubung ke server. Coba lagi nanti.';
        }
      }
    } catch (_) {
      // Keep default message
    }

    return ApiException(
      message: message,
      statusCode: statusCode,
      data: data,
    );
  }

  @override
  String toString() => 'ApiException($statusCode): $message';
}
