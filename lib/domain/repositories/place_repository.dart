import 'dart:io';

import 'package:social_haven/domain/entities/sport_place_entity.dart';

abstract class PlaceRepository {
  Future<SportPlaceEntity> createPlace({
    required String name,
    required String sportType,
    File? image,
    required String address,
    required double latitude,
    required double longitude,
    int? bookingPrice,
    String? description,
  });
  Future<List<SportPlaceEntity>> getPlaces({
    String? sportType,
    double? lat,
    double? lng,
    String? search,
  });
}
