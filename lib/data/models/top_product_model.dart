class TopProductModel {
  final String? productId;
  final String name;
  final String? imageUrl;
  final int totalSold;
  final double? totalRevenue;

  TopProductModel({
    this.productId,
    required this.name,
    this.imageUrl,
    required this.totalSold,
    this.totalRevenue,
  });

  factory TopProductModel.fromJson(Map<String, dynamic> json) {
    return TopProductModel(
      productId: json['product_id'] ?? json['id'],
      name: json['name'] ?? json['product_name'] ?? '',
      imageUrl: json['image_url'],
      totalSold: json['total_sold'] ?? json['total_quantity'] ?? 0,
      totalRevenue: json['total_revenue'] != null
          ? (json['total_revenue'] as num).toDouble()
          : null,
    );
  }
}
