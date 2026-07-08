import 'package:flutter/material.dart';
import '../data/models/cart_model.dart';
import '../data/repositories/cart_repository.dart';

enum CartStatus { initial, loading, success, error, empty }

class CartProvider extends ChangeNotifier {
  final CartRepository _repository = CartRepository();

  CartStatus _status = CartStatus.initial;
  CartModel? _cart;
  String? _errorMessage;
  bool _isActionLoading = false;

  CartStatus get status => _status;
  CartModel? get cart => _cart;
  String? get errorMessage => _errorMessage;
  bool get isActionLoading => _isActionLoading;
  int get badgeCount => _cart?.totalItems ?? 0;
  double get grandTotal => _cart?.grandTotal ?? 0;

  Future<void> loadCart() async {
    _status = CartStatus.loading;
    _errorMessage = null;
    notifyListeners();

    final result = await _repository.getCart();
    result.when(
      success: (cart) {
        _cart = cart;
        _status = cart.isEmpty ? CartStatus.empty : CartStatus.success;
      },
      failure: (message, _) {
        _errorMessage = message;
        _status = CartStatus.error;
      },
    );
    notifyListeners();
  }

  Future<bool> addItem(String productId, {int quantity = 1}) async {
    _isActionLoading = true;
    notifyListeners();

    final result = await _repository.addItem(
      productId: productId,
      quantity: quantity,
    );

    _isActionLoading = false;

    return result.when(
      success: (_) {
        loadCart(); // refresh cart
        return true;
      },
      failure: (message, _) {
        _errorMessage = message;
        notifyListeners();
        return false;
      },
    );
  }

  Future<bool> updateItem(String itemId, int quantity) async {
    _isActionLoading = true;
    notifyListeners();

    final result = await _repository.updateItem(
      itemId: itemId,
      quantity: quantity,
    );

    _isActionLoading = false;

    return result.when(
      success: (_) {
        loadCart();
        return true;
      },
      failure: (message, _) {
        _errorMessage = message;
        notifyListeners();
        return false;
      },
    );
  }

  Future<bool> deleteItem(String itemId) async {
    _isActionLoading = true;
    notifyListeners();

    final result = await _repository.deleteItem(itemId);

    _isActionLoading = false;

    return result.when(
      success: (_) {
        loadCart();
        return true;
      },
      failure: (message, _) {
        _errorMessage = message;
        notifyListeners();
        return false;
      },
    );
  }

  Future<bool> clearCart() async {
    _isActionLoading = true;
    notifyListeners();

    final result = await _repository.clearCart();

    _isActionLoading = false;

    return result.when(
      success: (_) {
        loadCart();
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
    _cart = null;
    _status = CartStatus.initial;
    notifyListeners();
  }
}
