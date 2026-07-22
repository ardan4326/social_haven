import 'dart:io';
import 'dart:typed_data';

import 'package:social_haven/domain/entities/event_entity.dart';
import 'package:social_haven/data/models/participant_model.dart';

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
    File? image,
    Uint8List? imageBytes,
    String? imageName,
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
    required String title,
    required String sportType,
    File? image,
    Uint8List? imageBytes,
    String? imageName,
    required String location,
    required double latitude,
    required double longitude,
    required String date,
    required String time,
    String? description,
    int? maxParticipants,
    int? bookingPrice,
  });
  Future<void> deleteEvent(int eventId);

  Future<bool> isUserRegistered(int eventId, int userId);
  Future<List<ParticipantModel>> getAcceptedParticipants(int eventId);
  Future<List<ParticipantModel>> getPendingParticipants(int eventId);
  Future<void> approveParticipant(int eventId, int participantId);
  Future<void> rejectParticipant(int eventId, int participantId);
}
