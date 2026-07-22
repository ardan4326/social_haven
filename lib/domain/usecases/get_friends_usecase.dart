import 'package:social_haven/domain/entities/user_entity.dart';
import 'package:social_haven/domain/repositories/friend_repository.dart';

class GetFriendsUseCase {
  final FriendRepository _friendRepository;

  GetFriendsUseCase(this._friendRepository);

  Future<List<UserEntity>> call() {
    return _friendRepository.getFriends();
  }
}
