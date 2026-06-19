class UserEntity {
  final int id;
  final String uid;
  final String name;
  final String username;
  final String email;
  final String? whatsapp;
  final String? gender;
  final String? city;
  final String? photo;
  final String? favoriteSport;
  final String? status;
  final String? lastSeen;
  final String? createdAt;
  final int? friendCount;
  final int? eventCount;
  final double? latitude;
  final double? longitude;
  final double? distance;

  UserEntity({
    required this.id,
    required this.uid,
    required this.name,
    required this.username,
    required this.email,
    this.whatsapp,
    this.gender,
    this.city,
    this.photo,
    this.favoriteSport,
    this.status,
    this.lastSeen,
    this.createdAt,
    this.friendCount,
    this.eventCount,
    this.latitude,
    this.longitude,
    this.distance,
  });
}
