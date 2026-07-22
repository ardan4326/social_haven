class SportPlaceEntity {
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
  final double? distance;
  final String? mapLink;
  final String? placeId;

  SportPlaceEntity({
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
    this.distance,
    this.mapLink,
    this.placeId,
  });
}
