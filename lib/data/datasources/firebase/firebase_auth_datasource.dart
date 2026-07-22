import 'dart:io';
import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:social_haven/core/utils/image_helper.dart';
import 'package:social_haven/data/datasources/firebase/firebase_helpers.dart';
import 'package:social_haven/data/models/user_model.dart';

class FirebaseAuthDatasource {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get currentFirebaseUser => _auth.currentUser;

  Future<Map<String, dynamic>> login(String email, String password) async {
    // Sign out first to ensure clean auth state
    if (_auth.currentUser != null) {
      await _auth.signOut();
    }
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user!;
    final doc = await _firestore.collection('users').doc(user.uid).get();
    if (!doc.exists) {
      throw Exception('User data not found. Please register again.');
    }
    final userData = doc.data()!;
    userData['uid'] = user.uid;
    return {'token': user.uid, 'user': userData};
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String username,
    required String email,
    required String password,
    required String confirmPassword,
    required String whatsapp,
    required String gender,
    required String city,
    File? photoFile,
    List<int>? photoBytes,
    String? photoFileName,
  }) async {
    if (confirmPassword != password) {
      throw Exception('Passwords do not match');
    }

    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final uid = credential.user!.uid;

    final userId = await FirebaseHelpers.getNextId('users');

    String? photo;
    if (photoFile != null) {
      photo = ImageHelper.fileToBase64(photoFile);
    } else if (photoBytes != null && photoFileName != null) {
      photo = ImageHelper.bytesToBase64(
        Uint8List.fromList(photoBytes),
        photoFileName,
      );
    }

    final userData = {
      'id': userId,
      'uid': uid,
      'name': name,
      'username': username,
      'email': email,
      'whatsapp': whatsapp,
      'gender': gender,
      'city': city,
      'photo': photo,
      'favorite_sport': null,
      'status': 'online',
      'last_seen': DateTime.now().toIso8601String(),
      'created_at': DateTime.now().toIso8601String(),
      'friend_count': 0,
      'event_count': 0,
    };

    await _firestore.collection('users').doc(uid).set(userData);

    return {'token': uid, 'user': userData};
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  Future<UserModel> checkToken() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('User not authenticated');
    }
    final doc = await _firestore.collection('users').doc(user.uid).get();
    if (!doc.exists) {
      throw Exception('User data not found');
    }
    final data = doc.data()!;
    data['uid'] = user.uid;
    return UserModel.fromJson(data);
  }

  Future<void> forgotPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  Future<void> resetPassword(
    String email,
    String code,
    String newPassword,
    String confirmPassword,
  ) async {
    if (newPassword != confirmPassword) {
      throw Exception('Passwords do not match');
    }
    await _auth.confirmPasswordReset(code: code, newPassword: newPassword);
  }

  Future<void> updatePassword(String newPassword) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not authenticated');
    await user.updatePassword(newPassword);
  }
}
