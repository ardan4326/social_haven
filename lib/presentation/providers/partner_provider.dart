// No material imports needed in provider

import 'package:social_haven/data/models/partner_post_model.dart';
import 'package:social_haven/data/repositories/partner_repository_impl.dart';
import 'package:social_haven/presentation/providers/base_provider.dart';

class PartnerProvider extends BaseProvider {
  final PartnerRepositoryImpl _partnerRepository;

  List<PartnerPostModel> _posts = [];
  int _page = 1;
  bool _hasMore = true;

  PartnerProvider({PartnerRepositoryImpl? partnerRepository})
    : _partnerRepository = partnerRepository ?? PartnerRepositoryImpl();

  List<PartnerPostModel> get posts => _posts;
  @override
  String? get errorMessage => super.errorMessage;
  int get page => _page;
  bool get hasMore => _hasMore;

  Future<void> loadPosts({String? sportType, bool refresh = false}) async {
    if (refresh) {
      _page = 1;
      _hasMore = true;
    }

    if (!_hasMore || isLoading) return;

    setLoading(true);
    clearError();
    notifyListeners();

    try {
      final entities = await _partnerRepository.getPartnerPosts(
        sportType: sportType,
        page: _page,
      );

      final newPosts = entities
          .map((e) => PartnerPostModel.fromEntity(e))
          .toList();

      if (refresh) {
        _posts = newPosts;
      } else {
        _posts.addAll(newPosts);
      }

      _hasMore = newPosts.length >= 10;
      clearError();
    } catch (e) {
      setError(e.toString());
    } finally {
      setLoading(false);
      notifyListeners();
    }
  }

  Future<void> createPost({
    required String sportType,
    required String location,
    required String date,
    required String time,
    double? latitude,
    double? longitude,
    String? description,
  }) async {
    setLoading(true);
    clearError();
    notifyListeners();

    try {
      final post = await _partnerRepository.createPartnerPost(
        sportType: sportType,
        location: location,
        date: date,
        time: time,
        latitude: latitude ?? 0.0,
        longitude: longitude ?? 0.0,
        description: description,
      );

      _posts.insert(0, PartnerPostModel.fromEntity(post));
      clearError();
    } catch (e) {
      setError(e.toString());
      rethrow;
    } finally {
      setLoading(false);
      notifyListeners();
    }
  }

  Future<void> loadMore({String? sportType}) async {
    if (!_hasMore || isLoading) return;
    _page++;
    await loadPosts(sportType: sportType);
  }
}
