import 'dart:io';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:social_haven/core/utils/image_helper.dart';
import 'package:social_haven/data/datasources/firebase/firebase_firestore_datasource.dart';
import 'package:social_haven/data/models/user_model.dart';
import 'package:social_haven/domain/entities/user_entity.dart';
import 'package:social_haven/domain/repositories/user_repository.dart';

class UserRepositoryImpl implements UserRepository {
  final FirebaseFirestoreDatasource _firestoreDatasource;

  UserRepositoryImpl({
    FirebaseFirestoreDatasource? firestoreDatasource,
  }) : _firestoreDatasource =
            firestoreDatasource ?? FirebaseFirestoreDatasource();

  @override
  Future<UserEntity> getProfile({int? userId}) async {
    if (userId != null) {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .where('id', isEqualTo: userId)
          .limit(1)
          .get();
      if (snapshot.docs.isEmpty) {
        throw Exception('User not found');
      }
      return _toEntity(UserModel.fromJson(snapshot.docs.first.data()));
    }

    final uid = FirebaseAuth.instance.currentUser!.uid;
    final model = await _firestoreDatasource.getUser(uid);
    return _toEntity(model);
  }

  @override
  Future<UserEntity> updateProfile({
    String? name,
    String? username,
    String? whatsapp,
    String? gender,
    String? city,
    String? favoriteSport,
    File? photoFile,
    List<int>? photoBytes,
    String? photoFileName,
    List<int>? coverPhotoBytes,
    String? coverPhotoFileName,
    String? bio,
  }) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    String? photo;
    if (photoFile != null) {
      photo = ImageHelper.fileToBase64(photoFile);
    } else if (photoBytes != null && photoFileName != null) {
      photo = ImageHelper.bytesToBase64(
          Uint8List.fromList(photoBytes), photoFileName);
    }

    String? coverPhoto;
    if (coverPhotoBytes != null && coverPhotoFileName != null) {
      coverPhoto = ImageHelper.bytesToBase64(
          Uint8List.fromList(coverPhotoBytes), coverPhotoFileName);
    }

    final data = <String, dynamic>{};
    if (name != null) data['name'] = name;
    if (username != null) data['username'] = username;
    if (whatsapp != null) data['whatsapp'] = whatsapp;
    if (gender != null) data['gender'] = gender;
    if (city != null) data['city'] = city;
    if (favoriteSport != null) data['favorite_sport'] = favoriteSport;
    if (photo != null) data['photo'] = photo;
    if (coverPhoto != null) data['cover_photo'] = coverPhoto;
    if (bio != null) data['bio'] = bio;

    if (data.isNotEmpty) {
      await _firestoreDatasource.updateUser(uid, data);
    }

    final updatedUser = await _firestoreDatasource.getUser(uid);
    return _toEntity(updatedUser);
  }

  @override
  Future<List<UserEntity>> searchUsers(String query) async {
    final models = await _firestoreDatasource.searchUsers(query);
    return models.map(_toEntity).toList();
  }

  UserEntity _toEntity(UserModel model) {
    return UserEntity(
      id: model.id,
      uid: model.uid,
      name: model.name,
      username: model.username,
      email: model.email,
      whatsapp: model.whatsapp,
      gender: model.gender,
      city: model.city,
      photo: model.photo,
      coverPhoto: model.coverPhoto,
      bio: model.bio,
      favoriteSport: model.favoriteSport,
      status: model.status,
      lastSeen: model.lastSeen,
      createdAt: model.createdAt,
      friendCount: model.friendCount,
      eventCount: model.eventCount,
    );
  }
}
