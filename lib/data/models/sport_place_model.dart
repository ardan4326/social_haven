import 'package:social_haven/domain/entities/sport_place_entity.dart';
import 'package:social_haven/core/constants/api_constants.dart';

class SportPlaceModel {
  final int id;
  final int userId;
  final String name;
  final String? sportType;
  final String? image;
  final String? address;
  final double? latitude;
  final double? longitude;
  final int? bookingPrice;
  final double? rating;
  final String? description;
  final String? createdAt;

  String? get imageUrl {
    if (image == null) return null;
    if (image == 'default_place.jpg' || image == 'default.jpg') return null;
    if (image!.startsWith('http://') || image!.startsWith('https://')) return image;
    return '${ApiConstants.baseUrl}${ApiConstants.uploads}$image';
  }

  SportPlaceModel({
    required this.id,
    required this.userId,
    required this.name,
    this.sportType,
    this.image,
    this.address,
    this.latitude,
    this.longitude,
    this.bookingPrice,
    this.rating,
    this.description,
    this.createdAt,
  });

  factory SportPlaceModel.fromEntity(SportPlaceEntity entity) {
    return SportPlaceModel(
      id: entity.id,
      userId: entity.userId,
      name: entity.name,
      sportType: entity.sportType,
      image: entity.image,
      address: entity.address,
      latitude: entity.latitude,
      longitude: entity.longitude,
      bookingPrice: entity.bookingPrice,
      rating: entity.rating,
      description: entity.description,
      createdAt: entity.createdAt,
    );
  }

  factory SportPlaceModel.fromJson(Map<String, dynamic> json) {
    return SportPlaceModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      userId: json['user_id'] is int
          ? json['user_id']
          : int.parse(json['user_id'].toString()),
      name: json['name'] ?? '',
      sportType: json['sport_type'],
      image: json['image'],
      address: json['address'],
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      bookingPrice: json['booking_price'] is int
          ? json['booking_price']
          : int.tryParse(json['booking_price']?.toString() ?? ''),
      rating: (json['rating'] as num?)?.toDouble(),
      description: json['description'],
      createdAt: json['created_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'sport_type': sportType,
      'image': image,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'booking_price': bookingPrice,
      'rating': rating,
      'description': description,
      'created_at': createdAt,
    };
  }

  SportPlaceModel copyWith({
    int? id,
    int? userId,
    String? name,
    String? sportType,
    String? image,
    String? address,
    double? latitude,
    double? longitude,
    int? bookingPrice,
    double? rating,
    String? description,
    String? createdAt,
  }) {
    return SportPlaceModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      sportType: sportType ?? this.sportType,
      image: image ?? this.image,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      bookingPrice: bookingPrice ?? this.bookingPrice,
      rating: rating ?? this.rating,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
