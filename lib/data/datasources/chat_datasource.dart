// ignore_for_file: use_null_aware_elements

import 'dart:io';
import 'package:social_haven/core/constants/api_constants.dart';
import 'package:social_haven/core/network/api_client.dart';
import 'package:social_haven/data/models/chat_model.dart';

class ChatDatasource {
  final ApiClient _apiClient;

  ChatDatasource(this._apiClient);

  Future<Map<String, dynamic>> sendMessage(
    int receiverId, {
    String? text,
    File? image,
  }) async {
    if (image != null) {
      final response = await _apiClient.postMultipart(
        ApiConstants.chatSend,
        fields: {
          'receiver_id': receiverId.toString(),
          if (text != null) 'text': text,
        },
        file: image,
        fileField: 'image',
      );
      _checkError(response, 'Gagal mengirim pesan');
      return Map<String, dynamic>.from(response['data'] ?? response as Map);
    }

    final response = await _apiClient.post(
      ApiConstants.chatSend,
      body: {'receiver_id': receiverId, if (text != null) 'text': text},
    );
    _checkError(response, 'Gagal mengirim pesan');
    return Map<String, dynamic>.from(response['data'] ?? response as Map);
  }

  Future<List<ChatModel>> getChatList() async {
    final response = await _apiClient.get(ApiConstants.chatList);
    _checkError(response, 'Gagal memuat chat');
    final data = (response['data'] ?? response) as List<dynamic>? ?? [];
    return data.map((e) => ChatModel.fromJson(e)).toList();
  }

  Future<Map<String, dynamic>> getMessages(
    int chatId, {
    int page = 1,
    int limit = 50,
  }) async {
    final response = await _apiClient.get(
      ApiConstants.chatMessages,
      queryParams: {
        'chat_id': chatId.toString(),
        'page': page.toString(),
        'limit': limit.toString(),
      },
    );
    _checkError(response, 'Gagal memuat pesan');
    return response['data'] ?? {};
  }

  void _checkError(Map<String, dynamic> response, String defaultMessage) {
    if (response['status'] == 'error' || response['success'] == false) {
      throw Exception(response['message'] ?? defaultMessage);
    }
  }
}
