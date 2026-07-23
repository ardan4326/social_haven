import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:social_haven/data/models/event_model.dart';
import 'package:social_haven/data/models/participant_model.dart';
import 'package:social_haven/data/repositories/event_repository_impl.dart';
import 'package:social_haven/presentation/providers/base_provider.dart';

class EventProvider extends BaseProvider {
  final EventRepositoryImpl _eventRepository;

  List<EventModel> _events = [];
  EventModel? _currentEvent;
  final List<dynamic> _participants = [];
  List<ParticipantModel> _pendingParticipants = [];
  List<ParticipantModel> _acceptedParticipants = [];
  final Map<int, int> _pendingCounts = {};
  bool _isRegistered = false;
  int _page = 1;
  bool _hasMore = true;
  int _loadGeneration = 0;
  final Set<int> _bookmarkedEventIds = {};

  EventProvider({EventRepositoryImpl? eventRepository})
    : _eventRepository = eventRepository ?? EventRepositoryImpl();

  List<EventModel> get events => _events;
  EventModel? get currentEvent => _currentEvent;
  List<dynamic> get participants => _participants;
  List<ParticipantModel> get pendingParticipants => _pendingParticipants;
  List<ParticipantModel> get acceptedParticipants => _acceptedParticipants;
  Map<int, int> get pendingCounts => Map.unmodifiable(_pendingCounts);
  bool get isRegistered => _isRegistered;
  @override
  String? get errorMessage => super.errorMessage;
  int get page => _page;
  bool get hasMore => _hasMore;
  Set<int> get bookmarkedEventIds => Set.unmodifiable(_bookmarkedEventIds);

