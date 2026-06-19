import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:social_haven/data/models/event_model.dart';
import 'package:social_haven/data/repositories/event_repository_impl.dart';

class EventProvider extends ChangeNotifier {
  final EventRepositoryImpl _eventRepository;

  bool _isLoading = false;
  List<EventModel> _events = [];
  EventModel? _currentEvent;
  final List<dynamic> _participants = [];
  String? _errorMessage;
  int _page = 1;
  bool _hasMore = true;
  int _requestId = 0;

  EventProvider({EventRepositoryImpl? eventRepository})
    : _eventRepository = eventRepository ?? EventRepositoryImpl();

  bool get isLoading => _isLoading;
  List<EventModel> get events => _events;
  EventModel? get currentEvent => _currentEvent;
  List<dynamic> get participants => _participants;
  String? get errorMessage => _errorMessage;
  int get page => _page;
  bool get hasMore => _hasMore;

  Future<void> loadEvents({
    String? sportType,
    String? search,
    bool refresh = false,
  }) async {
    if (refresh) {
      _page = 1;
      _hasMore = true;
    }

    if (!_hasMore) return;

    final currentRequestId = ++_requestId;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _eventRepository.getEvents(
        sportType: sportType,
        search: search,
        page: _page,
        limit: 10, // Tambahkan limit agar backend tahu berapa data yang diminta
      );

      if (currentRequestId != _requestId) return;

      final models = result.map((e) => EventModel.fromEntity(e)).toList();

      if (refresh) {
        _events = models; // Replaces current list with new data
      } else {
        // Avoid duplicates when adding more
        final existingIds = _events.map((e) => e.id).toSet();
        _events.addAll(models.where((m) => !existingIds.contains(m.id)));
      }

      _hasMore = models.length >= 10;
      _errorMessage = null;
    } catch (e) {
      if (currentRequestId != _requestId) return;
      _errorMessage = e.toString();
      debugPrint('[EventProvider] loadEvents error: $_errorMessage');
    } finally {
      if (currentRequestId == _requestId) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<EventModel> createEvent({
    required String title,
    required String sportType,
    required String location,
    required String date,
    required String time,
    Object? image,
    double? latitude,
    double? longitude,
    String? description,
    int maxParticipants = 10,
    double bookingPrice = 0,
  }) async {
    _requestId++; // Cancel any pending loadEvents responses
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final event = await _eventRepository.createEvent(
        title: title,
        sportType: sportType,
        location: location,
        date: date,
        time: time,
        image: image,
        latitude: latitude ?? 0.0,
        longitude: longitude ?? 0.0,
        description: description,
        maxParticipants: maxParticipants,
        bookingPrice: bookingPrice.toInt(),
      );
      final created = EventModel.fromEntity(event);
      _events.insert(0, created);
      _errorMessage = null;
      return created;
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadEventDetail(int eventId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final entity = await _eventRepository.getEventDetail(eventId);
      _currentEvent = EventModel.fromEntity(entity);
      _participants
        ..clear()
        ..addAll(_currentEvent!.participants ?? []);
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> registerForEvent(
    int eventId,
    String name,
    String whatsapp,
  ) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _eventRepository.registerEvent(eventId, name, whatsapp);
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> closeEvent(int eventId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _eventRepository.closeEvent(eventId);
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<EventModel> updateEvent({
    required int eventId,
    String? title,
    String? sportType,
    Object? image,
    String? location,
    double? latitude,
    double? longitude,
    String? date,
    String? time,
    String? description,
    int? maxParticipants,
    int? bookingPrice,
  }) async {
    _requestId++;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final entity = await _eventRepository.updateEvent(
        eventId: eventId,
        title: title,
        sportType: sportType,
        image: image,
        location: location,
        latitude: latitude,
        longitude: longitude,
        date: date,
        time: time,
        description: description,
        maxParticipants: maxParticipants,
        bookingPrice: bookingPrice,
      );
      final updated = EventModel.fromEntity(entity);
      final idx = _events.indexWhere((e) => e.id == updated.id);
      if (idx != -1) {
        _events[idx] = updated;
      }
      _errorMessage = null;
      return updated;
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteEvent(int eventId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _eventRepository.deleteEvent(eventId);
      _events.removeWhere((e) => e.id == eventId);
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMore({String? sportType}) async {
    if (!_hasMore || _isLoading) return;
    _page++;
    await loadEvents(sportType: sportType);
  }
}
