import '../../core/network/api_exception.dart';
import '../../core/network/api_result.dart';
import '../../core/storage/token_storage.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthRepository {
  final AuthService _service = AuthService();

  Future<ApiResult<UserModel>> register({
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      final response = await _service.register(
        email: email,
        password: password,
        fullName: fullName,
      );
      final user = UserModel.fromJson(response['data']['user']);
      return ApiResult.success(user);
    } on ApiException catch (e) {
      return ApiResult.failure(e.message, statusCode: e.statusCode);
    } catch (e) {
      return ApiResult.failure('Gagal mendaftar: $e');
    }
  }

  Future<ApiResult<UserModel>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _service.login(
        email: email,
        password: password,
      );
      final data = response['data'];

      // Save tokens
      await TokenStorage.saveAccessToken(data['access_token']);
      if (data['refresh_token'] != null) {
        await TokenStorage.saveRefreshToken(data['refresh_token']);
      }

      final user = UserModel.fromJson(data['user']);
      await TokenStorage.saveUserRole(user.role);
      await TokenStorage.saveUserId(user.id);

      return ApiResult.success(user);
    } on ApiException catch (e) {
      return ApiResult.failure(e.message, statusCode: e.statusCode);
    } catch (e) {
      return ApiResult.failure('Gagal login: $e');
    }
  }

  Future<ApiResult<UserModel>> getProfile() async {
    try {
      final response = await _service.getProfile();
      final user = UserModel.fromJson(response['data']);
      // Update role in case it changed
      await TokenStorage.saveUserRole(user.role);
      await TokenStorage.saveUserId(user.id);
      return ApiResult.success(user);
    } on ApiException catch (e) {
      return ApiResult.failure(e.message, statusCode: e.statusCode);
    } catch (e) {
      return ApiResult.failure('Gagal memuat profil: $e');
    }
  }

  Future<ApiResult<UserModel>> updateProfile({
    String? fullName,
    String? phone,
    String? avatarUrl,
  }) async {
    try {
      final response = await _service.updateProfile(
        fullName: fullName,
        phone: phone,
        avatarUrl: avatarUrl,
      );
      final user = UserModel.fromJson(response['data']);
      return ApiResult.success(user);
    } on ApiException catch (e) {
      return ApiResult.failure(e.message, statusCode: e.statusCode);
    } catch (e) {
      return ApiResult.failure('Gagal memperbarui profil: $e');
    }
  }

  Future<void> logout() async {
    await _service.logout();
    await TokenStorage.clearAuth();
  }
}
