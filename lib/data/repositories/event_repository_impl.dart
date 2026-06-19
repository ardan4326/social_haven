import 'package:social_haven/core/network/api_client.dart';
import 'package:social_haven/data/datasources/event_datasource.dart';
import 'package:social_haven/data/models/event_model.dart';
import 'package:social_haven/domain/entities/event_entity.dart';
import 'package:social_haven/domain/repositories/event_repository.dart';

class EventRepositoryImpl implements EventRepository {
  final EventDatasource _eventDatasource;

  EventRepositoryImpl({EventDatasource? eventDatasource})
    : _eventDatasource = eventDatasource ?? EventDatasource(ApiClient.instance);

  @override
  Future<List<EventEntity>> getEvents({
    String? sportType,
    int? page,
    int? limit,
    String? search,
    int? userId,
  }) async {
    final models = await _eventDatasource.getEvents(
      sportType: sportType,
      page: page,
      limit: limit,
      search: search,
      userId: userId,
    );
    return models.map(_toEntity).toList();
  }

  @override
  Future<EventEntity> createEvent({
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
    final model = await _eventDatasource.createEvent(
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
    return _toEntity(model);
  }

  @override
  Future<EventEntity> getEventDetail(int eventId) async {
    final model = await _eventDatasource.getEventDetail(eventId);
    return _toEntity(model);
  }

  @override
  Future<void> registerEvent(int eventId, String name, String whatsapp) async {
    await _eventDatasource.registerEvent(eventId, name, whatsapp);
  }

  @override
  Future<void> closeEvent(int eventId) async {
    await _eventDatasource.closeEvent(eventId);
  }

  @override
  Future<EventEntity> updateEvent({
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
    final model = await _eventDatasource.updateEvent(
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
    return _toEntity(model);
  }

  @override
  Future<void> deleteEvent(int eventId) async {
    await _eventDatasource.deleteEvent(eventId);
  }

  EventEntity _toEntity(EventModel model) {
    return EventEntity(
      id: model.id,
      creatorId: model.creatorId,
      title: model.title,
      sportType: model.sportType,
      image: model.image,
      location: model.location,
      latitude: model.latitude,
      longitude: model.longitude,
      eventDate: model.eventDate,
      eventTime: model.eventTime,
      description: model.description,
      maxParticipants: model.maxParticipants,
      bookingPrice: model.bookingPrice,
      status: model.status,
      createdAt: model.createdAt,
      creatorName: model.creatorName,
      creatorPhoto: model.creatorPhoto,
      participantCount: model.participantCount,
      participants: model.participants,
    );
  }
}
