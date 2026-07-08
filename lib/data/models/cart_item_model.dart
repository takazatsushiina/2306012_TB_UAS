class CartItemModel {
  final String id;
  final String productId;
  final String? productName;
  final String? productImageUrl;
  final double? productPrice;
  final int quantity;
  final double? subtotal;

  CartItemModel({
    required this.id,
    required this.productId,
    this.productName,
    this.productImageUrl,
    this.productPrice,
    required this.quantity,
    this.subtotal,
  });

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    // Handle nested product data
    final product = json['product'] ?? json['products'] ?? {};

    return CartItemModel(
      id: json['id'] ?? '',
      productId: json['product_id'] ?? product['id'] ?? '',
      productName: product['name'] ?? json['product_name'],
      productImageUrl: product['image_url'] ?? json['product_image_url'],
      productPrice: product['price'] != null
          ? (product['price'] as num).toDouble()
          : json['product_price'] != null
              ? (json['product_price'] as num).toDouble()
              : null,
      quantity: json['quantity'] ?? 1,
      subtotal: json['subtotal'] != null
          ? (json['subtotal'] as num).toDouble()
          : null,
    );
  }
}
