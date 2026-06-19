class EventEntity {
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
  final List<Map<String, dynamic>>? participants;

  EventEntity({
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
    this.participants,
  });
}
