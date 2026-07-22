import 'package:social_haven/data/models/user_model.dart';
import 'package:social_haven/domain/entities/friend_request_entity.dart';

class FriendRequestModel {
  final int id;
  final int senderId;
  final int receiverId;
  final String? status;
  final UserModel? sender;
  final UserModel? receiver;
  final String? createdAt;

  FriendRequestModel({
    required this.id,
    required this.senderId,
    required this.receiverId,
    this.status,
    this.sender,
    this.receiver,
    this.createdAt,
  });

  factory FriendRequestModel.fromEntity(FriendRequestEntity entity) {
    return FriendRequestModel(
      id: entity.id,
      senderId: entity.senderId,
      receiverId: entity.receiverId,
      status: entity.status,
      sender: entity.sender != null
          ? UserModel.fromEntity(entity.sender!)
          : null,
      receiver: entity.receiver != null
          ? UserModel.fromEntity(entity.receiver!)
          : null,
      createdAt: entity.createdAt,
    );
  }

  factory FriendRequestModel.fromJson(Map<String, dynamic> json) {
    return FriendRequestModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      senderId: json['sender_id'] is int
          ? json['sender_id']
          : int.parse(json['sender_id'].toString()),
      receiverId: json['receiver_id'] is int
          ? json['receiver_id']
          : int.parse(json['receiver_id'].toString()),
      status: json['status'],
      sender: json['sender'] != null
          ? UserModel.fromJson(json['sender'])
          : null,
      receiver: json['receiver'] != null
          ? UserModel.fromJson(json['receiver'])
          : null,
      createdAt: json['created_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sender_id': senderId,
      'receiver_id': receiverId,
      'status': status,
      'sender': sender?.toJson(),
      'receiver': receiver?.toJson(),
      'created_at': createdAt,
    };
  }

  String? get fromUserPhotoUrl => sender?.photo;
  String get fromUserName => sender?.name ?? '';
  String? get toUserPhotoUrl => receiver?.photo;
  String get toUserName => receiver?.name ?? '';

  FriendRequestModel copyWith({
    int? id,
    int? senderId,
    int? receiverId,
    String? status,
    UserModel? sender,
    UserModel? receiver,
    String? createdAt,
  }) {
    return FriendRequestModel(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      receiverId: receiverId ?? this.receiverId,
      status: status ?? this.status,
      sender: sender ?? this.sender,
      receiver: receiver ?? this.receiver,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
