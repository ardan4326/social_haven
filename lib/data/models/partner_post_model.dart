import 'package:social_haven/core/constants/api_constants.dart';
import 'package:social_haven/domain/entities/partner_post_entity.dart';

class PartnerPostModel {
  final int id;
  final int userId;
  final String? sportType;
  final String? location;
  final double? latitude;
  final double? longitude;
  final String? postDate;
  final String? postTime;
  final String? description;
  final String? status;
  final String? createdAt;
  final String? userName;
  final String? userPhoto;
  final String? userCity;
  final String? userFavoriteSport;

  String? get userPhotoUrl {
    if (userPhoto == null) return null;
    if (userPhoto == 'default.jpg') return null;
    if (userPhoto!.startsWith('http://') || userPhoto!.startsWith('https://')) return userPhoto;
    return '${ApiConstants.baseUrl}${ApiConstants.uploads}$userPhoto';
  }

  PartnerPostModel({
    required this.id,
    required this.userId,
    this.sportType,
    this.location,
    this.latitude,
    this.longitude,
    this.postDate,
    this.postTime,
    this.description,
    this.status,
    this.createdAt,
    this.userName,
    this.userPhoto,
    this.userCity,
    this.userFavoriteSport,
  });

  factory PartnerPostModel.fromEntity(PartnerPostEntity entity) {
    return PartnerPostModel(
      id: entity.id,
      userId: entity.userId,
      sportType: entity.sportType,
      location: entity.location,
      latitude: entity.latitude,
      longitude: entity.longitude,
      postDate: entity.postDate,
      postTime: entity.postTime,
      description: entity.description,
      status: entity.status,
      createdAt: entity.createdAt,
      userName: entity.userName,
      userPhoto: entity.userPhoto,
      userCity: entity.userCity,
      userFavoriteSport: entity.userFavoriteSport,
    );
  }

  factory PartnerPostModel.fromJson(Map<String, dynamic> json) {
    return PartnerPostModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      userId: json['user_id'] is int
          ? json['user_id']
          : int.parse(json['user_id'].toString()),
      sportType: json['sport_type'],
      location: json['location'],
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      postDate: json['post_date'],
      postTime: json['post_time'],
      description: json['description'],
      status: json['status'],
      createdAt: json['created_at'],
      userName: json['user_name'] ?? json['name'],
      userPhoto: json['user_photo'] ?? json['photo'],
      userCity: json['user_city'] ?? json['city'],
      userFavoriteSport: json['user_favorite_sport'] ?? json['favorite_sport'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'sport_type': sportType,
      'location': location,
      'latitude': latitude,
      'longitude': longitude,
      'post_date': postDate,
      'post_time': postTime,
      'description': description,
      'status': status,
      'created_at': createdAt,
      'user_name': userName,
      'user_photo': userPhoto,
      'user_city': userCity,
      'user_favorite_sport': userFavoriteSport,
    };
  }

  PartnerPostModel copyWith({
    int? id,
    int? userId,
    String? sportType,
    String? location,
    double? latitude,
    double? longitude,
    String? postDate,
    String? postTime,
    String? description,
    String? status,
    String? createdAt,
    String? userName,
    String? userPhoto,
    String? userCity,
    String? userFavoriteSport,
  }) {
    return PartnerPostModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      sportType: sportType ?? this.sportType,
      location: location ?? this.location,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      postDate: postDate ?? this.postDate,
      postTime: postTime ?? this.postTime,
      description: description ?? this.description,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      userName: userName ?? this.userName,
      userPhoto: userPhoto ?? this.userPhoto,
      userCity: userCity ?? this.userCity,
      userFavoriteSport: userFavoriteSport ?? this.userFavoriteSport,
    );
  }
}
