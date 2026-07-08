import '../../core/storage/local_db.dart';
import '../models/product_model.dart';

class WishlistRepository {
  /// Get all wishlist items
  List<ProductModel> getAll() {
    final box = LocalDb.wishlistBoxInstance;
    return box.values.map((item) {
      final map = Map<String, dynamic>.from(item);
      return ProductModel.fromJson(map);
    }).toList();
  }

  /// Add product to wishlist
  Future<void> add(ProductModel product) async {
    final box = LocalDb.wishlistBoxInstance;
    await box.put(product.id, product.toJson());
  }

  /// Remove product from wishlist
  Future<void> remove(String productId) async {
    final box = LocalDb.wishlistBoxInstance;
    await box.delete(productId);
  }

  /// Check if product is in wishlist
  bool isInWishlist(String productId) {
    final box = LocalDb.wishlistBoxInstance;
    return box.containsKey(productId);
  }

  /// Toggle wishlist
  Future<bool> toggle(ProductModel product) async {
    if (isInWishlist(product.id)) {
      await remove(product.id);
      return false;
    } else {
      await add(product);
      return true;
    }
  }

  /// Clear all
  Future<void> clear() async {
    final box = LocalDb.wishlistBoxInstance;
    await box.clear();
  }
}
