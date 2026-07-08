import 'package:flutter/material.dart';
import '../data/models/review_model.dart';
import '../data/models/pagination_model.dart';
import '../data/repositories/review_repository.dart';

class ReviewProvider extends ChangeNotifier {
  final ReviewRepository _repository = ReviewRepository();

  List<ReviewModel> _reviews = [];
  PaginationModel? _pagination;
  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;
  int _currentPage = 1;

  List<ReviewModel> get reviews => _reviews;
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;
  bool get hasMore => _pagination?.hasMore ?? false;

  Future<void> loadReviews(String productId, {bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _reviews = [];
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _repository.getByProduct(
      productId,
      page: _currentPage,
      limit: 10,
    );

    result.when(
      success: (data) {
        if (_currentPage == 1) {
          _reviews = data.reviews;
        } else {
          _reviews.addAll(data.reviews);
        }
        _pagination = data.pagination;
      },
      failure: (message, _) {
        _errorMessage = message;
      },
    );

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> submitReview({
    required String productId,
    required int rating,
    String? comment,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _repository.create(
      productId: productId,
      rating: rating,
      comment: comment,
    );

    _isSubmitting = false;

    return result.when(
      success: (_) {
        loadReviews(productId, refresh: true);
        return true;
      },
      failure: (message, _) {
        _errorMessage = message;
        notifyListeners();
        return false;
      },
    );
  }

  Future<bool> deleteReview(String id, String productId) async {
    final result = await _repository.delete(id);
    return result.when(
      success: (_) {
        loadReviews(productId, refresh: true);
        return true;
      },
      failure: (message, _) {
        _errorMessage = message;
        notifyListeners();
        return false;
      },
    );
  }

  void reset() {
    _reviews = [];
    _pagination = null;
    _currentPage = 1;
    _isLoading = false;
    _errorMessage = null;
  }
}
