class PartnerPostEntity {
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

  PartnerPostEntity({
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
}
