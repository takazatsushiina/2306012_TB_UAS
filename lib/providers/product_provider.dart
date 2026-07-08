import 'package:flutter/material.dart';
import '../data/models/product_model.dart';
import '../data/models/pagination_model.dart';
import '../data/repositories/product_repository.dart';

enum ViewStatus { initial, loading, loadingMore, success, error, empty }

class ProductProvider extends ChangeNotifier {
  final ProductRepository _repository = ProductRepository();

  ViewStatus _status = ViewStatus.initial;
  List<ProductModel> _products = [];
  PaginationModel? _pagination;
  String? _errorMessage;

  // Filters
  String? _searchQuery;
  String? _categoryId;
  String? _sort;
  int _currentPage = 1;

  // Detail
  ProductModel? _selectedProduct;
  ViewStatus _detailStatus = ViewStatus.initial;

  ViewStatus get status => _status;
  List<ProductModel> get products => _products;
  PaginationModel? get pagination => _pagination;
  String? get errorMessage => _errorMessage;
  String? get searchQuery => _searchQuery;
  String? get categoryId => _categoryId;
  String? get sort => _sort;
  bool get hasMore => _pagination?.hasMore ?? false;
  ProductModel? get selectedProduct => _selectedProduct;
  ViewStatus get detailStatus => _detailStatus;

  Future<void> loadProducts({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _products = [];
    }

    if (_currentPage == 1) {
      _status = ViewStatus.loading;
    } else {
      _status = ViewStatus.loadingMore;
    }
    _errorMessage = null;
    notifyListeners();

    final result = await _repository.getAll(
      search: _searchQuery,
      categoryId: _categoryId,
      sort: _sort,
      page: _currentPage,
      limit: 10,
    );

    result.when(
      success: (data) {
        if (_currentPage == 1) {
          _products = data.products;
        } else {
          _products.addAll(data.products);
        }
        _pagination = data.pagination;
        _status =
            _products.isEmpty ? ViewStatus.empty : ViewStatus.success;
      },
      failure: (message, _) {
        _errorMessage = message;
        _status = ViewStatus.error;
      },
    );
    notifyListeners();
  }

  Future<void> loadMore() async {
    if (!hasMore || _status == ViewStatus.loadingMore) return;
    _currentPage++;
    await loadProducts();
  }

  void setSearch(String? query) {
    _searchQuery = query;
    loadProducts(refresh: true);
  }

  void setCategory(String? categoryId) {
    _categoryId = categoryId;
    loadProducts(refresh: true);
  }

  void setSort(String? sort) {
    _sort = sort;
    loadProducts(refresh: true);
  }

  void clearFilters() {
    _searchQuery = null;
    _categoryId = null;
    _sort = null;
    loadProducts(refresh: true);
  }

  Future<void> loadProductDetail(String id) async {
    _detailStatus = ViewStatus.loading;
    _selectedProduct = null;
    notifyListeners();

    final result = await _repository.getById(id);
    result.when(
      success: (product) {
        _selectedProduct = product;
        _detailStatus = ViewStatus.success;
      },
      failure: (message, _) {
        _errorMessage = message;
        _detailStatus = ViewStatus.error;
      },
    );
    notifyListeners();
  }
}
