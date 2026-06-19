import 'package:flutter/material.dart';

import 'package:social_haven/data/models/partner_post_model.dart';
import 'package:social_haven/data/repositories/partner_repository_impl.dart';

class PartnerProvider extends ChangeNotifier {
  final PartnerRepositoryImpl _partnerRepository;

  bool _isLoading = false;
  List<PartnerPostModel> _posts = [];
  String? _errorMessage;
  int _page = 1;
  bool _hasMore = true;

  PartnerProvider({PartnerRepositoryImpl? partnerRepository})
      : _partnerRepository = partnerRepository ?? PartnerRepositoryImpl();

  bool get isLoading => _isLoading;
  List<PartnerPostModel> get posts => _posts;
  String? get errorMessage => _errorMessage;
  int get page => _page;
  bool get hasMore => _hasMore;

  Future<void> loadPosts({String? sportType, bool refresh = false}) async {
    if (refresh) {
      _page = 1;
      _hasMore = true;
    }

    if (!_hasMore || _isLoading) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final entities = await _partnerRepository.getPartnerPosts(
        sportType: sportType,
        page: _page,
      );

      final newPosts = entities.map((e) => PartnerPostModel.fromEntity(e)).toList();

      if (refresh) {
        _posts = newPosts;
      } else {
        _posts.addAll(newPosts);
      }

      _hasMore = newPosts.length >= 10;
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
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
    _isLoading = true;
    _errorMessage = null;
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
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMore({String? sportType}) async {
    if (!_hasMore || _isLoading) return;
    _page++;
    await loadPosts(sportType: sportType);
  }
}
