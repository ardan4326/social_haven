import 'package:social_haven/domain/entities/event_entity.dart';
import 'package:social_haven/domain/repositories/event_repository.dart';

class GetEventsUseCase {
  final EventRepository _eventRepository;

  GetEventsUseCase(this._eventRepository);

  Future<List<EventEntity>> call({
    String? sportType,
    int? page,
    int? limit,
    String? search,
    int? userId,
  }) {
    return _eventRepository.getEvents(
      sportType: sportType,
      page: page,
      limit: limit,
      search: search,
      userId: userId,
    );
  }
}
