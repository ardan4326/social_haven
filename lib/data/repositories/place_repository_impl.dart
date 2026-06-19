import 'package:social_haven/core/network/api_client.dart';
import 'package:social_haven/data/datasources/place_datasource.dart';
import 'package:social_haven/data/models/sport_place_model.dart';
import 'package:social_haven/domain/entities/sport_place_entity.dart';
import 'package:social_haven/domain/repositories/place_repository.dart';

class PlaceRepositoryImpl implements PlaceRepository {
  final PlaceDatasource _placeDatasource;

  PlaceRepositoryImpl({PlaceDatasource? placeDatasource})
      : _placeDatasource = placeDatasource ?? PlaceDatasource(ApiClient.instance);

  @override
  Future<SportPlaceEntity> createPlace({
    required String name,
    required String sportType,
    Object? image,
    required String address,
    required double latitude,
    required double longitude,
    int? bookingPrice,
    String? description,
  }) async {
    final model = await _placeDatasource.createPlace(
      name: name,
      sportType: sportType,
      image: image,
      address: address,
      latitude: latitude,
      longitude: longitude,
      bookingPrice: bookingPrice,
      description: description,
    );
    return _toEntity(model);
  }

  @override
  Future<List<SportPlaceEntity>> getPlaces({
    String? sportType,
    double? lat,
    double? lng,
    String? search,
  }) async {
    final models = await _placeDatasource.getPlaces(
      sportType: sportType,
      lat: lat,
      lng: lng,
      search: search,
    );
    return models.map(_toEntity).toList();
  }

  SportPlaceEntity _toEntity(SportPlaceModel model) {
    return SportPlaceEntity(
      id: model.id,
      userId: model.userId,
      name: model.name,
      sportType: model.sportType,
      image: model.image,
      address: model.address,
      latitude: model.latitude,
      longitude: model.longitude,
      bookingPrice: model.bookingPrice,
      rating: model.rating,
      description: model.description,
      createdAt: model.createdAt,
    );
  }
}
