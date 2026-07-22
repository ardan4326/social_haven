// No material imports needed in provider

import 'package:social_haven/data/models/event_model.dart';
import 'package:social_haven/data/models/partner_post_model.dart';
import 'package:social_haven/data/models/sport_place_model.dart';
import 'package:social_haven/data/repositories/event_repository_impl.dart';
import 'package:social_haven/data/repositories/partner_repository_impl.dart';
import 'package:social_haven/data/repositories/place_repository_impl.dart';
import 'package:social_haven/presentation/providers/base_provider.dart';

class HomeProvider extends BaseProvider {
  final EventRepositoryImpl _eventRepository;
  final PartnerRepositoryImpl _partnerRepository;
  final PlaceRepositoryImpl _placeRepository;

  List<EventModel> _events = [];
  List<PartnerPostModel> _partnerPosts = [];
  List<SportPlaceModel> _nearbyPlaces = [];

  HomeProvider({
    EventRepositoryImpl? eventRepository,
    PartnerRepositoryImpl? partnerRepository,
    PlaceRepositoryImpl? placeRepository,
  }) : _eventRepository = eventRepository ?? EventRepositoryImpl(),
       _partnerRepository = partnerRepository ?? PartnerRepositoryImpl(),
       _placeRepository = placeRepository ?? PlaceRepositoryImpl();

  List<EventModel> get events => _events;
  List<PartnerPostModel> get partnerPosts => _partnerPosts;
  List<SportPlaceModel> get nearbyPlaces => _nearbyPlaces;
  @override
  String? get errorMessage => super.errorMessage;

  Future<void> loadHomeData() async {
    setLoading(true);
    clearError();
    notifyListeners();
    try {
      // Load events first and tolerate failures on other sections so that
      // the Home UI can still show events even if places/partners fail.
      try {
        final eventEntities = await _eventRepository.getEvents(limit: 5);
        _events = eventEntities
            .map((e) => EventModel.fromEntity(e))
            .toList();
      } catch (e) {
        _events = [];
        setError(e.toString());
      }

      try {
        final partnerModels = await _partnerRepository.getPartnerPosts(limit: 5);
        _partnerPosts = partnerModels
            .map((e) => PartnerPostModel.fromEntity(e as dynamic))
            .toList();
      } catch (e) {
        _partnerPosts = [];
        // keep _errorMessage (do not override successful event load message)
        if (errorMessage == null) setError(e.toString());
      }

      try {
        final placeModels = await _placeRepository.getPlaces();
        _nearbyPlaces = placeModels
            .map((e) => SportPlaceModel.fromEntity(e as dynamic))
            .toList();
      } catch (e) {
        _nearbyPlaces = [];
        if (errorMessage == null) setError(e.toString());
      }
    } finally {
      setLoading(false);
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
      )).map((e) => SportPlaceModel.fromEntity(e)).toList();
      clearError();
    } catch (e) {
      setError(e.toString());
    }
    notifyListeners();
  }
}
