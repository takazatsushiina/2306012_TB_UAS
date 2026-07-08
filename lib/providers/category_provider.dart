import 'package:flutter/material.dart';
import '../data/models/category_model.dart';
import '../data/services/category_service.dart';
import '../core/network/api_exception.dart';

class CategoryProvider extends ChangeNotifier {
  final CategoryService _service = CategoryService();

  List<CategoryModel> _categories = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<CategoryModel> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadCategories() async {
    if (_categories.isNotEmpty) return; // cache

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _service.getAll();
      final dataList = response['data'] as List<dynamic>? ?? [];
      _categories =
          dataList.map((e) => CategoryModel.fromJson(e)).toList();
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } catch (e) {
      _errorMessage = 'Gagal memuat kategori';
    }

    _isLoading = false;
    notifyListeners();
  }

  void refresh() {
    _categories = [];
    loadCategories();
  }
}