  Future<void> loadBookmarks() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList('bookmarked_events') ?? [];
    _bookmarkedEventIds.clear();
    _bookmarkedEventIds.addAll(saved.map(int.parse));
    notifyListeners();
  }

  Future<void> toggleBookmark(int eventId) async {
    if (_bookmarkedEventIds.contains(eventId)) {
      _bookmarkedEventIds.remove(eventId);
    } else {
      _bookmarkedEventIds.add(eventId);
    }
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      'bookmarked_events',
      _bookmarkedEventIds.map((id) => id.toString()).toList(),
    );
  }

  bool isBookmarked(int eventId) => _bookmarkedEventIds.contains(eventId);

  List<EventModel> get bookmarkedEvents {
    return _events.where((e) => _bookmarkedEventIds.contains(e.id)).toList();
  }

  Future<void> loadEvents({
    String? sportType,
    bool refresh = false,
    int? userId,
  }) async {
    if (refresh) {
      _page = 1;
      _hasMore = true;
    }

    if (!_hasMore || isLoading) return;

    _loadGeneration++;
    final gen = _loadGeneration;

    setLoading(true);
    clearError();
    notifyListeners();

    try {
      final result = await _eventRepository.getEvents(
        sportType: sportType,
        page: _page,
      );

      if (gen != _loadGeneration) return; // stale, discarded

      final models = result.map((e) => EventModel.fromEntity(e)).toList();
      if (refresh) {
        _events = models;
      } else {
        _events.addAll(models);
      }

      _hasMore = result.length >= 10;
      clearError();

      if (userId != null) {
        loadPendingCountsForEvents(_events, userId);
      }
    } catch (e) {
      setError(e.toString());
    } finally {
      setLoading(false);
      notifyListeners();
    }
  }

  Future<EventModel> createEvent({
    required String title,
    required String sportType,
    required String location,
    required String date,
    required String time,
    File? image,
    Uint8List? imageBytes,
    String? imageName,
    double? latitude,
    double? longitude,
    String? description,
    int maxParticipants = 10,
    double bookingPrice = 0,
  }) async {
    setLoading(true);
    clearError();
    notifyListeners();

    try {
      final event = await _eventRepository.createEvent(
        title: title,
        sportType: sportType,
        location: location,
        date: date,
        time: time,
        image: image,
        imageBytes: imageBytes,
        imageName: imageName,
        latitude: latitude ?? 0.0,
        longitude: longitude ?? 0.0,
        description: description,
        maxParticipants: maxParticipants,
        bookingPrice: bookingPrice.toInt(),
      );
      final created = EventModel.fromEntity(event);
      _events.insert(0, created);
      clearError();
      return created;
    } catch (e) {
      setError(e.toString());
      rethrow;
    } finally {
      setLoading(false);
      notifyListeners();
    }
  }

  Future<void> loadEventDetail(int eventId) async {
    setLoading(true);
    clearError();
    notifyListeners();

    try {
      final entity = await _eventRepository.getEventDetail(eventId);
      _currentEvent = EventModel.fromEntity(entity);
      clearError();
    } catch (e) {
      setError(e.toString());
    } finally {
      setLoading(false);
      notifyListeners();
    }
  }

  Future<void> checkRegistrationStatus(int eventId, int userId) async {
    try {
      _isRegistered = await _eventRepository.isUserRegistered(eventId, userId);
      notifyListeners();
    } catch (e) {
      debugPrint('checkRegistrationStatus error: $e');
    }
  }

  Future<void> registerForEvent(
    int eventId,
    String name,
    String whatsapp,
  ) async {
    setLoading(true);
    clearError();
    notifyListeners();

    try {
      await _eventRepository.registerEvent(eventId, name, whatsapp);
      clearError();
    } catch (e) {
      setError(e.toString());
      rethrow;
    } finally {
      setLoading(false);
      notifyListeners();
    }
  }

  Future<void> closeEvent(int eventId) async {
    setLoading(true);
    clearError();
    notifyListeners();

    try {
      await _eventRepository.closeEvent(eventId);
      clearError();
    } catch (e) {
      setError(e.toString());
      rethrow;
    } finally {
      setLoading(false);
      notifyListeners();
    }
  }

  Future<void> updateEvent({
    required int eventId,
    required String title,
    required String sportType,
    required String location,
    required String date,
    required String time,
    File? image,
    Uint8List? imageBytes,
    String? imageName,
    double? latitude,
    double? longitude,
    String? description,
    int? maxParticipants = 10,
    double bookingPrice = 0,
  }) async {
    setLoading(true);
    clearError();
    notifyListeners();

    try {
      final event = await _eventRepository.updateEvent(
        eventId: eventId,
        title: title,
        sportType: sportType,
        location: location,
        latitude: latitude ?? 0.0,
        longitude: longitude ?? 0.0,
        date: date,
        time: time,
        image: image,
        imageBytes: imageBytes,
        imageName: imageName,
        description: description,
        maxParticipants: maxParticipants,
        bookingPrice: bookingPrice.toInt(),
      );
      _currentEvent = EventModel.fromEntity(event);

      final idx = _events.indexWhere((e) => e.id == eventId);
      if (idx != -1) {
        _events[idx] = _currentEvent!;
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

  Future<void> deleteEvent(int eventId) async {
    setLoading(true);
    clearError();
    notifyListeners();

    try {
      await _eventRepository.deleteEvent(eventId);
      _events.removeWhere((e) => e.id == eventId);
      _currentEvent = null;
      clearError();
    } catch (e) {
      setError(e.toString());
      rethrow;
    } finally {
      setLoading(false);
      notifyListeners();
    }
  }

  Future<void> loadPendingParticipants(int eventId) async {
    setLoading(true);
    notifyListeners();
    try {
      _pendingParticipants =
          await _eventRepository.getPendingParticipants(eventId);
      _pendingCounts[eventId] = _pendingParticipants.length;
      clearError();
    } catch (e) {
      setError(e.toString());
      rethrow;
    } finally {
      setLoading(false);
      notifyListeners();
    }
  }

  Future<void> loadAcceptedParticipants(int eventId) async {
    try {
      _acceptedParticipants =
          await _eventRepository.getAcceptedParticipants(eventId);
      clearError();
    } catch (e) {
      debugPrint('loadAcceptedParticipants error: $e');
    } finally {
      notifyListeners();
    }
  }

  Future<void> loadPendingCountForEvent(int eventId) async {
    try {
      final pending = await _eventRepository.getPendingParticipants(eventId);
      _pendingCounts[eventId] = pending.length;
      notifyListeners();
    } catch (e) {
      debugPrint('loadPendingCountForEvent error: $e');
    }
  }

  Future<void> loadPendingCountsForEvents(
    List<EventModel> events,
    int userId,
  ) async {
    for (final event in events) {
      if (event.creatorId == userId &&
          !_pendingCounts.containsKey(event.id)) {
        await loadPendingCountForEvent(event.id);
      }
    }
  }

  Future<void> approveJoinRequest(int eventId, int participantId) async {
    try {
      await _eventRepository.approveParticipant(eventId, participantId);
      _pendingParticipants.removeWhere((p) => p.id == participantId);

      if (_currentEvent != null) {
        final currentCount = _currentEvent!.participantCount ?? 0;
        _currentEvent = _currentEvent!.copyWith(
          participantCount: currentCount + 1,
        );
      }

      notifyListeners();
    } catch (e) {
      setError(e.toString());
      rethrow;
    }
  }

  Future<void> rejectJoinRequest(int eventId, int participantId) async {
    try {
      await _eventRepository.rejectParticipant(eventId, participantId);
      _pendingParticipants.removeWhere((p) => p.id == participantId);
      notifyListeners();
    } catch (e) {
      setError(e.toString());
      rethrow;
    }
  }

  Future<void> loadMore({String? sportType, int? userId}) async {
    if (!_hasMore || isLoading) return;
    _page++;
    await loadEvents(sportType: sportType, userId: userId);
  }
}
