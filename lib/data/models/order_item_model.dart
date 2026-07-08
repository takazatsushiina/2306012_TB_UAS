class OrderItemModel {
  final String? id;
  final String? productId;
  final String? productName;
  final String? productImageUrl;
  final double? price;
  final int quantity;
  final double? subtotal;

  OrderItemModel({
    this.id,
    this.productId,
    this.productName,
    this.productImageUrl,
    this.price,
    required this.quantity,
    this.subtotal,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> extractMap(dynamic val) {
      if (val is Map<String, dynamic>) return val;
      if (val is Map) return Map<String, dynamic>.from(val);
      if (val is List && val.isNotEmpty) {
        final first = val.first;
        if (first is Map<String, dynamic>) return first;
        if (first is Map) return Map<String, dynamic>.from(first);
      }
      return <String, dynamic>{};
    }

    final product = extractMap(json['product'] ?? json['products']);

    double? parseDouble(dynamic val) {
      if (val == null) return null;
      if (val is num) return val.toDouble();
      if (val is String) return double.tryParse(val);
      return null;
    }

    int parseInt(dynamic val) {
      if (val == null) return 1;
      if (val is num) return val.toInt();
      if (val is String) return int.tryParse(val) ?? 1;
      return 1;
    }

    final priceVal = parseDouble(json['price'] ?? product['price']);
    final qtyVal = parseInt(json['quantity'] ?? json['qty'] ?? 1);
    final subtotalVal = parseDouble(json['subtotal'] ?? json['total_price']) ??
        (priceVal != null ? priceVal * qtyVal : null);

    return OrderItemModel(
      id: json['id']?.toString(),
      productId: (json['product_id'] ?? json['productId'] ?? product['id'])?.toString(),
      productName: (product['name'] ?? json['product_name'] ?? json['productName'] ?? json['name'] ?? json['title'])?.toString() ?? 'Produk',
      productImageUrl: (product['image_url'] ?? json['product_image_url'] ?? json['productImageUrl'] ?? json['image'] ?? json['image_url'])?.toString(),
      price: priceVal,
      quantity: qtyVal,
      subtotal: subtotalVal,
    );
  }
}
