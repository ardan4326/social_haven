// ignore_for_file: use_null_aware_elements

import 'package:social_haven/core/constants/api_constants.dart';
import 'package:social_haven/core/network/api_client.dart';
import 'package:social_haven/data/models/event_model.dart';

class EventDatasource {
  final ApiClient _apiClient;

  EventDatasource(this._apiClient);

  Map<String, dynamic> _unwrapData(Map<String, dynamic> response) {
    if (response['status'] == 'error') {
      throw Exception(response['message'] ?? 'Server error');
    }
    if (response['success'] == false) {
      throw Exception(response['message'] ?? 'Koneksi gagal');
    }
    if (response['data'] != null && response['data'] is Map) {
      return Map<String, dynamic>.from(response['data'] as Map);
    }
    return response;
  }

  Future<List<EventModel>> getEvents({
    String? sportType,
    int? page,
    int? limit,
    String? search,
    int? userId,
  }) async {
    final queryParams = <String, String>{};
    if (sportType != null) queryParams['sport_type'] = sportType;
    if (page != null) queryParams['page'] = page.toString();
    if (limit != null) queryParams['limit'] = limit.toString();
    if (search != null) queryParams['search'] = search;
    if (userId != null) queryParams['user_id'] = userId.toString();

    final response = await _apiClient.get(
      ApiConstants.eventsList,
      queryParams: queryParams.isNotEmpty ? queryParams : null,
    );
    final data = _unwrapData(response);

    // Handle both wrapped 'events' key and direct list response
    dynamic eventsRaw;
    if (data is Map && data.containsKey('events')) {
      eventsRaw = data['events'];
    } else if (data is List) {
      eventsRaw = data;
    } else if (data is Map && data.containsKey('data')) {
       // Sometimes data is nested inside data again depending on unwrapData logic
       eventsRaw = data['data'];
    } else {
      eventsRaw = [];
    }

    final List<dynamic> events = (eventsRaw is List) ? eventsRaw : [];
    return events
        .map((e) => EventModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<EventModel> createEvent({
    required String title,
    required String sportType,
    Object? image,
    required String location,
    required double latitude,
    required double longitude,
    required String date,
    required String time,
    String? description,
    int? maxParticipants,
    int? bookingPrice,
  }) async {
    Map<String, dynamic> data;
    if (image != null) {
      final response = await _apiClient.postMultipart(
        ApiConstants.eventCreate,
        fields: {
          'title': title,
          'sport_type': sportType,
          'location': location,
          'latitude': latitude.toString(),
          'longitude': longitude.toString(),
          'date': date,
          'time': time,
          if (description != null) 'description': description,
          if (maxParticipants != null) 'max_participants': maxParticipants.toString(),
          if (bookingPrice != null && bookingPrice > 0) 'booking_price': bookingPrice.toString(),
        },
        file: image,
        fileField: 'image',
      );
      data = _unwrapData(response);
    } else {
      final response = await _apiClient.post(
        ApiConstants.eventCreate,
        body: {
          'title': title,
          'sport_type': sportType,
          'location': location,
          'latitude': latitude,
          'longitude': longitude,
          'date': date,
          'time': time,
          if (description != null) 'description': description,
          if (maxParticipants != null) 'max_participants': maxParticipants,
          if (bookingPrice != null && bookingPrice > 0) 'booking_price': bookingPrice,
        },
      );
      data = _unwrapData(response);
    }

    return EventModel.fromJson(data);
  }

  Future<EventModel> getEventDetail(int eventId) async {
    final response = await _apiClient.get(
      ApiConstants.eventDetail,
      queryParams: {'event_id': eventId.toString()},
    );
    final data = _unwrapData(response);
    return EventModel.fromJson(data);
  }

  Future<void> registerEvent(int eventId, String name, String whatsapp) async {
    final response = await _apiClient.post(
      ApiConstants.eventRegister,
      body: {'event_id': eventId, 'name': name, 'whatsapp': whatsapp},
    );
    if (response['status'] == 'error') {
      throw Exception(response['message'] ?? 'Gagal daftar event');
    }
  }

  Future<void> closeEvent(int eventId) async {
    final response = await _apiClient.post(
      ApiConstants.eventClose,
      body: {'event_id': eventId},
    );
    if (response['status'] == 'error') {
      throw Exception(response['message'] ?? 'Gagal menutup event');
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
    Map<String, dynamic> data;
    if (image != null) {
      final response = await _apiClient.postMultipart(
        ApiConstants.eventUpdate,
        fields: {
          'event_id': eventId.toString(),
          if (title != null) 'title': title,
          if (sportType != null) 'sport_type': sportType,
          if (location != null) 'location': location,
          if (latitude != null) 'latitude': latitude.toString(),
          if (longitude != null) 'longitude': longitude.toString(),
          if (date != null) 'date': date,
          if (time != null) 'time': time,
          if (description != null) 'description': description,
          if (maxParticipants != null) 'max_participants': maxParticipants.toString(),
          if (bookingPrice != null && bookingPrice > 0) 'booking_price': bookingPrice.toString(),
        },
        file: image,
        fileField: 'image',
      );
      data = _unwrapData(response);
    } else {
      final response = await _apiClient.post(
        ApiConstants.eventUpdate,
        body: {
          'event_id': eventId,
          if (title != null) 'title': title,
          if (sportType != null) 'sport_type': sportType,
          if (location != null) 'location': location,
          if (latitude != null) 'latitude': latitude,
          if (longitude != null) 'longitude': longitude,
          if (date != null) 'date': date,
          if (time != null) 'time': time,
          if (description != null) 'description': description,
          if (maxParticipants != null) 'max_participants': maxParticipants,
          if (bookingPrice != null && bookingPrice > 0) 'booking_price': bookingPrice,
        },
      );
      data = _unwrapData(response);
    }

    return EventModel.fromJson(data);
  }

  Future<void> deleteEvent(int eventId) async {
    final response = await _apiClient.post(
      ApiConstants.eventDelete,
      body: {'event_id': eventId},
    );
    if (response['status'] == 'error') {
      throw Exception(response['message'] ?? 'Gagal menghapus event');
    }
  }
}
