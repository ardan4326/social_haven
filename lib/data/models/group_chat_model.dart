class GroupChatModel {
  final int id;
  final String name;
  final String? sportType;
  final int creatorId;
  final String creatorName;
  final List<int> memberIds;
  final int memberCount;
  final String? lastMessage;
  final String? lastTime;
  final int? lastSenderId;
  final String? createdAt;
  final bool isPublic;
  final String joinMode; // 'direct' atau 'approval'

  GroupChatModel({
    required this.id,
    required this.name,
    this.sportType,
    required this.creatorId,
    required this.creatorName,
    this.memberIds = const [],
    this.memberCount = 0,
    this.lastMessage,
    this.lastTime,
    this.lastSenderId,
    this.createdAt,
    this.isPublic = false,
    this.joinMode = 'direct',
  });

  factory GroupChatModel.fromJson(Map<String, dynamic> json) {
    return GroupChatModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      name: json['name'] ?? '',
      sportType: json['sport_type'],
      creatorId: json['creator_id'] is int
          ? json['creator_id']
          : int.parse(json['creator_id'].toString()),
      creatorName: json['creator_name'] ?? '',
      memberIds: json['member_ids'] != null
          ? List<int>.from(json['member_ids'])
          : [],
      memberCount: json['member_count'] ?? 0,
      lastMessage: json['last_message'],
      lastTime: json['last_time'],
      lastSenderId: json['last_sender_id'],
      createdAt: json['created_at'],
      isPublic: json['is_public'] == true,
      joinMode: json['join_mode'] ?? 'direct',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'sport_type': sportType,
      'creator_id': creatorId,
      'creator_name': creatorName,
      'member_ids': memberIds,
      'member_count': memberCount,
      'last_message': lastMessage,
      'last_time': lastTime,
      'last_sender_id': lastSenderId,
      'created_at': createdAt,
      'is_public': isPublic,
      'join_mode': joinMode,
    };
  }

  GroupChatModel copyWith({
    int? id,
    String? name,
    String? sportType,
    int? creatorId,
    String? creatorName,
    List<int>? memberIds,
    int? memberCount,
    String? lastMessage,
    String? lastTime,
    int? lastSenderId,
    String? createdAt,
    bool? isPublic,
    String? joinMode,
  }) {
    return GroupChatModel(
      id: id ?? this.id,
      name: name ?? this.name,
      sportType: sportType ?? this.sportType,
      creatorId: creatorId ?? this.creatorId,
      creatorName: creatorName ?? this.creatorName,
      memberIds: memberIds ?? this.memberIds,
      memberCount: memberCount ?? this.memberCount,
      lastMessage: lastMessage ?? this.lastMessage,
      lastTime: lastTime ?? this.lastTime,
      lastSenderId: lastSenderId ?? this.lastSenderId,
      createdAt: createdAt ?? this.createdAt,
      isPublic: isPublic ?? this.isPublic,
      joinMode: joinMode ?? this.joinMode,
    );
  }
}
