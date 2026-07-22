// ignore_for_file: use_null_aware_elements

import 'package:social_haven/core/constants/api_constants.dart';
import 'package:social_haven/core/network/api_client.dart';
import 'package:social_haven/data/models/partner_post_model.dart';

class PartnerDatasource {
  final ApiClient _apiClient;

  PartnerDatasource(this._apiClient);

  Future<PartnerPostModel> createPartnerPost({
    required String sportType,
    required String location,
    required double latitude,
    required double longitude,
    required String date,
    required String time,
    String? description,
  }) async {
    final response = await _apiClient.post(ApiConstants.partnerCreate, body: {
      'sport_type': sportType,
      'location': location,
      'latitude': latitude,
      'longitude': longitude,
      'post_date': date,
      'post_time': time,
      if (description != null) 'description': description,
    });
    return PartnerPostModel.fromJson(response);
  }

  Future<List<PartnerPostModel>> getPartnerPosts({
    String? sportType,
    int? page,
    int? limit,
  }) async {
    final queryParams = <String, String>{};
    if (sportType != null) queryParams['sport_type'] = sportType;
    if (page != null) queryParams['page'] = page.toString();
    if (limit != null) queryParams['limit'] = limit.toString();

    final response = await _apiClient.get(
      ApiConstants.partnerList,
      queryParams: queryParams.isNotEmpty ? queryParams : null,
    );
    final data = response['data'];
    final List<dynamic> posts = data is Map ? data['posts'] ?? [] : [];
    return posts.map((e) => PartnerPostModel.fromJson(e)).toList();
  }
}
