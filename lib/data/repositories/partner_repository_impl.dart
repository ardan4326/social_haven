import 'package:firebase_auth/firebase_auth.dart';
import 'package:social_haven/data/datasources/firebase/firebase_firestore_datasource.dart';
import 'package:social_haven/domain/entities/partner_post_entity.dart';
import 'package:social_haven/domain/repositories/partner_repository.dart';

class PartnerRepositoryImpl implements PartnerRepository {
  final FirebaseFirestoreDatasource _firestoreDatasource;

  PartnerRepositoryImpl({FirebaseFirestoreDatasource? firestoreDatasource})
    : _firestoreDatasource =
          firestoreDatasource ?? FirebaseFirestoreDatasource();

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
    final currentUser = FirebaseAuth.instance.currentUser!;
    final user = await _firestoreDatasource.getUser(currentUser.uid);

    final model = await _firestoreDatasource.createPartnerPost(
      userId: user.id,
      userName: user.name,
      userPhoto: user.photo,
      userCity: user.city,
      userFavoriteSport: user.favoriteSport,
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
    final models = await _firestoreDatasource.getPartnerPosts(
      sportType: sportType,
      page: page,
      limit: limit,
    );
    return models.map(_toEntity).toList();
  }

  PartnerPostEntity _toEntity(dynamic model) {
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
