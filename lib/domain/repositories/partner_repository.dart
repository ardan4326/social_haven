import 'package:social_haven/domain/entities/partner_post_entity.dart';

abstract class PartnerRepository {
  Future<PartnerPostEntity> createPartnerPost({
    required String sportType,
    required String location,
    required double latitude,
    required double longitude,
    required String date,
    required String time,
    String? description,
  });
  Future<List<PartnerPostEntity>> getPartnerPosts({
    String? sportType,
    int? page,
    int? limit,
  });
}
