import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:social_haven/data/datasources/firebase/firebase_helpers.dart';
import 'package:social_haven/data/models/event_model.dart';
import 'package:social_haven/data/models/chat_model.dart';
import 'package:social_haven/data/models/message_model.dart';
import 'package:social_haven/data/models/user_model.dart';
import 'package:social_haven/data/models/friend_request_model.dart';
import 'package:social_haven/data/models/partner_post_model.dart';
import 'package:social_haven/data/models/sport_place_model.dart';
import 'package:social_haven/data/models/notification_model.dart';
import 'package:social_haven/data/models/participant_model.dart';
import 'package:social_haven/data/models/group_chat_model.dart';

class FirebaseFirestoreDatasource {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<UserModel> getUser(String uid) async {
    try {
      final doc = await _db.collection('users').doc(uid).get();
      if (!doc.exists) {
        throw Exception('User not found');
      }
      final data = doc.data()!;
      data['uid'] = uid;
      return UserModel.fromJson(data);
    } on FirebaseException catch (e) {
      throw Exception('Failed to get user: ${e.message}');
    }
  }

  Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    try {
      await _db.collection('users').doc(uid).update(data);
    } on FirebaseException catch (e) {
      throw Exception('Failed to update user: ${e.message}');
    }
  }

  Future<List<UserModel>> searchUsers(String query) async {
    try {
      final queryUpper =
          query.substring(0, 1).toUpperCase() + query.substring(1);
      final queryLower = query.toLowerCase();

      final results = <UserModel>{};

      final nameQuery = await _db
          .collection('users')
          .where('name', isGreaterThanOrEqualTo: query)
          .where('name', isLessThanOrEqualTo: '$query\uf8ff')
          .get();
      for (final doc in nameQuery.docs) {
        final data = doc.data();
        data['uid'] = doc.id;
        results.add(UserModel.fromJson(data));
      }

      final nameUpperQuery = await _db
          .collection('users')
          .where('name', isGreaterThanOrEqualTo: queryUpper)
          .where('name', isLessThanOrEqualTo: '$queryUpper\uf8ff')
          .get();
      for (final doc in nameUpperQuery.docs) {
        final data = doc.data();
        data['uid'] = doc.id;
        results.add(UserModel.fromJson(data));
      }

      final nameLowerQuery = await _db
          .collection('users')
          .where('name', isGreaterThanOrEqualTo: queryLower)
          .where('name', isLessThanOrEqualTo: '$queryLower\uf8ff')
          .get();
      for (final doc in nameLowerQuery.docs) {
        final data = doc.data();
        data['uid'] = doc.id;
        results.add(UserModel.fromJson(data));
      }

      final usernameQuery = await _db
          .collection('users')
          .where('username', isGreaterThanOrEqualTo: query)
          .where('username', isLessThanOrEqualTo: '$query\uf8ff')
          .get();
      for (final doc in usernameQuery.docs) {
        final data = doc.data();
        data['uid'] = doc.id;
        results.add(UserModel.fromJson(data));
      }

      final usernameUpperQuery = await _db
          .collection('users')
          .where('username', isGreaterThanOrEqualTo: queryUpper)
          .where('username', isLessThanOrEqualTo: '$queryUpper\uf8ff')
          .get();
      for (final doc in usernameUpperQuery.docs) {
        final data = doc.data();
        data['uid'] = doc.id;
        results.add(UserModel.fromJson(data));
      }

      final usernameLowerQuery = await _db
          .collection('users')
          .where('username', isGreaterThanOrEqualTo: queryLower)
          .where('username', isLessThanOrEqualTo: '$queryLower\uf8ff')
          .get();
      for (final doc in usernameLowerQuery.docs) {
        final data = doc.data();
        data['uid'] = doc.id;
        results.add(UserModel.fromJson(data));
      }

      return results.toList();
    } on FirebaseException catch (e) {
      throw Exception('Failed to search users: ${e.message}');
    }
  }

  Future<void> updateUserStatus(String uid, String status) async {
    try {
      await _db.collection('users').doc(uid).update({
        'status': status,
        'last_seen': DateTime.now().toIso8601String(),
      });
    } on FirebaseException catch (e) {
      throw Exception('Failed to update user status: ${e.message}');
    }
  }

  Future<List<EventModel>> getEvents({
    String? sportType,
    int? page,
    int? limit,
    String? search,
    int? userId,
  }) async {
    try {
      var query = _db.collection('events') as Query<Map<String, dynamic>>;

      if (sportType != null) {
        // Make query robust to case/capitalization differences by
        // querying multiple likely variants using whereIn.
        final variants = <String>{};
        final trimmed = sportType.trim();
        if (trimmed.isNotEmpty) {
          variants.add(trimmed);
          variants.add(trimmed.toLowerCase());
          variants.add(trimmed.toUpperCase());
          variants.add(trimmed[0].toUpperCase() + trimmed.substring(1).toLowerCase());
        }

        final variantList = variants.toList();
        if (variantList.length == 1) {
          query = query.where('sport_type', isEqualTo: variantList.first);
        } else if (variantList.length <= 10) {
          query = query.where('sport_type', whereIn: variantList);
        } else {
          query = query.where('sport_type', isEqualTo: sportType);
        }
      }

      if (userId != null) {
        query = query.where('creator_id', isEqualTo: userId);
      }

      if (search != null) {
        query = query
            .where('title', isGreaterThanOrEqualTo: search)
            .where('title', isLessThanOrEqualTo: '$search\uf8ff');
      }

      query = query.orderBy('created_at', descending: true);

      if (limit != null) {
        query = query.limit(limit);
      }

      final snapshot = await query.get();
      var results = snapshot.docs
          .map((doc) => EventModel.fromJson(doc.data()))
          .toList();
      if (page != null && page > 1 && limit != null) {
        final skip = (page - 1) * limit;
        if (skip < results.length) {
          results = results.sublist(skip);
        } else {
          results = [];
        }
      }
      return results;
    } on FirebaseException catch (e) {
      throw Exception('Failed to get events: ${e.message}');
    }
  }

  Future<EventModel> createEvent({
    required String title,
    required String sportType,
    String? image,
    required String location,
    required double latitude,
    required double longitude,
    required String date,
    required String time,
    String? description,
    int? maxParticipants,
    int? bookingPrice,
    required int creatorId,
    required String creatorName,
    String? creatorPhoto,
  }) async {
    try {
      final eventId = await FirebaseHelpers.getNextId('events');
      final now = DateTime.now().toIso8601String();
      final eventData = {
        'id': eventId,
        'title': title,
        'sport_type': sportType,
        'image': image,
        'location': location,
        'latitude': latitude,
        'longitude': longitude,
        'event_date': date,
        'event_time': time,
        'description': description,
        'max_participants': maxParticipants,
        'booking_price': bookingPrice,
        'creator_id': creatorId,
        'creator_name': creatorName,
        'creator_photo': creatorPhoto,
        'status': 'open',
        'created_at': now,
        'participant_count': 0,
      };

      await _db
          .collection('events')
          .doc(eventId.toString())
          .set(eventData);

      return EventModel.fromJson(eventData);
    } on FirebaseException catch (e) {
      throw Exception('Failed to create event: ${e.message}');
    }
  }

  Future<EventModel> getEventDetail(int eventId) async {
    try {
      final doc =
          await _db.collection('events').doc(eventId.toString()).get();
      if (!doc.exists) {
        throw Exception('Event not found');
      }
      return EventModel.fromJson(doc.data()!);
    } on FirebaseException catch (e) {
      throw Exception('Failed to get event detail: ${e.message}');
    }
  }

  Future<void> registerEvent(
    int eventId,
    String name,
    String whatsapp, {
    required int userId,
    String? userPhoto,
  }) async {
    try {
      final eventDoc =
          await _db.collection('events').doc(eventId.toString()).get();
      if (!eventDoc.exists) {
        throw Exception('Event tidak ditemukan');
      }

      final eventData = eventDoc.data()!;

      if (eventData['status'] == 'closed') {
        throw Exception('Event sudah ditutup');
      }

      final currentCount = (eventData['participant_count'] as num?)?.toInt() ?? 0;
      final maxParticipants = (eventData['max_participants'] as num?)?.toInt() ?? 0;
      if (maxParticipants > 0 && currentCount >= maxParticipants) {
        throw Exception('Event sudah penuh');
      }

      final creatorId = eventData['creator_id'] as int?;
      if (creatorId == userId) {
        throw Exception('Anda adalah pembuat event ini');
      }

      final existingParticipants = await _db
          .collection('events')
          .doc(eventId.toString())
          .collection('participants')
          .where('user_id', isEqualTo: userId)
          .limit(1)
          .get();

      if (existingParticipants.docs.isNotEmpty) {
        final existingStatus =
            existingParticipants.docs.first.data()['status'] as String?;
        if (existingStatus == 'pending') {
          throw Exception('Permintaan Anda masih menunggu persetujuan');
        }
        if (existingStatus == 'accepted') {
          throw Exception('Anda sudah terdaftar di event ini');
        }
      }

      final participantId = await FirebaseHelpers.getNextId('participants');
      final now = DateTime.now().toIso8601String();
      final participantData = {
        'id': participantId,
        'event_id': eventId,
        'user_id': userId,
        'name': name,
        'whatsapp': whatsapp,
        'user_photo': userPhoto,
        'status': 'pending',
        'registered_at': now,
      };

      await _db
          .collection('events')
          .doc(eventId.toString())
          .collection('participants')
          .doc(participantId.toString())
          .set(participantData);

      if (creatorId != null && creatorId != userId) {
        final notifId = await FirebaseHelpers.getNextId('notifications');
        await _db
            .collection('notifications')
            .doc(notifId.toString())
            .set({
          'id': notifId,
          'user_id': creatorId,
          'sender_id': userId,
          'sender_name': name,
          'type': 'event',
          'title': 'Permintaan Bergabung',
          'body': '$name ingin bergabung ke ${eventData['title'] ?? 'event'}',
          'is_read': false,
          'event_id': eventId,
          'created_at': now,
        });
      }
    } on FirebaseException catch (e) {
      throw Exception('Gagal mendaftar event: ${e.message}');
    }
  }

  Future<void> closeEvent(int eventId) async {
    try {
      await _db.collection('events').doc(eventId.toString()).update({
        'status': 'closed',
      });
    } on FirebaseException catch (e) {
      throw Exception('Failed to close event: ${e.message}');
    }
  }

  Future<EventModel> updateEvent({
    required int eventId,
    required String title,
    required String sportType,
    String? image,
    required String location,
    required double latitude,
    required double longitude,
    required String date,
    required String time,
    String? description,
    int? maxParticipants,
    int? bookingPrice,
  }) async {
    try {
      final eventRef = _db.collection('events').doc(eventId.toString());
      final updateData = {
        'title': title,
        'sport_type': sportType,
        'image': image,
        'location': location,
        'latitude': latitude,
        'longitude': longitude,
        'event_date': date,
        'event_time': time,
        'description': description,
        'max_participants': maxParticipants,
        'booking_price': bookingPrice,
      };

      await eventRef.update(updateData);

      final updated = await eventRef.get();
      return EventModel.fromJson(updated.data()!);
    } on FirebaseException catch (e) {
      throw Exception('Failed to update event: ${e.message}');
    }
  }

  Future<void> deleteEvent(int eventId) async {
    try {
      final eventRef = _db.collection('events').doc(eventId.toString());

      final participantsSnapshot =
          await eventRef.collection('participants').get();
      for (final participant in participantsSnapshot.docs) {
        await participant.reference.delete();
      }

      await eventRef.delete();
    } on FirebaseException catch (e) {
      throw Exception('Failed to delete event: ${e.message}');
    }
  }

  Future<List<ParticipantModel>> getEventParticipants(int eventId) async {
    try {
      final snapshot = await _db
          .collection('events')
          .doc(eventId.toString())
          .collection('participants')
          .get();
      return snapshot.docs
          .map((doc) => ParticipantModel.fromJson(doc.data()))
          .toList();
    } on FirebaseException catch (e) {
      throw Exception('Failed to get event participants: ${e.message}');
    }
  }

  Future<bool> isUserRegistered(int eventId, int userId) async {
    try {
      final snapshot = await _db
          .collection('events')
          .doc(eventId.toString())
          .collection('participants')
          .where('user_id', isEqualTo: userId)
          .get();
      return snapshot.docs.isNotEmpty;
    } on FirebaseException catch (e) {
      throw Exception('Failed to check registration: ${e.message}');
    }
  }

  Future<List<ParticipantModel>> getAcceptedParticipants(int eventId) async {
    try {
      final snapshot = await _db
          .collection('events')
          .doc(eventId.toString())
          .collection('participants')
          .where('status', isEqualTo: 'accepted')
          .get();
      return snapshot.docs
          .map((doc) => ParticipantModel.fromJson(doc.data()))
          .toList();
    } on FirebaseException catch (e) {
      throw Exception('Failed to get accepted participants: ${e.message}');
    }
  }

  Future<List<ParticipantModel>> getPendingParticipants(int eventId) async {
    try {
      // Ambil semua peserta dengan status 'pending' tanpa orderBy untuk
      // menghindari requirement composite index dari Firestore.
      final snapshot = await _db
          .collection('events')
          .doc(eventId.toString())
          .collection('participants')
          .where('status', isEqualTo: 'pending')
          .get();

      final results = snapshot.docs
          .map((doc) => ParticipantModel.fromJson(doc.data()))
          .toList();

      // Urutkan di sisi klien berdasarkan registered_at (descending)
      results.sort((a, b) {
        final aTime = a.registeredAt != null
            ? DateTime.tryParse(a.registeredAt!)
            : null;
        final bTime = b.registeredAt != null
            ? DateTime.tryParse(b.registeredAt!)
            : null;
        if (aTime == null && bTime == null) return 0;
        if (aTime == null) return 1;
        if (bTime == null) return -1;
        return bTime.compareTo(aTime);
      });

      return results;
    } on FirebaseException catch (e) {
      throw Exception('Failed to get pending participants: ${e.message}');
    }
  }

  Future<void> approveParticipant(int eventId, int participantId) async {
    try {
      final now = DateTime.now().toIso8601String();
      final participantRef = _db
          .collection('events')
          .doc(eventId.toString())
          .collection('participants')
          .doc(participantId.toString());

      final participantDoc = await participantRef.get();
      if (!participantDoc.exists) {
        throw Exception('Partisipan tidak ditemukan');
      }

      final eventDoc =
          await _db.collection('events').doc(eventId.toString()).get();
      if (!eventDoc.exists) {
        throw Exception('Event tidak ditemukan');
      }
      final eventData = eventDoc.data()!;
      final currentCount =
          (eventData['participant_count'] as num?)?.toInt() ?? 0;
      final maxParticipants =
          (eventData['max_participants'] as num?)?.toInt() ?? 0;
      if (maxParticipants > 0 && currentCount >= maxParticipants) {
        throw Exception('Event sudah penuh, tidak dapat menyetujui lebih banyak peserta');
      }

      final participantData = participantDoc.data()!;
      final userId = participantData['user_id'] as int?;

      await participantRef.update({'status': 'accepted'});

      await _db.collection('events').doc(eventId.toString()).update({
        'participant_count': FieldValue.increment(1),
      });

      if (userId != null && userId > 0) {
        final eventDoc =
            await _db.collection('events').doc(eventId.toString()).get();
        final eventTitle =
            eventDoc.exists ? (eventDoc.data()!['title'] ?? 'Event') : 'Event';

        final notifId = await FirebaseHelpers.getNextId('notifications');
        await _db
            .collection('notifications')
            .doc(notifId.toString())
            .set({
          'id': notifId,
          'user_id': userId,
          'sender_id': 0,
          'sender_name': 'System',
          'type': 'event',
          'title': 'Disetujui',
          'body': 'Permintaan bergabung ke "$eventTitle" telah disetujui!',
          'is_read': false,
          'event_id': eventId,
          'created_at': now,
        });
      }
    } on FirebaseException catch (e) {
      throw Exception('Failed to approve participant: ${e.message}');
    }
  }

  Future<void> rejectParticipant(int eventId, int participantId) async {
    try {
      final now = DateTime.now().toIso8601String();
      final participantRef = _db
          .collection('events')
          .doc(eventId.toString())
          .collection('participants')
          .doc(participantId.toString());

      final participantDoc = await participantRef.get();
      if (!participantDoc.exists) {
        throw Exception('Participant not found');
      }

      final participantData = participantDoc.data()!;
      final userId = participantData['user_id'] as int?;

      await participantRef.update({'status': 'rejected'});

      if (userId != null && userId > 0) {
        final eventDoc =
            await _db.collection('events').doc(eventId.toString()).get();
        final eventTitle =
            eventDoc.exists ? (eventDoc.data()!['title'] ?? 'Event') : 'Event';

        final notifId = await FirebaseHelpers.getNextId('notifications');
        await _db
            .collection('notifications')
            .doc(notifId.toString())
            .set({
          'id': notifId,
          'user_id': userId,
          'sender_id': 0,
          'sender_name': 'System',
          'type': 'event',
          'title': 'Ditolak',
          'body': 'Permintaan bergabung ke "$eventTitle" ditolak.',
          'is_read': false,
          'event_id': eventId,
          'created_at': now,
        });
      }
    } on FirebaseException catch (e) {
      throw Exception('Failed to reject participant: ${e.message}');
    }
  }

  Future<int> getOrCreateChat(int userId1, int userId2) async {
    try {
      final chatQuery1 = await _db
          .collection('chats')
          .where('sender_id', isEqualTo: userId1)
          .where('receiver_id', isEqualTo: userId2)
          .limit(1)
          .get();

      if (chatQuery1.docs.isNotEmpty) {
        return chatQuery1.docs.first.data()['id'] as int;
      }

      final chatQuery2 = await _db
          .collection('chats')
          .where('sender_id', isEqualTo: userId2)
          .where('receiver_id', isEqualTo: userId1)
          .limit(1)
          .get();

      if (chatQuery2.docs.isNotEmpty) {
        return chatQuery2.docs.first.data()['id'] as int;
      }

      final chatId = await FirebaseHelpers.getNextId('chats');
      final now = DateTime.now().toIso8601String();

      Map<String, dynamic>? otherUserData;
      try {
        final receiverSnapshot = await _db
            .collection('users')
            .where('id', isEqualTo: userId2)
            .limit(1)
            .get();
        if (receiverSnapshot.docs.isNotEmpty) {
          otherUserData = receiverSnapshot.docs.first.data();
        }
      } catch (_) {}

      final chatData = {
        'id': chatId,
        'sender_id': userId1,
        'receiver_id': userId2,
        'last_message': '',
        'last_time': now,
        'last_sender_id': userId1,
        'created_at': now,
        'other_user': otherUserData,
      };

      await _db.collection('chats').doc(chatId.toString()).set(chatData);
      return chatId;
    } on FirebaseException catch (e) {
      throw Exception('Failed to get or create chat: ${e.message}');
    }
  }

  Future<Map<String, dynamic>> sendMessage(
    int chatId,
    int senderId,
    int receiverId, {
    String? text,
    String? image,
    String? senderName,
  }) async {
    try {
      int targetChatId = chatId;

      if (chatId == 0) {
        targetChatId = await getOrCreateChat(senderId, receiverId);
      }

      final messageId = await FirebaseHelpers.getNextId('messages');
      final now = DateTime.now().toIso8601String();
      final messageData = {
        'id': messageId,
        'chat_id': targetChatId,
        'sender_id': senderId,
        'text': text,
        'image': image,
        'is_read': false,
        'timestamp': now,
      };

      await _db
          .collection('chats')
          .doc(targetChatId.toString())
          .collection('messages')
          .doc(messageId.toString())
          .set(messageData);

      await _db.collection('chats').doc(targetChatId.toString()).update({
        'last_message': text ?? image ?? '[Image]',
        'last_time': now,
        'last_sender_id': senderId,
      });

      try {
        final notifId = await FirebaseHelpers.getNextId('notifications');
        await _db
            .collection('notifications')
            .doc(notifId.toString())
            .set({
          'id': notifId,
          'user_id': receiverId,
          'sender_id': senderId,
          'sender_name': senderName,
          'type': 'chat',
          'title': 'Pesan Baru',
          'body': text ?? (image != null ? '[Gambar]' : ''),
          'is_read': false,
          'created_at': now,
        });
      } catch (_) {}

      return {
        'chat_id': targetChatId,
        'message': MessageModel.fromJson(messageData),
      };
    } on FirebaseException catch (e) {
      throw Exception('Failed to send message: ${e.message}');
    }
  }

  Future<List<ChatModel>> getChatList(int userId) async {
    try {
      final chatMap = <int, ChatModel>{};

      final query1 = await _db
          .collection('chats')
          .where('sender_id', isEqualTo: userId)
          .get();

      for (final doc in query1.docs) {
        final data = doc.data();
        final chatId = data['id'] as int;
        chatMap[chatId] = ChatModel.fromJson(data);
      }

      final query2 = await _db
          .collection('chats')
          .where('receiver_id', isEqualTo: userId)
          .get();

      for (final doc in query2.docs) {
        final data = doc.data();
        final chatId = data['id'] as int;
        if (!chatMap.containsKey(chatId)) {
          chatMap[chatId] = ChatModel.fromJson(data);
        }
      }

      final chats = chatMap.values.toList();
      chats.sort((a, b) {
        if (a.lastTime == null && b.lastTime == null) return 0;
        if (a.lastTime == null) return 1;
        if (b.lastTime == null) return -1;
        return b.lastTime!.compareTo(a.lastTime!);
      });

      return chats;
    } on FirebaseException catch (e) {
      throw Exception('Failed to get chat list: ${e.message}');
    }
  }

  Future<Map<String, dynamic>> getMessages(int chatId,
      {int page = 1, int limit = 50}) async {
    try {
      var query = _db
          .collection('chats')
          .doc(chatId.toString())
          .collection('messages')
          .orderBy('timestamp', descending: true)
          .limit(limit + 1);

      final snapshot = await query.get();
      var messages = snapshot.docs
          .map((doc) => MessageModel.fromJson(doc.data()))
          .toList();
      if (page > 1) {
        final skip = (page - 1) * limit;
        if (skip < messages.length) {
          messages = messages.sublist(skip);
        } else {
          messages = [];
        }
      } else {
        messages = messages.take(limit).toList();
      }

      final hasMore = snapshot.docs.length > limit;

      return {
        'messages': messages,
        'has_more': hasMore,
      };
    } on FirebaseException catch (e) {
      throw Exception('Failed to get messages: ${e.message}');
    }
  }

  Stream<List<MessageModel>> streamMessages(int chatId) {
    try {
      return _db
          .collection('chats')
          .doc(chatId.toString())
          .collection('messages')
          .orderBy('timestamp', descending: false)
          .snapshots()
          .map((snap) =>
              snap.docs.map((d) => MessageModel.fromJson(d.data())).toList());
    } on FirebaseException {
      return Stream<List<MessageModel>>.value([]);
    }
  }

  Stream<List<ChatModel>> streamChatList(int userId) {
    final controller = StreamController<List<ChatModel>>();

    try {
      final Map<int, ChatModel> chatMap = {};

      void emit() {
        final list = chatMap.values.toList();
        list.sort((a, b) {
          if (a.lastTime == null && b.lastTime == null) return 0;
          if (a.lastTime == null) return 1;
          if (b.lastTime == null) return -1;
          return b.lastTime!.compareTo(a.lastTime!);
        });
        controller.add(list);
      }

      final sub1 = _db
          .collection('chats')
          .where('sender_id', isEqualTo: userId)
          .snapshots()
          .listen((snap) {
        for (final doc in snap.docs) {
          final data = doc.data();
          final chatId = data['id'] as int;
          chatMap[chatId] = ChatModel.fromJson(data);
        }
        emit();
      }, onError: (_) {});

      final sub2 = _db
          .collection('chats')
          .where('receiver_id', isEqualTo: userId)
          .snapshots()
          .listen((snap) {
        for (final doc in snap.docs) {
          final data = doc.data();
          final chatId = data['id'] as int;
          chatMap[chatId] = ChatModel.fromJson(data);
        }
        emit();
      }, onError: (_) {});

      controller.onCancel = () async {
        await sub1.cancel();
        await sub2.cancel();
      };

      return controller.stream;
    } on FirebaseException {
      return Stream<List<ChatModel>>.value([]);
    }
  }

  Future<void> markMessageRead(int chatId, int messageId) async {
    try {
      final msgRef = _db
          .collection('chats')
          .doc(chatId.toString())
          .collection('messages')
          .doc(messageId.toString());
      await msgRef.update({'is_read': true});
    } on FirebaseException catch (e) {
      throw Exception('Failed to mark message read: ${e.message}');
    }
  }

  Future<void> setTypingStatus(int chatId, int userId, bool isTyping) async {
    try {
      final docRef = _db
          .collection('chats')
          .doc(chatId.toString())
          .collection('typing')
          .doc(userId.toString());
      await docRef.set({
        'user_id': userId,
        'is_typing': isTyping,
        'updated_at': DateTime.now().toIso8601String(),
      });
    } on FirebaseException catch (e) {
      throw Exception('Failed to set typing status: ${e.message}');
    }
  }

  Stream<Map<int, bool>> streamTypingStatus(int chatId) {
    try {
      return _db
          .collection('chats')
          .doc(chatId.toString())
          .collection('typing')
          .snapshots()
          .map((snap) {
        final map = <int, bool>{};
        for (final doc in snap.docs) {
          final d = doc.data();
          final uid =
              d['user_id'] is int ? d['user_id'] : int.parse(d['user_id'].toString());
          map[uid] = d['is_typing'] == true;
        }
        return map;
      });
    } on FirebaseException {
      return Stream<Map<int, bool>>.value({});
    }
  }

  Future<void> sendFriendRequest(int senderId, int receiverId) async {
    try {
      final existingQuery = await _db
          .collection('friend_requests')
          .where('sender_id', isEqualTo: senderId)
          .where('receiver_id', isEqualTo: receiverId)
          .where('status', isEqualTo: 'pending')
          .limit(1)
          .get();

      if (existingQuery.docs.isNotEmpty) {
        throw Exception('Friend request already sent');
      }

      final reverseQuery = await _db
          .collection('friend_requests')
          .where('sender_id', isEqualTo: receiverId)
          .where('receiver_id', isEqualTo: senderId)
          .where('status', isEqualTo: 'pending')
          .limit(1)
          .get();

      if (reverseQuery.docs.isNotEmpty) {
        throw Exception('User telah mengirim permintaan pertemanan');
      }

      final requestId = await FirebaseHelpers.getNextId('friend_requests');
      final now = DateTime.now().toIso8601String();
      final requestData = {
        'id': requestId,
        'sender_id': senderId,
        'receiver_id': receiverId,
        'status': 'pending',
        'created_at': now,
      };

      await _db
          .collection('friend_requests')
          .doc(requestId.toString())
          .set(requestData);
    } on FirebaseException catch (e) {
      throw Exception('Failed to send friend request: ${e.message}');
    }
  }

  Future<void> unfriend(int userId, int friendId) async {
    try {
      final userSnapshot = await _db
          .collection('users')
          .where('id', isEqualTo: userId)
          .limit(1)
          .get();
      final friendSnapshot = await _db
          .collection('users')
          .where('id', isEqualTo: friendId)
          .limit(1)
          .get();

      final batch = _db.batch();

      if (userSnapshot.docs.isNotEmpty) {
        final userRef = userSnapshot.docs.first.reference;
        final userData = userSnapshot.docs.first.data();
        final currentFriendCount =
            (userData['friend_count'] as num?)?.toInt() ?? 0;
        batch.update(userRef, {
          'friends': FieldValue.arrayRemove([friendId]),
          'friend_count': (currentFriendCount - 1).clamp(0, 999999),
        });
      }
      if (friendSnapshot.docs.isNotEmpty) {
        final friendRef = friendSnapshot.docs.first.reference;
        final friendData = friendSnapshot.docs.first.data();
        final currentFriendCount =
            (friendData['friend_count'] as num?)?.toInt() ?? 0;
        batch.update(friendRef, {
          'friends': FieldValue.arrayRemove([userId]),
          'friend_count': (currentFriendCount - 1).clamp(0, 999999),
        });
      }

      await batch.commit();
    } on FirebaseException catch (e) {
      throw Exception('Failed to unfriend: ${e.message}');
    }
  }

  Future<void> handleFriendRequest(int requestId, String action) async {
    try {
      final requestRef =
          _db.collection('friend_requests').doc(requestId.toString());
      final requestDoc = await requestRef.get();

      if (!requestDoc.exists) {
        throw Exception('Friend request not found');
      }

      final requestData = requestDoc.data()!;
      final senderId = requestData['sender_id'] as int;
      final receiverId = requestData['receiver_id'] as int;

      await requestRef.update({'status': action});

      if (action == 'accepted') {
        final senderSnapshot = await _db
            .collection('users')
            .where('id', isEqualTo: senderId)
            .limit(1)
            .get();
        final receiverSnapshot = await _db
            .collection('users')
            .where('id', isEqualTo: receiverId)
            .limit(1)
            .get();

        if (senderSnapshot.docs.isNotEmpty) {
          await senderSnapshot.docs.first.reference.update({
            'friends': FieldValue.arrayUnion([receiverId]),
            'friend_count': FieldValue.increment(1),
          });
        }
        if (receiverSnapshot.docs.isNotEmpty) {
          await receiverSnapshot.docs.first.reference.update({
            'friends': FieldValue.arrayUnion([senderId]),
            'friend_count': FieldValue.increment(1),
          });
        }
      }
    } on FirebaseException catch (e) {
      throw Exception('Failed to handle friend request: ${e.message}');
    }
  }

  Future<List<UserModel>> getFriends(int userId) async {
    try {
      final userSnapshot = await _db
          .collection('users')
          .where('id', isEqualTo: userId)
          .limit(1)
          .get();
      if (userSnapshot.docs.isEmpty) {
        throw Exception('User not found');
      }

      final friendIds =
          List<int>.from(userSnapshot.docs.first.data()['friends'] ?? []);
      if (friendIds.isEmpty) {
        return [];
      }

      final friends = <UserModel>[];
      for (final friendId in friendIds) {
        try {
          final friendSnapshot = await _db
              .collection('users')
              .where('id', isEqualTo: friendId)
              .limit(1)
              .get();
          if (friendSnapshot.docs.isNotEmpty) {
            final data = friendSnapshot.docs.first.data();
            data['uid'] = friendSnapshot.docs.first.id;
            friends.add(UserModel.fromJson(data));
          }
        } catch (_) {}
      }

      return friends;
    } on FirebaseException catch (e) {
      throw Exception('Failed to get friends: ${e.message}');
    }
  }

  Future<Map<String, List<FriendRequestModel>>> getFriendRequests(
      int userId) async {
    try {
      final incomingSnapshot = await _db
          .collection('friend_requests')
          .where('receiver_id', isEqualTo: userId)
          .where('status', isEqualTo: 'pending')
          .get();

      final incoming = <FriendRequestModel>[];
      for (final doc in incomingSnapshot.docs) {
        final data = doc.data();
        final req = FriendRequestModel.fromJson(data);
        final senderData = await _getUserById(req.senderId);
        incoming.add(req.copyWith(
          sender: senderData != null ? UserModel.fromJson(senderData) : null,
        ));
      }
      incoming
          .sort((a, b) => (b.createdAt ?? '').compareTo(a.createdAt ?? ''));

      final outgoingSnapshot = await _db
          .collection('friend_requests')
          .where('sender_id', isEqualTo: userId)
          .where('status', isEqualTo: 'pending')
          .get();

      final outgoing = <FriendRequestModel>[];
      for (final doc in outgoingSnapshot.docs) {
        final data = doc.data();
        final req = FriendRequestModel.fromJson(data);
        final receiverData = await _getUserById(req.receiverId);
        outgoing.add(req.copyWith(
          receiver:
              receiverData != null ? UserModel.fromJson(receiverData) : null,
        ));
      }
      outgoing
          .sort((a, b) => (b.createdAt ?? '').compareTo(a.createdAt ?? ''));

      return {
        'incoming': incoming,
        'outgoing': outgoing,
      };
    } on FirebaseException catch (e) {
      throw Exception('Failed to get friend requests: ${e.message}');
    }
  }

  Future<Map<String, dynamic>?> _getUserById(int userId) async {
    try {
      final snapshot = await _db
          .collection('users')
          .where('id', isEqualTo: userId)
          .limit(1)
          .get();
      if (snapshot.docs.isNotEmpty) {
        final data = snapshot.docs.first.data();
        data['uid'] = snapshot.docs.first.id;
        return data;
      }
    } catch (_) {}
    return null;
  }

  Future<PartnerPostModel> createPartnerPost({
    required int userId,
    required String sportType,
    required String location,
    required double latitude,
    required double longitude,
    required String date,
    required String time,
    String? description,
    String? userName,
    String? userPhoto,
    String? userCity,
    String? userFavoriteSport,
  }) async {
    try {
      final postId = await FirebaseHelpers.getNextId('partner_posts');
      final now = DateTime.now().toIso8601String();
      final postData = {
        'id': postId,
        'user_id': userId,
        'sport_type': sportType,
        'location': location,
        'latitude': latitude,
        'longitude': longitude,
        'post_date': date,
        'post_time': time,
        'description': description,
        'status': 'open',
        'created_at': now,
        'user_name': userName,
        'user_photo': userPhoto,
        'user_city': userCity,
        'user_favorite_sport': userFavoriteSport,
      };

      await _db
          .collection('partner_posts')
          .doc(postId.toString())
          .set(postData);

      return PartnerPostModel.fromJson(postData);
    } on FirebaseException catch (e) {
      throw Exception('Failed to create partner post: ${e.message}');
    }
  }

  Future<List<PartnerPostModel>> getPartnerPosts({
    String? sportType,
    int? page,
    int? limit,
  }) async {
    try {
      var query =
          _db.collection('partner_posts') as Query<Map<String, dynamic>>;

      if (sportType != null) {
        query = query.where('sport_type', isEqualTo: sportType);
      }

      query = query.orderBy('created_at', descending: true);

      if (limit != null) {
        query = query.limit(limit);
      }

      final snapshot = await query.get();
      var results = snapshot.docs
          .map((doc) => PartnerPostModel.fromJson(doc.data()))
          .toList();
      if (page != null && page > 1 && limit != null) {
        final skip = (page - 1) * limit;
        if (skip < results.length) {
          results = results.sublist(skip);
        } else {
          results = [];
        }
      }
      return results;
    } on FirebaseException catch (e) {
      throw Exception('Failed to get partner posts: ${e.message}');
    }
  }

  Future<SportPlaceModel> createPlace({
    required int userId,
    required String name,
    required String sportType,
    String? image,
    required String address,
    double? latitude,
    double? longitude,
    String? mapLink,
    int? bookingPrice,
    String? description,
    String? placeId,
    double? rating,
    int? userRatingsTotal,
  }) async {
    try {
      final newId = await FirebaseHelpers.getNextId('sport_places');
      final now = DateTime.now().toIso8601String();
      final placeData = {
        'id': newId,
        'user_id': userId,
        'name': name,
        'sport_type': sportType,
        'image': image,
        'address': address,
        'latitude': latitude,
        'longitude': longitude,
        'map_link': mapLink,
        'booking_price': bookingPrice,
        'description': description,
        'place_id': placeId,
        'rating': rating ?? 0.0,
        'user_ratings_total': userRatingsTotal,
        'created_at': now,
      };

      await _db
          .collection('sport_places')
          .doc(newId.toString())
          .set(placeData);

      return SportPlaceModel.fromJson(placeData);
    } on FirebaseException catch (e) {
      throw Exception('Failed to create place: ${e.message}');
    }
  }

  Future<List<SportPlaceModel>> getPlaces({
    String? sportType,
    double? lat,
    double? lng,
    String? search,
  }) async {
    try {
      var query =
          _db.collection('sport_places') as Query<Map<String, dynamic>>;

      if (sportType != null) {
        query = query.where('sport_type', isEqualTo: sportType);
      }

      if (search != null) {
        query = query
            .where('name', isGreaterThanOrEqualTo: search)
            .where('name', isLessThanOrEqualTo: '$search\uf8ff');
      }

      query = query.orderBy('created_at', descending: true);

      final snapshot = await query.get();
      return snapshot.docs
          .map((doc) => SportPlaceModel.fromJson(doc.data()))
          .toList();
    } on FirebaseException catch (e) {
      throw Exception('Failed to get places: ${e.message}');
    }
  }

  Future<SportPlaceModel> getPlaceById(int placeId) async {
    try {
      final doc =
          await _db.collection('sport_places').doc(placeId.toString()).get();
      if (!doc.exists) throw Exception('Place not found');
      return SportPlaceModel.fromJson(doc.data()!);
    } on FirebaseException catch (e) {
      throw Exception('Failed to get place: ${e.message}');
    }
  }

  Future<void> updatePlace(int placeId, Map<String, dynamic> data) async {
    try {
      await _db
          .collection('sport_places')
          .doc(placeId.toString())
          .update(data);
    } on FirebaseException catch (e) {
      throw Exception('Failed to update place: ${e.message}');
    }
  }

  Future<void> deletePlace(int placeId) async {
    try {
      final ratingsSnap = await _db
          .collection('sport_places')
          .doc(placeId.toString())
          .collection('ratings')
          .get();
      for (final doc in ratingsSnap.docs) {
        await doc.reference.delete();
      }
      await _db.collection('sport_places').doc(placeId.toString()).delete();
    } on FirebaseException catch (e) {
      throw Exception('Failed to delete place: ${e.message}');
    }
  }

  Future<void> addRating(
      int placeId, int userId, String userName, double rating,
      String? review) async {
    try {
      final now = DateTime.now().toIso8601String();
      await _db
          .collection('sport_places')
          .doc(placeId.toString())
          .collection('ratings')
          .doc(userId.toString())
          .set({
        'user_id': userId,
        'user_name': userName,
        'rating': rating,
        'review': review,
        'created_at': now,
      });

      final ratingsSnap = await _db
          .collection('sport_places')
          .doc(placeId.toString())
          .collection('ratings')
          .get();
      double total = 0;
      for (final doc in ratingsSnap.docs) {
        total += (doc.data()['rating'] as num?)?.toDouble() ?? 0;
      }
      final avg =
          ratingsSnap.docs.isEmpty ? 0.0 : total / ratingsSnap.docs.length;

      await _db.collection('sport_places').doc(placeId.toString()).update({
        'rating': avg,
        'user_ratings_total': ratingsSnap.docs.length,
      });
    } on FirebaseException catch (e) {
      throw Exception('Failed to add rating: ${e.message}');
    }
  }

  Future<List<Map<String, dynamic>>> getPlaceRatings(int placeId) async {
    try {
      final snapshot = await _db
          .collection('sport_places')
          .doc(placeId.toString())
          .collection('ratings')
          .orderBy('created_at', descending: true)
          .get();
      return snapshot.docs.map((doc) => doc.data()).toList();
    } on FirebaseException catch (e) {
      throw Exception('Failed to get ratings: ${e.message}');
    }
  }

  Future<List<NotificationModel>> getNotifications(int userId) async {
    try {
      final snapshot = await _db
          .collection('notifications')
          .where('user_id', isEqualTo: userId)
          .get();

      return snapshot.docs
          .map((doc) => NotificationModel.fromJson(doc.data()))
          .toList();
    } on FirebaseException catch (e) {
      throw Exception('Failed to get notifications: ${e.message}');
    }
  }

  Stream<List<NotificationModel>> streamNotifications(int userId) {
    try {
      return _db
          .collection('notifications')
          .where('user_id', isEqualTo: userId)
          .snapshots()
          .map((snap) => snap.docs
              .map((doc) => NotificationModel.fromJson(doc.data()))
              .toList());
    } on FirebaseException {
      return Stream<List<NotificationModel>>.value([]);
    }
  }

  Future<void> markNotificationRead(int notificationId) async {
    try {
      final docRef =
          _db.collection('notifications').doc(notificationId.toString());
      await docRef.update({'is_read': true});
    } on FirebaseException catch (e) {
      throw Exception('Failed to mark notification read: ${e.message}');
    }
  }

  // ─── Group Chat ──────────────────────────────────────────────

  Future<GroupChatModel> createGroupChat({
    required String name,
    required String? sportType,
    required int creatorId,
    required String creatorName,
    required List<int> memberIds,
    bool isPublic = false,
    String joinMode = 'direct',
  }) async {
    try {
      final groupId = await FirebaseHelpers.getNextId('group_chats');
      final now = DateTime.now().toIso8601String();
      final allMemberIds = {creatorId, ...memberIds}.toList();

      final groupData = {
        'id': groupId,
        'name': name,
        'sport_type': sportType,
        'creator_id': creatorId,
        'creator_name': creatorName,
        'member_ids': allMemberIds,
        'member_count': allMemberIds.length,
        'last_message': '',
        'last_time': now,
        'last_sender_id': creatorId,
        'created_at': now,
        'is_public': isPublic,
        'join_mode': joinMode,
      };

      await _db
          .collection('group_chats')
          .doc(groupId.toString())
          .set(groupData);

      return GroupChatModel.fromJson(groupData);
    } on FirebaseException catch (e) {
      throw Exception('Gagal membuat grup: ${e.message}');
    }
  }

  Future<List<GroupChatModel>> getGroupChats(int userId) async {
    try {
      final snapshot = await _db
          .collection('group_chats')
          .where('member_ids', arrayContains: userId)
          .get();

      final groups = snapshot.docs
          .map((doc) => GroupChatModel.fromJson(doc.data()))
          .toList();

      groups.sort((a, b) {
        if (a.lastTime == null && b.lastTime == null) return 0;
        if (a.lastTime == null) return 1;
        if (b.lastTime == null) return -1;
        return b.lastTime!.compareTo(a.lastTime!);
      });

      return groups;
    } on FirebaseException catch (e) {
      throw Exception('Gagal memuat grup chat: ${e.message}');
    }
  }

  Future<void> sendGroupMessage(
    int groupId,
    int senderId, {
    String? text,
    String? image,
  }) async {
    try {
      final messageId = await FirebaseHelpers.getNextId('group_messages');
      final now = DateTime.now().toIso8601String();
      final messageData = {
        'id': messageId,
        'chat_id': groupId,
        'sender_id': senderId,
        'text': text,
        'image': image,
        'is_read': false,
        'timestamp': now,
      };

      await _db
          .collection('group_chats')
          .doc(groupId.toString())
          .collection('messages')
          .doc(messageId.toString())
          .set(messageData);

      await _db.collection('group_chats').doc(groupId.toString()).update({
        'last_message': text ?? image ?? '[Gambar]',
        'last_time': now,
        'last_sender_id': senderId,
      });
    } on FirebaseException catch (e) {
      throw Exception('Gagal mengirim pesan: ${e.message}');
    }
  }

  Stream<List<MessageModel>> streamGroupMessages(int groupId) {
    try {
      return _db
          .collection('group_chats')
          .doc(groupId.toString())
          .collection('messages')
          .orderBy('timestamp', descending: false)
          .snapshots()
          .map((snap) =>
              snap.docs.map((d) => MessageModel.fromJson(d.data())).toList());
    } on FirebaseException {
      return Stream<List<MessageModel>>.value([]);
    }
  }

  Future<void> joinGroup(int groupId, int userId) async {
    try {
      await _db.collection('group_chats').doc(groupId.toString()).update({
        'member_ids': FieldValue.arrayUnion([userId]),
        'member_count': FieldValue.increment(1),
      });
    } on FirebaseException catch (e) {
      throw Exception('Gagal bergabung ke grup: ${e.message}');
    }
  }

  Future<void> leaveGroup(int groupId, int userId) async {
    try {
      await _db.collection('group_chats').doc(groupId.toString()).update({
        'member_ids': FieldValue.arrayRemove([userId]),
        'member_count': FieldValue.increment(-1),
      });
    } on FirebaseException catch (e) {
      throw Exception('Gagal keluar dari grup: ${e.message}');
    }
  }

  Future<void> deleteGroup(int groupId) async {
    try {
      final messagesSnapshot = await _db
          .collection('group_chats')
          .doc(groupId.toString())
          .collection('messages')
          .get();
      for (final doc in messagesSnapshot.docs) {
        await doc.reference.delete();
      }
      await _db.collection('group_chats').doc(groupId.toString()).delete();
    } on FirebaseException catch (e) {
      throw Exception('Gagal menghapus grup: ${e.message}');
    }
  }

  // ─── Community / Public Groups ─────────────────────────────────

  Future<List<GroupChatModel>> getPublicGroups() async {
    try {
      final snapshot = await _db
          .collection('group_chats')
          .where('is_public', isEqualTo: true)
          .get();

      return snapshot.docs
          .map((doc) => GroupChatModel.fromJson(doc.data()))
          .toList();
    } on FirebaseException catch (e) {
      throw Exception('Gagal memuat grup publik: ${e.message}');
    }
  }

  Future<bool> hasPendingRequest(int groupId, int userId) async {
    try {
      final snapshot = await _db
          .collection('group_join_requests')
          .where('group_id', isEqualTo: groupId)
          .where('user_id', isEqualTo: userId)
          .where('status', isEqualTo: 'pending')
          .get();
      return snapshot.docs.isNotEmpty;
    } on FirebaseException {
      return false;
    }
  }

  Future<void> requestJoinGroup(
    int groupId,
    int userId,
    String userName,
  ) async {
    try {
      final requestId = await FirebaseHelpers.getNextId('group_join_requests');
      await _db
          .collection('group_join_requests')
          .doc(requestId.toString())
          .set({
        'id': requestId,
        'group_id': groupId,
        'user_id': userId,
        'user_name': userName,
        'status': 'pending',
        'created_at': DateTime.now().toIso8601String(),
      });
    } on FirebaseException catch (e) {
      throw Exception('Gagal mengirim permintaan: ${e.message}');
    }
  }

  Future<void> joinGroupDirectly(int groupId, int userId) async {
    try {
      await _db.collection('group_chats').doc(groupId.toString()).update({
        'member_ids': FieldValue.arrayUnion([userId]),
        'member_count': FieldValue.increment(1),
      });
    } on FirebaseException catch (e) {
      throw Exception('Gagal bergabung ke grup: ${e.message}');
    }
  }

  Future<List<Map<String, dynamic>>> getJoinRequests(int groupId) async {
    try {
      final snapshot = await _db
          .collection('group_join_requests')
          .where('group_id', isEqualTo: groupId)
          .where('status', isEqualTo: 'pending')
          .get();

      return snapshot.docs.map((doc) => doc.data()).toList();
    } on FirebaseException catch (e) {
      throw Exception('Gagal memuat permintaan: ${e.message}');
    }
  }

  Future<void> approveJoinRequest(int groupId, int userId) async {
    try {
      await _db.collection('group_chats').doc(groupId.toString()).update({
        'member_ids': FieldValue.arrayUnion([userId]),
        'member_count': FieldValue.increment(1),
      });

      final snapshot = await _db
          .collection('group_join_requests')
          .where('group_id', isEqualTo: groupId)
          .where('user_id', isEqualTo: userId)
          .where('status', isEqualTo: 'pending')
          .get();

      for (final doc in snapshot.docs) {
        await doc.reference.update({'status': 'approved'});
      }
    } on FirebaseException catch (e) {
      throw Exception('Gagal menyetujui permintaan: ${e.message}');
    }
  }

  Future<void> rejectJoinRequest(int groupId, int userId) async {
    try {
      final snapshot = await _db
          .collection('group_join_requests')
          .where('group_id', isEqualTo: groupId)
          .where('user_id', isEqualTo: userId)
          .where('status', isEqualTo: 'pending')
          .get();

      for (final doc in snapshot.docs) {
        await doc.reference.update({'status': 'rejected'});
      }
    } on FirebaseException catch (e) {
      throw Exception('Gagal menolak permintaan: ${e.message}');
    }
  }

  // ─── Block User ────────────────────────────────────────────────

  Future<void> blockUser(int blockerId, int blockedId) async {
    try {
      await _db
          .collection('blocked_users')
          .doc('${blockerId}_$blockedId')
          .set({
        'blocker_id': blockerId,
        'blocked_id': blockedId,
        'created_at': DateTime.now().toIso8601String(),
      });
    } on FirebaseException catch (e) {
      throw Exception('Gagal memblokir pengguna: ${e.message}');
    }
  }

  Future<void> unblockUser(int blockerId, int blockedId) async {
    try {
      await _db
          .collection('blocked_users')
          .doc('${blockerId}_$blockedId')
          .delete();
    } on FirebaseException catch (e) {
      throw Exception('Gagal membuka blokir: ${e.message}');
    }
  }

  Future<bool> isUserBlocked(int blockerId, int blockedId) async {
    try {
      final doc = await _db
          .collection('blocked_users')
          .doc('${blockerId}_$blockedId')
          .get();
      return doc.exists;
    } on FirebaseException catch (e) {
      throw Exception('Gagal memeriksa status blokir: ${e.message}');
    }
  }

  Future<List<int>> getBlockedUserIds(int userId) async {
    try {
      final snapshot = await _db
          .collection('blocked_users')
          .where('blocker_id', isEqualTo: userId)
          .get();
      return snapshot.docs
          .map((doc) => doc.data()['blocked_id'] as int)
          .toList();
    } on FirebaseException catch (e) {
      throw Exception('Gagal memuat daftar blokir: ${e.message}');
    }
  }

  // ─── Report User ───────────────────────────────────────────────

  Future<void> reportUser({
    required int reporterId,
    required String reporterName,
    required int reportedId,
    required String reason,
    String? description,
  }) async {
    try {
      final reportId = await FirebaseHelpers.getNextId('reports');
      await _db
          .collection('reports')
          .doc(reportId.toString())
          .set({
        'id': reportId,
        'reporter_id': reporterId,
        'reporter_name': reporterName,
        'reported_id': reportedId,
        'reason': reason,
        'description': description,
        'status': 'pending',
        'created_at': DateTime.now().toIso8601String(),
      });
    } on FirebaseException catch (e) {
      throw Exception('Gagal melaporkan pengguna: ${e.message}');
    }
  }

  // ─── Delete Account ────────────────────────────────────────────

  Future<void> deleteAccount(int userId, String firebaseUid) async {
    try {
      final userRef = _db.collection('users').doc(firebaseUid);
      final userDoc = await userRef.get();
      if (!userDoc.exists) return;

      // Hapus friend requests
      final friendRequestsSnapshot = await _db
          .collection('friend_requests')
          .where('sender_id', isEqualTo: userId)
          .get();
      for (final doc in friendRequestsSnapshot.docs) {
        await doc.reference.delete();
      }
      final friendRequestsSnapshot2 = await _db
          .collection('friend_requests')
          .where('receiver_id', isEqualTo: userId)
          .get();
      for (final doc in friendRequestsSnapshot2.docs) {
        await doc.reference.delete();
      }

      // Hapus notifications
      final notifSnapshot = await _db
          .collection('notifications')
          .where('user_id', isEqualTo: userId)
          .get();
      for (final doc in notifSnapshot.docs) {
        await doc.reference.delete();
      }

      // Hapus events milik user (beserta subcollection participants)
      final eventsSnapshot = await _db
          .collection('events')
          .where('creator_id', isEqualTo: userId)
          .get();
      for (final doc in eventsSnapshot.docs) {
        final participants = await doc.reference.collection('participants').get();
        for (final p in participants.docs) {
          await p.reference.delete();
        }
        await doc.reference.delete();
      }

      // Hapus partner posts milik user
      final partnerPostsSnapshot = await _db
          .collection('partner_posts')
          .where('user_id', isEqualTo: userId)
          .get();
      for (final doc in partnerPostsSnapshot.docs) {
        await doc.reference.delete();
      }

      // Hapus sport places milik user (beserta subcollection ratings)
      final placesSnapshot = await _db
          .collection('sport_places')
          .where('user_id', isEqualTo: userId)
          .get();
      for (final doc in placesSnapshot.docs) {
        final ratings = await doc.reference.collection('ratings').get();
        for (final r in ratings.docs) {
          await r.reference.delete();
        }
        await doc.reference.delete();
      }

      await userRef.delete();

      final firebaseUser = FirebaseAuth.instance.currentUser;
      if (firebaseUser != null) {
        await firebaseUser.delete();
      }
    } on FirebaseException catch (e) {
      throw Exception('Gagal menghapus akun: ${e.message}');
    }
  }
}
