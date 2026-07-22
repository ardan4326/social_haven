class ParticipantModel {
  final int id;
  final int eventId;
  final int userId;
  final String name;
  final String? whatsapp;
  final String? userPhoto;
  final String status;
  final String? registeredAt;

  ParticipantModel({
    required this.id,
    required this.eventId,
    required this.userId,
    required this.name,
    this.whatsapp,
    this.userPhoto,
    this.status = 'pending',
    this.registeredAt,
  });

  bool get isPending => status == 'pending';
  bool get isAccepted => status == 'accepted';
  bool get isRejected => status == 'rejected';

  factory ParticipantModel.fromJson(Map<String, dynamic> json) =>
      ParticipantModel(
        id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
        eventId: json['event_id'] is int
            ? json['event_id']
            : int.parse(json['event_id'].toString()),
        userId: json['user_id'] is int
            ? json['user_id']
            : int.parse(json['user_id'].toString()),
        name: json['name'] ?? json['user_name'] ?? '',
        whatsapp: json['whatsapp'],
        userPhoto: json['user_photo'],
        status: json['status'] ?? 'pending',
        registeredAt: json['registered_at'],
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'event_id': eventId,
    'user_id': userId,
    'name': name,
    'whatsapp': whatsapp,
    'user_photo': userPhoto,
    'status': status,
    'registered_at': registeredAt,
  };

  ParticipantModel copyWith({
    int? id,
    int? eventId,
    int? userId,
    String? name,
    String? whatsapp,
    String? userPhoto,
    String? status,
    String? registeredAt,
  }) {
    return ParticipantModel(
      id: id ?? this.id,
      eventId: eventId ?? this.eventId,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      whatsapp: whatsapp ?? this.whatsapp,
      userPhoto: userPhoto ?? this.userPhoto,
      status: status ?? this.status,
      registeredAt: registeredAt ?? this.registeredAt,
    );
  }
}
