import 'package:social_haven/domain/entities/user_entity.dart';
import 'package:social_haven/core/constants/api_constants.dart';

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
  final String? favoriteSport;
  final String? status;
  final String? friendRequestStatus;
  final String? lastSeen;
  final String? createdAt;
  final int? friendCount;
  final int? eventCount;
  final double? latitude;
  final double? longitude;
  final double? distance;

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
    this.favoriteSport,
    this.status,
    this.friendRequestStatus,
    this.lastSeen,
    this.createdAt,
    this.friendCount,
    this.eventCount,
    this.latitude,
    this.longitude,
    this.distance,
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
      favoriteSport: entity.favoriteSport,
      status: entity.status,
      lastSeen: entity.lastSeen,
      createdAt: entity.createdAt,
      friendCount: entity.friendCount,
      eventCount: entity.eventCount,
      latitude: entity.latitude,
      longitude: entity.longitude,
      distance: entity.distance,
    );
  }

  String? get photoUrl {
    if (photo == null) return null;
    if (photo == 'default.jpg') return null;
    if (photo!.startsWith('http://') || photo!.startsWith('https://')) return photo;
    final cleanBaseUrl = ApiConstants.baseUrl.endsWith('/')
        ? ApiConstants.baseUrl.substring(0, ApiConstants.baseUrl.length - 1)
        : ApiConstants.baseUrl;
    final cleanUploads = ApiConstants.uploads.startsWith('/')
        ? ApiConstants.uploads
        : '/${ApiConstants.uploads}';
    return '$cleanBaseUrl$cleanUploads$photo';
  }

  bool get isOnline => status == 'online';

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    final int idValue = rawId is int
        ? rawId
        : (rawId != null ? int.tryParse(rawId.toString()) ?? 0 : 0);

    return UserModel(
      id: idValue,
      uid: json['uid'] ?? '',
      name: json['name'] ?? '',
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      whatsapp: json['whatsapp'],
      gender: json['gender'],
      city: json['city'],
      photo: json['photo'],
      favoriteSport: json['favorite_sport'],
      status: json['status'],
      friendRequestStatus: json['friend_request_status'],
      lastSeen: json['last_seen'],
      createdAt: json['created_at'],
      friendCount: json['friend_count'] is int
          ? json['friend_count']
          : (json['friend_count'] != null ? int.tryParse(json['friend_count'].toString()) : null),
      eventCount: json['event_count'] is int
          ? json['event_count']
          : (json['event_count'] != null ? int.tryParse(json['event_count'].toString()) : null),
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      distance: (json['distance'] as num?)?.toDouble(),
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
      'favorite_sport': favoriteSport,
      'status': status,
      'friend_request_status': friendRequestStatus,
      'last_seen': lastSeen,
      'created_at': createdAt,
      'friend_count': friendCount,
      'event_count': eventCount,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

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
    String? favoriteSport,
    String? status,
    String? friendRequestStatus,
    String? lastSeen,
    String? createdAt,
    int? friendCount,
    int? eventCount,
    double? latitude,
    double? longitude,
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
      favoriteSport: favoriteSport ?? this.favoriteSport,
      status: status ?? this.status,
      friendRequestStatus: friendRequestStatus ?? this.friendRequestStatus,
      lastSeen: lastSeen ?? this.lastSeen,
      createdAt: createdAt ?? this.createdAt,
      friendCount: friendCount ?? this.friendCount,
      eventCount: eventCount ?? this.eventCount,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }
}
