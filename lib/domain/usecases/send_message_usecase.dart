import 'dart:io';
import 'package:social_haven/domain/entities/message_entity.dart';
import 'package:social_haven/domain/repositories/chat_repository.dart';

class SendMessageUseCase {
  final ChatRepository _chatRepository;

  SendMessageUseCase(this._chatRepository);

  Future<MessageEntity> call({
    required int receiverId,
    String? text,
    File? image,
  }) {
    return _chatRepository.sendMessage(
      receiverId,
      text: text,
      image: image,
    );
  }
}
