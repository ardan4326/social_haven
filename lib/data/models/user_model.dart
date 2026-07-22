import 'package:social_haven/domain/entities/user_entity.dart';

class UserModel {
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
  final String? friendRequestStatus;
  final String? lastSeen;
  final String? createdAt;
  final int friendCount;
  final int eventCount;

  UserModel({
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
    this.friendRequestStatus,
    this.lastSeen,
    this.createdAt,
    this.friendCount = 0,
    this.eventCount = 0,
  });

  factory UserModel.fromEntity(UserEntity entity) {
    return UserModel(
      id: entity.id,
      uid: entity.uid,
      name: entity.name,
      username: entity.username,
      email: entity.email,
      whatsapp: entity.whatsapp,
      gender: entity.gender,
      city: entity.city,
      photo: entity.photo,
      coverPhoto: entity.coverPhoto,
      bio: entity.bio,
      favoriteSport: entity.favoriteSport,
      status: entity.status,
      lastSeen: entity.lastSeen,
      createdAt: entity.createdAt,
      friendCount: entity.friendCount,
      eventCount: entity.eventCount,
    );
  }

  String? get photoUrl => photo;

  bool get isOnline => status == 'online';

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] is int
          ? json['id']
          : (json['id'] != null
              ? int.parse(json['id'].toString())
              : 0),
      uid: json['uid'] ?? '',
      name: json['name'] ?? '',
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      whatsapp: json['whatsapp'],
      gender: json['gender'],
      city: json['city'],
      photo: json['photo'],
      coverPhoto: json['cover_photo'],
      bio: json['bio'],
      favoriteSport: json['favorite_sport'],
      status: json['status'],
      friendRequestStatus: json['friend_request_status'],
      lastSeen: json['last_seen'],
      createdAt: json['created_at'],
      friendCount: json['friend_count'] ?? 0,
      eventCount: json['event_count'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'uid': uid,
      'name': name,
      'username': username,
      'email': email,
      'whatsapp': whatsapp,
      'gender': gender,
      'city': city,
      'photo': photo,
      'cover_photo': coverPhoto,
      'bio': bio,
      'favorite_sport': favoriteSport,
      'status': status,
      'friend_request_status': friendRequestStatus,
      'last_seen': lastSeen,
      'created_at': createdAt,
      'friend_count': friendCount,
      'event_count': eventCount,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserModel && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  UserModel copyWith({
    int? id,
    String? uid,
    String? name,
    String? username,
    String? email,
    String? whatsapp,
    String? gender,
    String? city,
    String? photo,
    String? coverPhoto,
    String? bio,
    String? favoriteSport,
    String? status,
    String? friendRequestStatus,
    String? lastSeen,
    String? createdAt,
    int? friendCount,
    int? eventCount,
  }) {
    return UserModel(
      id: id ?? this.id,
      uid: uid ?? this.uid,
      name: name ?? this.name,
      username: username ?? this.username,
      email: email ?? this.email,
      whatsapp: whatsapp ?? this.whatsapp,
      gender: gender ?? this.gender,
      city: city ?? this.city,
      photo: photo ?? this.photo,
      coverPhoto: coverPhoto ?? this.coverPhoto,
      bio: bio ?? this.bio,
      favoriteSport: favoriteSport ?? this.favoriteSport,
      status: status ?? this.status,
      friendRequestStatus: friendRequestStatus ?? this.friendRequestStatus,
      lastSeen: lastSeen ?? this.lastSeen,
      createdAt: createdAt ?? this.createdAt,
      friendCount: friendCount ?? this.friendCount,
      eventCount: eventCount ?? this.eventCount,
    );
  }
}
