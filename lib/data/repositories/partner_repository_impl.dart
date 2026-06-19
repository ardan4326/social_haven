import 'package:social_haven/core/network/api_client.dart';
import 'package:social_haven/data/datasources/partner_datasource.dart';
import 'package:social_haven/data/models/partner_post_model.dart';
import 'package:social_haven/domain/entities/partner_post_entity.dart';
import 'package:social_haven/domain/repositories/partner_repository.dart';

class PartnerRepositoryImpl implements PartnerRepository {
  final PartnerDatasource _partnerDatasource;

  PartnerRepositoryImpl({PartnerDatasource? partnerDatasource})
      : _partnerDatasource = partnerDatasource ?? PartnerDatasource(ApiClient.instance);

  @override
  Future<PartnerPostEntity> createPartnerPost({
    required String sportType,
    required String location,
    required double latitude,
    required double longitude,
    required String date,
    required String time,
    String? description,
  }) async {
    final model = await _partnerDatasource.createPartnerPost(
      sportType: sportType,
      location: location,
      latitude: latitude,
      longitude: longitude,
      date: date,
      time: time,
      description: description,
    );
    return _toEntity(model);
  }

  @override
  Future<List<PartnerPostEntity>> getPartnerPosts({
    String? sportType,
    int? page,
    int? limit,
  }) async {
    final models = await _partnerDatasource.getPartnerPosts(
      sportType: sportType,
      page: page,
      limit: limit,
    );
    return models.map(_toEntity).toList();
  }

  PartnerPostEntity _toEntity(PartnerPostModel model) {
    return PartnerPostEntity(
      id: model.id,
      userId: model.userId,
      sportType: model.sportType,
      location: model.location,
      latitude: model.latitude,
      longitude: model.longitude,
      postDate: model.postDate,
      postTime: model.postTime,
      description: model.description,
      status: model.status,
      createdAt: model.createdAt,
      userName: model.userName,
      userPhoto: model.userPhoto,
      userCity: model.userCity,
      userFavoriteSport: model.userFavoriteSport,
    );
  }
}
