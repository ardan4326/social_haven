import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:social_haven/data/models/sport_place_model.dart';
import 'package:social_haven/data/repositories/place_repository_impl.dart';
import 'package:social_haven/domain/repositories/place_repository.dart';
import 'package:social_haven/presentation/providers/base_provider.dart';

class PlaceProvider extends BaseProvider {
  final PlaceRepositoryImpl _placeRepository;

  List<SportPlaceModel> _places = [];
  SportPlaceModel? _selectedPlace;
  List<PlaceRatingEntity> _ratings = [];
  int? _currentUserId;

  PlaceProvider({PlaceRepositoryImpl? placeRepository})
    : _placeRepository = placeRepository ?? PlaceRepositoryImpl();

  List<SportPlaceModel> get places => _places;
  SportPlaceModel? get selectedPlace => _selectedPlace;
  List<PlaceRatingEntity> get ratings => _ratings;
  int? get currentUserId => _currentUserId;

  Future<void> loadPlaces({
    String? sportType,
    double? lat,
    double? lng,
    String? search,
  }) async {
    setLoading(true);
    clearError();
    notifyListeners();

    try {
      final entities = await _placeRepository.getPlaces(
        sportType: sportType,
        lat: lat,
        lng: lng,
        search: search,
      );
      _places = entities.map((e) => SportPlaceModel.fromEntity(e)).toList();
      clearError();
    } catch (e) {
      setError(e.toString());
    } finally {
      setLoading(false);
      notifyListeners();
    }
  }

  Future<void> createPlace({
    required String name,
    required String sportType,
    required String address,
    double? latitude,
    double? longitude,
    String? mapLink,
    File? image,
    List<int>? imageBytes,
    String? fileName,
    double? bookingPrice,
    String? description,
  }) async {
    setLoading(true);
    clearError();
    notifyListeners();

    try {
      final entity = await _placeRepository.createPlace(
        name: name,
        sportType: sportType,
        address: address,
        latitude: latitude,
        longitude: longitude,
        mapLink: mapLink,
        image: image,
        imageBytes: imageBytes,
        fileName: fileName,
        bookingPrice: bookingPrice?.toInt(),
        description: description,
      );

      _places.insert(0, SportPlaceModel.fromEntity(entity));
      clearError();
    } catch (e) {
      setError(e.toString());
      rethrow;
    } finally {
      setLoading(false);
      notifyListeners();
    }
  }

  Future<void> loadPlaceById(int placeId) async {
    setLoading(true);
    clearError();
    notifyListeners();
    try {
      final entity = await _placeRepository.getPlaceById(placeId);
      _selectedPlace = SportPlaceModel.fromEntity(entity);
      clearError();
    } catch (e) {
      setError(e.toString());
    } finally {
      setLoading(false);
      notifyListeners();
    }
  }

  Future<void> deletePlace(int placeId) async {
    setLoading(true);
    clearError();
    notifyListeners();
    try {
      await _placeRepository.deletePlace(placeId);
      _places.removeWhere((p) => p.id == placeId);
      clearError();
    } catch (e) {
      setError(e.toString());
      rethrow;
    } finally {
      setLoading(false);
      notifyListeners();
    }
  }

  Future<int> _getCurrentUserId() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) throw Exception('User tidak terautentikasi');
    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .where('uid', isEqualTo: currentUser.uid)
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) throw Exception('User tidak ditemukan');
    return snapshot.docs.first.data()['id'] as int;
  }

  Future<void> ratePlace(int placeId, double rating, String? review) async {
    setLoading(true);
    clearError();
    notifyListeners();
    try {
      final userId = await _getCurrentUserId();
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) throw Exception('User tidak terautentikasi');
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .where('uid', isEqualTo: currentUser.uid)
          .limit(1)
          .get();
      final userName = snapshot.docs.isNotEmpty ? snapshot.docs.first.data()['name'] as String? ?? '' : '';
      _currentUserId = userId;
      await _placeRepository.ratePlace(placeId, userId, userName, rating, review);
      await Future.wait([
        loadPlaceById(placeId),
        loadPlaceRatings(placeId),
      ]);
      final idx = _places.indexWhere((p) => p.id == placeId);
      if (idx != -1 && _selectedPlace != null) {
        _places[idx] = _selectedPlace!;
      }
      clearError();
    } catch (e) {
      setError(e.toString());
      rethrow;
    } finally {
      setLoading(false);
      notifyListeners();
    }
  }

  Future<void> loadPlaceRatings(int placeId) async {
    try {
      _ratings = await _placeRepository.getPlaceRatings(placeId);
      notifyListeners();
    } catch (e) {
      setError(e.toString());
      notifyListeners();
    }
  }

  double get averageRating {
    if (_ratings.isEmpty) return _selectedPlace?.rating ?? 0;
    double total = 0;
    for (final r in _ratings) {
      total += r.rating;
    }
    return total / _ratings.length;
  }

  int get ratingsCount => _ratings.isEmpty
      ? (_selectedPlace?.userRatingsTotal ?? 0)
      : _ratings.length;
}
