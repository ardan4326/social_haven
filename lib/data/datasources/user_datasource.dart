import 'package:social_haven/core/constants/api_constants.dart';
import 'package:social_haven/core/network/api_client.dart';
import 'package:social_haven/data/models/user_model.dart';

class UserDatasource {
  final ApiClient _apiClient;

  UserDatasource(this._apiClient);

  Future<UserModel> getProfile({int? userId}) async {
    final queryParams = <String, String>{};
    if (userId != null) queryParams['user_id'] = userId.toString();
    final response = await _apiClient.get(
      ApiConstants.profile,
      queryParams: queryParams.isNotEmpty ? queryParams : null,
    );
    if (response['status'] == 'error') {
      throw Exception(response['message'] ?? 'Gagal memuat profil');
    }
    if (response['success'] == false) {
      throw Exception(response['message'] ?? 'Koneksi gagal');
    }
    final data = response['data'];
    if (data is Map<String, dynamic>) {
      return UserModel.fromJson(data);
    }
    return UserModel.fromJson(response);
  }

  Future<UserModel> updateProfile({
    String? name,
    String? username,
    String? whatsapp,
    String? gender,
    String? city,
    String? favoriteSport,
    Object? photoFile,
  }) async {
    // Prepare fields
    final fields = <String, String>{};
    if (name != null) fields['name'] = name;
    if (username != null) fields['username'] = username;
    if (whatsapp != null) fields['whatsapp'] = whatsapp;
    if (gender != null) fields['gender'] = gender;
    if (city != null) fields['city'] = city;
    if (favoriteSport != null) fields['favorite_sport'] = favoriteSport;

    Map<String, dynamic> response;
    if (photoFile != null) {
      response = await _apiClient.postMultipart(
        ApiConstants.profile,
        fields: fields.isNotEmpty ? fields : null,
        file: photoFile,
        fileField: 'photo',
      );
    } else {
      response = await _apiClient.post(ApiConstants.profile, body: fields.isNotEmpty ? fields : null);
    }

    // Normalize response to a Map<String,dynamic> that contains user data.
    dynamic payload = response;
    if (response.containsKey('data')) payload = response['data'];

    // If payload is a list, try to take first element
    if (payload is List && payload.isNotEmpty) {
      payload = payload[0];
    }

    if (payload is Map) {
      // Common server shapes: { user: {...} } or { profile: {...} } or direct user map
      Map<String, dynamic> userMap;
      if (payload.containsKey('user') && payload['user'] is Map) {
        userMap = Map<String, dynamic>.from(payload['user'] as Map);
      } else if (payload.containsKey('profile') && payload['profile'] is Map) {
        userMap = Map<String, dynamic>.from(payload['profile'] as Map);
      } else if (payload.containsKey('data') && payload['data'] is Map) {
        userMap = Map<String, dynamic>.from(payload['data'] as Map);
      } else {
        userMap = Map<String, dynamic>.from(payload);
      }
      return UserModel.fromJson(userMap);
    }

    // Include raw response in the exception to help debugging the server payload
    String dump;
    try {
      dump = response.toString();
    } catch (_) {
      dump = 'unprintable response';
    }
    throw Exception('Respons server tidak berisi data user yang valid: $dump');
  }

  Future<List<UserModel>> searchUsers(String query) async {
    final response = await _apiClient.get(
      ApiConstants.searchUsers,
      queryParams: {'q': query},
    );
    final data = (response['data'] ?? response['users'] ?? response) as List<dynamic>? ?? [];
    return data.map((e) => UserModel.fromJson(e)).toList();
  }

  Future<List<UserModel>> getNearbyUsers({
    required double lat,
    required double lng,
    double radius = 50,
    String? sportType,
    int limit = 20,
  }) async {
    final params = <String, String>{
      'lat': lat.toString(),
      'lng': lng.toString(),
      'radius': radius.toString(),
      'limit': limit.toString(),
    };
    if (sportType != null) params['sport_type'] = sportType;
    final response = await _apiClient.get(
      ApiConstants.nearbyUsers,
      queryParams: params,
    );
    final data = (response['data'] ?? response['users'] ?? []) as List<dynamic>? ?? [];
    return data.map((e) => UserModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> updateLocation({
    required double latitude,
    required double longitude,
  }) async {
    await _apiClient.post(
      ApiConstants.updateLocation,
      body: {
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
      },
    );
  }
}
