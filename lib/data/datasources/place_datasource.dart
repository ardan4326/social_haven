// ignore_for_file: use_null_aware_elements

import 'package:social_haven/core/constants/api_constants.dart';
import 'package:social_haven/core/network/api_client.dart';
import 'package:social_haven/data/models/sport_place_model.dart';

class PlaceDatasource {
  final ApiClient _apiClient;

  PlaceDatasource(this._apiClient);

  Future<SportPlaceModel> createPlace({
    required String name,
    required String sportType,
    Object? image,
    required String address,
    required double latitude,
    required double longitude,
    int? bookingPrice,
    String? description,
  }) async {
    if (image != null) {
      final response = await _apiClient.postMultipart(ApiConstants.placesCreate, fields: {
        'name': name,
        'sport_type': sportType,
        'address': address,
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
        if (bookingPrice != null) 'booking_price': bookingPrice.toString(),
        if (description != null) 'description': description,
      }, file: image, fileField: 'image');
      return SportPlaceModel.fromJson(response);
    }

    final response = await _apiClient.post(ApiConstants.placesCreate, body: {
      'name': name,
      'sport_type': sportType,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      if (bookingPrice != null) 'booking_price': bookingPrice,
      if (description != null) 'description': description,
    });
    return SportPlaceModel.fromJson(response);
  }

  Future<List<SportPlaceModel>> getPlaces({
    String? sportType,
    double? lat,
    double? lng,
    String? search,
  }) async {
    final queryParams = <String, String>{};
    if (sportType != null) queryParams['sport_type'] = sportType;
    if (lat != null) queryParams['lat'] = lat.toString();
    if (lng != null) queryParams['lng'] = lng.toString();
    if (search != null) queryParams['search'] = search;

    final response = await _apiClient.get(
      ApiConstants.placesList,
      queryParams: queryParams.isNotEmpty ? queryParams : null,
    );
    final data = response['data'];
    if (data is List) {
      return data.map((e) => SportPlaceModel.fromJson(e as Map<String, dynamic>)).toList();
    }
    return [];
  }
}
