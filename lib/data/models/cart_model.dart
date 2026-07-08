import 'cart_item_model.dart';

class CartModel {
  final String? cartId;
  final List<CartItemModel> items;
  final int totalItems;
  final double grandTotal;

  CartModel({
    this.cartId,
    required this.items,
    required this.totalItems,
    required this.grandTotal,
  });

  factory CartModel.fromJson(Map<String, dynamic> json) {
    final itemsList = json['items'] as List<dynamic>? ?? [];
    return CartModel(
      cartId: json['cart_id']?.toString(),
      items: itemsList.map((e) => CartItemModel.fromJson(e)).toList(),
      totalItems: json['total_items'] ?? 0,
      grandTotal: json['grand_total'] != null
          ? (json['grand_total'] as num).toDouble()
          : 0,
    );
  }

  bool get isEmpty => items.isEmpty;
}
