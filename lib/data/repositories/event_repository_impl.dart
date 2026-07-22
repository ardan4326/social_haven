import 'dart:io';
import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:social_haven/core/utils/image_helper.dart';
import 'package:social_haven/data/datasources/firebase/firebase_firestore_datasource.dart';
import 'package:social_haven/data/models/event_model.dart';
import 'package:social_haven/data/models/participant_model.dart';
import 'package:social_haven/domain/entities/event_entity.dart';
import 'package:social_haven/domain/repositories/event_repository.dart';

class EventRepositoryImpl implements EventRepository {
  final FirebaseFirestoreDatasource _firestoreDatasource;

  EventRepositoryImpl({
    FirebaseFirestoreDatasource? firestoreDatasource,
  }) : _firestoreDatasource =
            firestoreDatasource ?? FirebaseFirestoreDatasource();

  Future<Map<String, dynamic>> _getCurrentUserInfo() async {
    final firebaseUser = FirebaseAuth.instance.currentUser;
    if (firebaseUser == null) throw Exception('User not authenticated');
    final user = await _firestoreDatasource.getUser(firebaseUser.uid);
    return {
      'id': user.id,
      'name': user.name,
      'photo': user.photo,
    };
  }

  @override
  Future<List<EventEntity>> getEvents({
    String? sportType,
    int? page,
    int? limit,
    String? search,
    int? userId,
  }) async {
    final models = await _firestoreDatasource.getEvents(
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
  }) async {
    final userInfo = await _getCurrentUserInfo();
    final creatorId = userInfo['id'] as int;
    final creatorName = userInfo['name'] as String;
    final creatorPhoto = userInfo['photo'] as String?;

    String? imageData;
    if (image != null) {
      imageData = ImageHelper.fileToBase64(image);
    } else if (imageBytes != null && imageName != null) {
      imageData =
          ImageHelper.bytesToBase64(Uint8List.fromList(imageBytes), imageName);
    }

    final model = await _firestoreDatasource.createEvent(
      title: title,
      sportType: sportType,
      image: imageData,
      location: location,
      latitude: latitude,
      longitude: longitude,
      date: date,
      time: time,
      description: description,
      maxParticipants: maxParticipants,
      bookingPrice: bookingPrice,
      creatorId: creatorId,
      creatorName: creatorName,
      creatorPhoto: creatorPhoto,
    );
    return _toEntity(model);
  }

  @override
  Future<EventEntity> getEventDetail(int eventId) async {
    final model = await _firestoreDatasource.getEventDetail(eventId);
    return _toEntity(model);
  }

  @override
  Future<void> registerEvent(int eventId, String name, String whatsapp) async {
    final userInfo = await _getCurrentUserInfo();
    await _firestoreDatasource.registerEvent(
      eventId,
      name,
      whatsapp,
      userId: userInfo['id'] as int,
      userPhoto: userInfo['photo'] as String?,
    );
  }

  @override
  Future<void> closeEvent(int eventId) async {
    await _firestoreDatasource.closeEvent(eventId);
  }

  @override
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
  }) async {
    String? imageData;
    if (image != null) {
      imageData = ImageHelper.fileToBase64(image);
    } else if (imageBytes != null && imageName != null) {
      imageData =
          ImageHelper.bytesToBase64(Uint8List.fromList(imageBytes), imageName);
    }

    final model = await _firestoreDatasource.updateEvent(
      eventId: eventId,
      title: title,
      sportType: sportType,
      image: imageData,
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
    await _firestoreDatasource.deleteEvent(eventId);
  }

  @override
  Future<bool> isUserRegistered(int eventId, int userId) async {
    return _firestoreDatasource.isUserRegistered(eventId, userId);
  }

  @override
  Future<List<ParticipantModel>> getAcceptedParticipants(int eventId) async {
    return _firestoreDatasource.getAcceptedParticipants(eventId);
  }

  @override
  Future<List<ParticipantModel>> getPendingParticipants(int eventId) async {
    return _firestoreDatasource.getPendingParticipants(eventId);
  }

  @override
  Future<void> approveParticipant(int eventId, int participantId) async {
    await _firestoreDatasource.approveParticipant(eventId, participantId);
  }

  @override
  Future<void> rejectParticipant(int eventId, int participantId) async {
    await _firestoreDatasource.rejectParticipant(eventId, participantId);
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
    );
  }
}
