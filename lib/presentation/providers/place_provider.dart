import 'package:flutter/material.dart';

import 'package:social_haven/data/models/sport_place_model.dart';
import 'package:social_haven/data/repositories/place_repository_impl.dart';

class PlaceProvider extends ChangeNotifier {
  final PlaceRepositoryImpl _placeRepository;

  bool _isLoading = false;
  List<SportPlaceModel> _places = [];
  String? _errorMessage;

  PlaceProvider({PlaceRepositoryImpl? placeRepository})
      : _placeRepository = placeRepository ?? PlaceRepositoryImpl();

  bool get isLoading => _isLoading;
  List<SportPlaceModel> get places => _places;
  String? get errorMessage => _errorMessage;

  Future<void> loadPlaces({
    String? sportType,
    double? lat,
    double? lng,
    String? search,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final entities = await _placeRepository.getPlaces(
        sportType: sportType,
        lat: lat,
        lng: lng,
        search: search,
      );
      _places = entities.map((e) => SportPlaceModel.fromEntity(e)).toList();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createPlace({
    required String name,
    required String sportType,
    required String address,
    required double latitude,
    required double longitude,
    Object? image,
    double? bookingPrice,
    String? description,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final entity = await _placeRepository.createPlace(
        name: name,
        sportType: sportType,
        address: address,
        latitude: latitude,
        longitude: longitude,
        image: image,
        bookingPrice: bookingPrice?.toInt(),
        description: description,
      );

      _places.insert(0, SportPlaceModel.fromEntity(entity));
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
