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
  });
}
