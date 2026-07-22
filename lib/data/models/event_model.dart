import 'package:social_haven/domain/entities/event_entity.dart';

class EventModel {
  final int id;
  final int creatorId;
  final String title;
  final String? sportType;
  final String? image;
  final String? location;
  final double? latitude;
  final double? longitude;
  final String? eventDate;
  final String? eventTime;
  final String? description;
  final int? maxParticipants;
  final int? bookingPrice;
  final String? status;
  final String? createdAt;
  final String? creatorName;
  final String? creatorPhoto;
  final int? participantCount;

  String? get imageUrl => image;

  EventModel({
    required this.id,
    required this.creatorId,
    required this.title,
    this.sportType,
    this.image,
    this.location,
    this.latitude,
    this.longitude,
    this.eventDate,
    this.eventTime,
    this.description,
    this.maxParticipants,
    this.bookingPrice,
    this.status,
    this.createdAt,
    this.creatorName,
    this.creatorPhoto,
    this.participantCount,
  });

  factory EventModel.fromEntity(EventEntity entity) {
    return EventModel(
      id: entity.id,
      creatorId: entity.creatorId,
      title: entity.title,
      sportType: entity.sportType,
      image: entity.image,
      location: entity.location,
      latitude: entity.latitude,
      longitude: entity.longitude,
      eventDate: entity.eventDate,
      eventTime: entity.eventTime,
      description: entity.description,
      maxParticipants: entity.maxParticipants,
      bookingPrice: entity.bookingPrice,
      status: entity.status,
      createdAt: entity.createdAt,
      creatorName: entity.creatorName,
      creatorPhoto: entity.creatorPhoto,
      participantCount: entity.participantCount,
    );
  }

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    final parsed = int.tryParse(value.toString());
    return parsed;
  }

  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    return double.tryParse(value.toString());
  }

  factory EventModel.fromJson(Map<String, dynamic> json) {
    return EventModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      creatorId: json['creator_id'] is int
          ? json['creator_id']
          : int.parse(json['creator_id'].toString()),
      title: json['title'] ?? '',
      sportType: json['sport_type'],
      image: json['image'],
      location: json['location'],
      latitude: _parseDouble(json['latitude']),
      longitude: _parseDouble(json['longitude']),
      eventDate: json['event_date'],
      eventTime: json['event_time'],
      description: json['description'],
      maxParticipants: _parseInt(json['max_participants']),
      bookingPrice: _parseInt(json['booking_price']),
      status: json['status'],
      createdAt: json['created_at'],
      creatorName: json['creator_name'],
      creatorPhoto: json['creator_photo'],
      participantCount: _parseInt(json['participant_count']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'creator_id': creatorId,
      'title': title,
      'sport_type': sportType,
      'image': image,
      'location': location,
      'latitude': latitude,
      'longitude': longitude,
      'event_date': eventDate,
      'event_time': eventTime,
      'description': description,
      'max_participants': maxParticipants,
      'booking_price': bookingPrice,
      'status': status,
      'created_at': createdAt,
      'creator_name': creatorName,
      'creator_photo': creatorPhoto,
      'participant_count': participantCount,
    };
  }

  EventModel copyWith({
    int? id,
    int? creatorId,
    String? title,
    String? sportType,
    String? image,
    String? location,
    double? latitude,
    double? longitude,
    String? eventDate,
    String? eventTime,
    String? description,
    int? maxParticipants,
    int? bookingPrice,
    String? status,
    String? createdAt,
    String? creatorName,
    String? creatorPhoto,
    int? participantCount,
  }) {
    return EventModel(
      id: id ?? this.id,
      creatorId: creatorId ?? this.creatorId,
      title: title ?? this.title,
      sportType: sportType ?? this.sportType,
      image: image ?? this.image,
      location: location ?? this.location,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      eventDate: eventDate ?? this.eventDate,
      eventTime: eventTime ?? this.eventTime,
      description: description ?? this.description,
      maxParticipants: maxParticipants ?? this.maxParticipants,
      bookingPrice: bookingPrice ?? this.bookingPrice,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      creatorName: creatorName ?? this.creatorName,
      creatorPhoto: creatorPhoto ?? this.creatorPhoto,
      participantCount: participantCount ?? this.participantCount,
    );
  }
}
