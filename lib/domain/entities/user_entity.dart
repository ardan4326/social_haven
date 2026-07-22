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
  final String? coverPhoto;
  final String? bio;
  final String? favoriteSport;
  final String? status;
  final String? lastSeen;
  final String? createdAt;
  final int friendCount;
  final int eventCount;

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
    this.coverPhoto,
    this.bio,
    this.favoriteSport,
    this.status,
    this.lastSeen,
    this.createdAt,
    this.friendCount = 0,
    this.eventCount = 0,
  });
}
