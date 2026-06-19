import 'package:flutter/material.dart';

import 'package:social_haven/data/models/event_model.dart';
import 'package:social_haven/data/models/partner_post_model.dart';
import 'package:social_haven/data/models/sport_place_model.dart';
import 'package:social_haven/data/models/user_model.dart';
import 'package:social_haven/data/repositories/event_repository_impl.dart';
import 'package:social_haven/data/repositories/partner_repository_impl.dart';
import 'package:social_haven/data/repositories/place_repository_impl.dart';
import 'package:social_haven/data/repositories/user_repository_impl.dart';

class HomeProvider extends ChangeNotifier {
  final EventRepositoryImpl _eventRepository;
  final PartnerRepositoryImpl _partnerRepository;
  final PlaceRepositoryImpl _placeRepository;
  final UserRepositoryImpl _userRepository;

  bool _isLoading = false;
  List<EventModel> _events = [];
  List<PartnerPostModel> _partnerPosts = [];
  List<SportPlaceModel> _nearbyPlaces = [];
  List<UserModel> _nearbyUsers = [];
  String? _errorMessage;

  HomeProvider({
    EventRepositoryImpl? eventRepository,
    PartnerRepositoryImpl? partnerRepository,
    PlaceRepositoryImpl? placeRepository,
    UserRepositoryImpl? userRepository,
  })  : _eventRepository = eventRepository ?? EventRepositoryImpl(),
        _partnerRepository = partnerRepository ?? PartnerRepositoryImpl(),
        _placeRepository = placeRepository ?? PlaceRepositoryImpl(),
        _userRepository = userRepository ?? UserRepositoryImpl();

  bool get isLoading => _isLoading;
  List<EventModel> get events => _events;
  List<PartnerPostModel> get partnerPosts => _partnerPosts;
  List<SportPlaceModel> get nearbyPlaces => _nearbyPlaces;
  List<UserModel> get nearbyUsers => _nearbyUsers;
  String? get errorMessage => _errorMessage;

  Future<void> loadHomeData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _eventRepository.getEvents(limit: 5),
        _partnerRepository.getPartnerPosts(limit: 5),
        _placeRepository.getPlaces(),
      ]);

      _events = (results[0] as List).map((e) => EventModel.fromEntity(e as dynamic)).toList();
      _partnerPosts = (results[1] as List).map((e) => PartnerPostModel.fromEntity(e as dynamic)).toList();
      _nearbyPlaces = (results[2] as List).map((e) => SportPlaceModel.fromEntity(e as dynamic)).toList();

      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    await loadHomeData();
  }

  /// Insert a new event at the top of the current events list and notify listeners.
  void insertLatestEvent(EventModel event) {
    _events.insert(0, event);
    notifyListeners();
  }

  Future<void> loadNearbyPlaces({double? lat, double? lng}) async {
    try {
      _nearbyPlaces = (await _placeRepository.getPlaces(
        lat: lat,
        lng: lng,
      ))
          .map((e) => SportPlaceModel.fromEntity(e))
          .toList();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
    }
    notifyListeners();
  }

  Future<void> loadNearbyUsers({
    required double lat,
    required double lng,
  }) async {
    try {
      _nearbyUsers = (await _userRepository.getNearbyUsers(
        lat: lat,
        lng: lng,
        limit: 10,
      ))
          .map((e) => UserModel.fromEntity(e))
          .toList();
    } catch (_) {}
    notifyListeners();
  }

  Future<void> updateMyLocation({
    required double latitude,
    required double longitude,
  }) async {
    try {
      await _userRepository.updateLocation(
        latitude: latitude,
        longitude: longitude,
      );
    } catch (_) {}
  }
}
