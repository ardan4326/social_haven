class ParticipantModel {
  final int id;
  final int eventId;
  final int userId;
  final String name;
  final String? whatsapp;
  final String? registeredAt;

  ParticipantModel({required this.id, required this.eventId, required this.userId, required this.name, this.whatsapp, this.registeredAt});

  factory ParticipantModel.fromJson(Map<String, dynamic> json) => ParticipantModel(id: json['id'], eventId: json['event_id'], userId: json['user_id'], name: json['name'], whatsapp: json['whatsapp'], registeredAt: json['registered_at']);

  Map<String, dynamic> toJson() => {'id': id, 'event_id': eventId, 'user_id': userId, 'name': name, 'whatsapp': whatsapp, 'registered_at': registeredAt};
}
