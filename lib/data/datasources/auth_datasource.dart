import 'package:social_haven/core/constants/api_constants.dart';
import 'package:social_haven/core/network/api_client.dart';
import 'package:social_haven/data/models/user_model.dart';

class AuthDatasource {
  final ApiClient _apiClient;

  AuthDatasource(this._apiClient);

  Map<String, dynamic> _unwrapResponse(Map<String, dynamic> response) {
    if (response['status'] == 'error') {
      throw Exception(response['message'] ?? 'Server error');
    }
    if (response['success'] == false) {
      throw Exception(response['message'] ?? 'Koneksi gagal');
    }
    try {
      final data = Map<String, dynamic>.from(response['data'] as Map);
      if (data.containsKey('token')) return data;
    } catch (_) {}
    if (response.containsKey('token')) {
      return response;
    }
    throw Exception(response['message'] ?? 'Respons server tidak valid');
  }

  Future<Map<String, dynamic>> login(
    String email,
    String password,
    bool rememberMe,
  ) async {
    final response = await _apiClient.post(ApiConstants.login, body: {
      'email': email,
      'password': password,
      'remember_me': rememberMe,
    });
    return _unwrapResponse(response);
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String username,
    required String email,
    required String password,
    required String confirmPassword,
    required String whatsapp,
    required String gender,
    required String city,
    Object? photoFile,
  }) async {
    Map<String, dynamic> response;
    if (photoFile != null) {
      response = await _apiClient.postMultipart(
        ApiConstants.register,
        fields: {
          'name': name,
          'username': username,
          'email': email,
          'password': password,
          'confirm_password': confirmPassword,
          'whatsapp': whatsapp,
          'gender': gender,
          'city': city,
        },
        file: photoFile,
        fileField: 'photo',
      );
    } else {
      response = await _apiClient.post(ApiConstants.register, body: {
        'name': name,
        'username': username,
        'email': email,
        'password': password,
        'confirm_password': confirmPassword,
        'whatsapp': whatsapp,
        'gender': gender,
        'city': city,
      });
    }
    return _unwrapResponse(response);
  }

  Future<void> logout() async {
    final response = await _apiClient.post(ApiConstants.logout);
    if (response['status'] == 'error') {
      throw Exception(response['message'] ?? 'Logout failed');
    }
  }

  Future<UserModel> checkToken() async {
    final response = await _apiClient.get(ApiConstants.checkToken);
    if (response['status'] == 'error') {
      throw Exception(response['message'] ?? 'Server error');
    }
    if (response['success'] == false) {
      throw Exception(response['message'] ?? 'Koneksi gagal');
    }
    final data = response['data'] as Map<String, dynamic>?;
    if (data == null || !data.containsKey('user')) {
      throw Exception(response['message'] ?? 'Respons server tidak valid');
    }
    return UserModel.fromJson(data['user'] as Map<String, dynamic>);
  }

  Future<void> forgotPassword(String email) async {
    final response = await _apiClient.post(ApiConstants.forgotPassword, body: {'email': email});
    if (response['status'] == 'error') {
      throw Exception(response['message'] ?? 'Failed');
    }
  }

  Future<void> resetPassword(
    String email,
    String code,
    String newPassword,
    String confirmPassword,
  ) async {
    final response = await _apiClient.post(ApiConstants.resetPassword, body: {
      'email': email,
      'code': code,
      'password': newPassword,
      'confirm_password': confirmPassword,
    });
    if (response['status'] == 'error') {
      throw Exception(response['message'] ?? 'Failed');
    }
  }
}
