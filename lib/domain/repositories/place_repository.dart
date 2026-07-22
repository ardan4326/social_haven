import 'dart:io';

import 'package:social_haven/domain/entities/sport_place_entity.dart';

class PlaceRatingEntity {
  final int userId;
  final String userName;
  final double rating;
  final String? review;
  final String? createdAt;

  PlaceRatingEntity({
    required this.userId,
    required this.userName,
    required this.rating,
    this.review,
    this.createdAt,
  });
}

abstract class PlaceRepository {
  Future<SportPlaceEntity> createPlace({
    required String name,
    required String sportType,
    File? image,
    List<int>? imageBytes,
    String? fileName,
    required String address,
    double? latitude,
    double? longitude,
    String? mapLink,
    int? bookingPrice,
    String? description,
  });
  Future<List<SportPlaceEntity>> getPlaces({
    String? sportType,
    double? lat,
    double? lng,
    String? search,
  });
  Future<SportPlaceEntity> getPlaceById(int placeId);
  Future<SportPlaceEntity> updatePlace({
    required int placeId,
    String? name,
    String? sportType,
    String? address,
    double? latitude,
    double? longitude,
    String? mapLink,
    int? bookingPrice,
    String? description,
    File? image,
    List<int>? imageBytes,
    String? fileName,
  });
  Future<void> deletePlace(int placeId);
  Future<void> ratePlace(int placeId, int userId, String userName, double rating, String? review);
  Future<List<PlaceRatingEntity>> getPlaceRatings(int placeId);
}
