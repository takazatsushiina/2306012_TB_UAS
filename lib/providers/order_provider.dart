import 'package:flutter/material.dart';
import '../data/models/order_model.dart';
import '../data/models/pagination_model.dart';
import '../data/repositories/order_repository.dart';

enum OrderStatus { initial, loading, loadingMore, success, error, empty }

class OrderProvider extends ChangeNotifier {
  final OrderRepository _repository = OrderRepository();

  OrderStatus _status = OrderStatus.initial;
  List<OrderModel> _orders = [];
  PaginationModel? _pagination;
  String? _errorMessage;
  int _currentPage = 1;

  // Detail
  OrderModel? _selectedOrder;
  OrderStatus _detailStatus = OrderStatus.initial;

  // Checkout
  bool _isCheckingOut = false;

  OrderStatus get status => _status;
  List<OrderModel> get orders => _orders;
  String? get errorMessage => _errorMessage;
  bool get hasMore => _pagination?.hasMore ?? false;
  OrderModel? get selectedOrder => _selectedOrder;
  OrderStatus get detailStatus => _detailStatus;
  bool get isCheckingOut => _isCheckingOut;

  Future<void> loadOrders({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _orders = [];
    }

    _status = _currentPage == 1 ? OrderStatus.loading : OrderStatus.loadingMore;
    _errorMessage = null;
    notifyListeners();

    final result =
        await _repository.getMyOrders(page: _currentPage, limit: 10);
    result.when(
      success: (data) {
        if (_currentPage == 1) {
          _orders = data.orders;
        } else {
          _orders.addAll(data.orders);
        }
        _pagination = data.pagination;
        _status =
            _orders.isEmpty ? OrderStatus.empty : OrderStatus.success;
      },
      failure: (message, _) {
        _errorMessage = message;
        _status = OrderStatus.error;
      },
    );
    notifyListeners();
  }

  Future<void> loadMore() async {
    if (!hasMore || _status == OrderStatus.loadingMore) return;
    _currentPage++;
    await loadOrders();
  }

  Future<void> loadOrderDetail(String id) async {
    _detailStatus = OrderStatus.loading;
    _selectedOrder = null;
    notifyListeners();

    final result = await _repository.getOrderById(id);
    result.when(
      success: (order) {
        _selectedOrder = order;
        _detailStatus = OrderStatus.success;
      },
      failure: (message, _) {
        _errorMessage = message;
        _detailStatus = OrderStatus.error;
      },
    );
    notifyListeners();
  }

  Future<OrderModel?> checkout({
    required String shippingAddress,
    String? notes,
  }) async {
    _isCheckingOut = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _repository.createOrder(
      shippingAddress: shippingAddress,
      notes: notes,
    );

    _isCheckingOut = false;

    return result.when(
      success: (order) {
        notifyListeners();
        return order;
      },
      failure: (message, _) {
        _errorMessage = message;
        notifyListeners();
        return null;
      },
    );
  }
}
