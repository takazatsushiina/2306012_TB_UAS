class ReviewModel {
  final String id;
  final String? productId;
  final String? userId;
  final int rating;
  final String? comment;
  final ReviewerInfo? reviewer;
  final String? createdAt;
  final String? updatedAt;

  ReviewModel({
    required this.id,
    this.productId,
    this.userId,
    required this.rating,
    this.comment,
    this.reviewer,
    this.createdAt,
    this.updatedAt,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id'] ?? '',
      productId: json['product_id'],
      userId: json['user_id'],
      rating: json['rating'] ?? 0,
      comment: json['comment'],
      reviewer: json['reviewer'] != null
          ? ReviewerInfo.fromJson(json['reviewer'])
          : null,
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }
}

class ReviewerInfo {
  final String id;
  final String? fullName;
  final String? avatarUrl;

  ReviewerInfo({
    required this.id,
    this.fullName,
    this.avatarUrl,
  });

  factory ReviewerInfo.fromJson(Map<String, dynamic> json) {
    return ReviewerInfo(
      id: json['id'] ?? '',
      fullName: json['full_name'],
      avatarUrl: json['avatar_url'],
    );
  }
}
