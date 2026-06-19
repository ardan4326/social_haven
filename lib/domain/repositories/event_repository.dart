import 'package:social_haven/domain/entities/event_entity.dart';

abstract class EventRepository {
  Future<List<EventEntity>> getEvents({
    String? sportType,
    int? page,
    int? limit,
    String? search,
    int? userId,
  });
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
  });
  Future<EventEntity> getEventDetail(int eventId);
  Future<void> registerEvent(int eventId, String name, String whatsapp);
  Future<void> closeEvent(int eventId);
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
  });
  Future<void> deleteEvent(int eventId);
}
