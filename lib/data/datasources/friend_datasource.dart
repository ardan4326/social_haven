import 'package:social_haven/core/constants/api_constants.dart';
import 'package:social_haven/core/network/api_client.dart';
import 'package:social_haven/data/models/friend_request_model.dart';
import 'package:social_haven/data/models/user_model.dart';

class FriendDatasource {
  final ApiClient _apiClient;

  FriendDatasource(this._apiClient);

  Future<void> sendFriendRequest(int receiverId) async {
    await _apiClient.post(
      ApiConstants.friendRequest,
      body: {'receiver_id': receiverId},
    );
  }

  Future<void> handleFriendRequest(int requestId, String action) async {
    await _apiClient.post(
      ApiConstants.friendHandle,
      body: {'request_id': requestId, 'action': action},
    );
  }

  Future<List<UserModel>> getFriends() async {
    final response = await _apiClient.get(ApiConstants.friendList);
    final raw = response['data'] ?? response;
    List<dynamic> list = [];
    if (raw is List) {
      list = raw;
    } else if (raw is Map && raw.containsKey('friends')) {
      list = (raw['friends'] as List<dynamic>? ) ?? [];
    } else if (raw is Map && raw.containsKey('data')) {
      final inner = raw['data'];
      if (inner is List) list = inner;
    }

    return list.map((e) => UserModel.fromJson(e)).toList();
  }

  Future<Map<String, List<FriendRequestModel>>> getFriendRequests() async {
    final response = await _apiClient.get(ApiConstants.friendRequests);
    if (response['status'] == 'error') {
      throw Exception(
        response['message'] ?? 'Gagal memuat permintaan pertemanan',
      );
    }

    final response2 = await _apiClient.get(ApiConstants.friendRequests);
    if (response2['status'] == 'error') {
      throw Exception(
        response2['message'] ?? 'Gagal memuat permintaan pertemanan',
      );
    }

    final data = response2['data'] ?? response2;
    final incoming = (data['incoming'] as List<dynamic>?) ?? [];
    final outgoing = (data['outgoing'] as List<dynamic>?) ?? [];

    return {
      'incoming': incoming.map((e) => FriendRequestModel.fromJson(e)).toList(),
      'outgoing': outgoing.map((e) => FriendRequestModel.fromJson(e)).toList(),
    };
  }
}
