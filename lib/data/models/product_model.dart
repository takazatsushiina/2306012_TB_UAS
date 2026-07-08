class ProductModel {
  final String id;
  final String name;
  final String slug;
  final String? description;
  final double price;
  final int stock;
  final String? categoryId;
  final String? imageUrl;
  final bool isActive;
  final String? createdAt;
  final String? updatedAt;
  // Nested category
  final Map<String, dynamic>? categories;
  // From detail endpoint
  final double? averageRating;
  final int? totalReviews;

  ProductModel({
    required this.id,
    required this.name,
    required this.slug,
    this.description,
    required this.price,
    required this.stock,
    this.categoryId,
    this.imageUrl,
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
    this.categories,
    this.averageRating,
    this.totalReviews,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
      description: json['description'],
      price: (json['price'] is num)
          ? (json['price'] as num).toDouble()
          : double.tryParse(json['price']?.toString() ?? '0') ?? 0,
      stock: json['stock'] ?? 0,
      categoryId: json['category_id'],
      imageUrl: json['image_url'],
      isActive: json['is_active'] ?? true,
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      categories: json['categories'] is Map<String, dynamic>
          ? json['categories']
          : null,
      averageRating: json['average_rating'] != null
          ? (json['average_rating'] as num).toDouble()
          : null,
      totalReviews: json['total_reviews'],
    );
  }

  String get categoryName => categories?['name'] ?? 'Tanpa Kategori';

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'slug': slug,
        'description': description,
        'price': price,
        'stock': stock,
        'category_id': categoryId,
        'image_url': imageUrl,
      };
}
