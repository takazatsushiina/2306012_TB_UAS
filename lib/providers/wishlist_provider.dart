import 'package:flutter/material.dart';
import '../data/models/product_model.dart';
import '../data/repositories/wishlist_repository.dart';

class WishlistProvider extends ChangeNotifier {
  final WishlistRepository _repository = WishlistRepository();

  List<ProductModel> _items = [];

  List<ProductModel> get items => _items;
  int get count => _items.length;

  void loadWishlist() {
    _items = _repository.getAll();
    notifyListeners();
  }

  bool isInWishlist(String productId) {
    return _repository.isInWishlist(productId);
  }

  Future<bool> toggle(ProductModel product) async {
    final isNowInWishlist = await _repository.toggle(product);
    loadWishlist();
    return isNowInWishlist;
  }

  Future<void> remove(String productId) async {
    await _repository.remove(productId);
    loadWishlist();
  }

  Future<void> clear() async {
    await _repository.clear();
    loadWishlist();
  }
}
