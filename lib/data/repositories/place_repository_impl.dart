import 'dart:io';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:social_haven/core/utils/image_helper.dart';
import 'package:social_haven/data/datasources/firebase/firebase_firestore_datasource.dart';
import 'package:social_haven/data/models/sport_place_model.dart';
import 'package:social_haven/domain/entities/sport_place_entity.dart';
import 'package:social_haven/domain/repositories/place_repository.dart';

class PlaceRepositoryImpl implements PlaceRepository {
  final FirebaseFirestoreDatasource _firestoreDatasource;

  PlaceRepositoryImpl({
    FirebaseFirestoreDatasource? firestoreDatasource,
  }) : _firestoreDatasource =
            firestoreDatasource ?? FirebaseFirestoreDatasource();

  @override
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
  }) async {
    final currentUser = FirebaseAuth.instance.currentUser!;
    final user = await _firestoreDatasource.getUser(currentUser.uid);

    String? imageData;
    if (image != null) {
      imageData = ImageHelper.fileToBase64(image);
    } else if (imageBytes != null && fileName != null) {
      imageData = ImageHelper.bytesToBase64(
          Uint8List.fromList(imageBytes), fileName);
    }

    final model = await _firestoreDatasource.createPlace(
      userId: user.id,
      name: name,
      sportType: sportType,
      image: imageData,
      address: address,
      latitude: latitude,
      longitude: longitude,
      mapLink: mapLink,
      bookingPrice: bookingPrice,
      description: description,
    );

    if (imageData != null) {
      await FirebaseFirestore.instance
          .collection('sport_places')
          .doc(model.id.toString())
          .update({'image': imageData});
      return _toEntity(model.copyWith(image: imageData));
    }

    return _toEntity(model);
  }

  @override
  Future<List<SportPlaceEntity>> getPlaces({
    String? sportType,
    double? lat,
    double? lng,
    String? search,
  }) async {
    final models = await _firestoreDatasource.getPlaces(
      sportType: sportType,
      lat: lat,
      lng: lng,
      search: search,
    );
    return models.map(_toEntity).toList();
  }

  @override
  Future<SportPlaceEntity> getPlaceById(int placeId) async {
    final model = await _firestoreDatasource.getPlaceById(placeId);
    return _toEntity(model);
  }

  @override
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
  }) async {
    final currentUser = FirebaseAuth.instance.currentUser!;
    final user = await _firestoreDatasource.getUser(currentUser.uid);

    final place = await _firestoreDatasource.getPlaceById(placeId);
    if (place.userId != user.id) {
      throw Exception('Hanya pemilik yang dapat mengedit tempat ini');
    }

    String? imageData;
    if (image != null) {
      imageData = ImageHelper.fileToBase64(image);
    } else if (imageBytes != null && fileName != null) {
      imageData = ImageHelper.bytesToBase64(Uint8List.fromList(imageBytes), fileName);
    }

    final data = <String, dynamic>{};
    if (name != null) data['name'] = name;
    if (sportType != null) data['sport_type'] = sportType;
    if (address != null) data['address'] = address;
    if (latitude != null) data['latitude'] = latitude;
    if (longitude != null) data['longitude'] = longitude;
    if (mapLink != null) data['map_link'] = mapLink;
    if (bookingPrice != null) data['booking_price'] = bookingPrice;
    if (description != null) data['description'] = description;
    if (imageData != null) data['image'] = imageData;

    if (data.isNotEmpty) {
      await _firestoreDatasource.updatePlace(placeId, data);
    }

    final updated = await _firestoreDatasource.getPlaceById(placeId);
    return _toEntity(updated);
  }

  @override
  Future<void> deletePlace(int placeId) async {
    final currentUser = FirebaseAuth.instance.currentUser!;
    final user = await _firestoreDatasource.getUser(currentUser.uid);

    final place = await _firestoreDatasource.getPlaceById(placeId);
    if (place.userId != user.id) {
      throw Exception('Hanya pemilik yang dapat menghapus tempat ini');
    }

    await _firestoreDatasource.deletePlace(placeId);
  }

  @override
  Future<void> ratePlace(int placeId, int userId, String userName, double rating, String? review) async {
    await _firestoreDatasource.addRating(placeId, userId, userName, rating, review);
  }

  @override
  Future<List<PlaceRatingEntity>> getPlaceRatings(int placeId) async {
    final data = await _firestoreDatasource.getPlaceRatings(placeId);
    return data.map((json) => PlaceRatingEntity(
      userId: json['user_id'] is int ? json['user_id'] : int.parse(json['user_id'].toString()),
      userName: json['user_name'] ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      review: json['review'],
      createdAt: json['created_at'],
    )).toList();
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
      distance: model.distance,
      mapLink: model.mapLink,
      placeId: model.placeId,
    );
  }
}
