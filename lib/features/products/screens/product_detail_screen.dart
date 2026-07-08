import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/loading_indicator.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../providers/product_provider.dart';
import '../../../providers/cart_provider.dart';
import '../../../providers/review_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/wishlist_provider.dart';
import '../widgets/rating_stars.dart';
import '../widgets/review_form.dart';

class ProductDetailScreen extends StatefulWidget {
  final String productId;
  const ProductDetailScreen({super.key, required this.productId});
  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductProvider>().loadProductDetail(widget.productId);
      context.read<ReviewProvider>().loadReviews(widget.productId, refresh: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: Consumer<ProductProvider>(
        builder: (_, provider, __) {
          if (provider.detailStatus == ViewStatus.loading) return const LoadingIndicator(message: 'Memuat detail produk...');
          if (provider.detailStatus == ViewStatus.error) return ErrorView(message: provider.errorMessage ?? 'Gagal memuat', onRetry: () => provider.loadProductDetail(widget.productId));
          final product = provider.selectedProduct;
          if (product == null) return const SizedBox();

          return CustomScrollView(
            slivers: [
              // App bar with image
              SliverAppBar(
                expandedHeight: 300,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  background: product.imageUrl != null && product.imageUrl!.isNotEmpty
                      ? CachedNetworkImage(imageUrl: product.imageUrl!, fit: BoxFit.cover, errorWidget: (_, __, ___) => Container(color: AppColors.shimmerBase, child: const Icon(Icons.image_not_supported, size: 64)))
                      : Container(color: isDark ? AppColors.shimmerBaseDark : AppColors.shimmerBase, child: const Icon(Icons.shopping_bag_rounded, size: 64, color: AppColors.textHint)),
                ),
                actions: [
                  Consumer<WishlistProvider>(
                    builder: (_, wishlist, __) {
                      final isWished = wishlist.isInWishlist(product.id);
                      return IconButton(
                        icon: Icon(isWished ? Icons.favorite_rounded : Icons.favorite_border_rounded, color: isWished ? AppColors.error : null),
                        onPressed: () async {
                          final result = await wishlist.toggle(product);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result ? 'Ditambahkan ke wishlist' : 'Dihapus dari wishlist')));
                          }
                        },
                      );
                    },
                  ),
                ],
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Category chip
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                        child: Text(product.categoryName, style: const TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w600)),
                      ),
                      const SizedBox(height: 12),
                      Text(product.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text(CurrencyFormatter.format(product.price), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primary)),
                      const SizedBox(height: 12),
                      // Rating & stock
                      Row(
                        children: [
                          if (product.averageRating != null) ...[
                            RatingStars(rating: product.averageRating!, size: 20),
                            const SizedBox(width: 6),
                            Text('${product.averageRating!.toStringAsFixed(1)} (${product.totalReviews ?? 0} ulasan)', style: TextStyle(color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary)),
                          ],
                          const Spacer(),
                          Text('Stok: ${product.stock}', style: TextStyle(color: product.stock > 0 ? AppColors.success : AppColors.error, fontWeight: FontWeight.w600)),
                        ],
                      ),
                      const SizedBox(height: 20),
                      // Description
                      if (product.description != null && product.description!.isNotEmpty) ...[
                        const Text('Deskripsi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        Text(product.description!, style: TextStyle(color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary, height: 1.5)),
                        const SizedBox(height: 24),
                      ],
                      const Divider(),
                      const SizedBox(height: 16),
                      // Reviews section
                      _buildReviewSection(context),
                      const SizedBox(height: 80), // Space for bottom button
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
      // Add to cart button
      bottomSheet: Consumer<ProductProvider>(
        builder: (_, p, __) {
          final product = p.selectedProduct;
          if (product == null) return const SizedBox();
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? AppColors.surfaceDark : AppColors.surface,
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, -2))],
            ),
            child: SafeArea(
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: Consumer<CartProvider>(
                  builder: (_, cart, __) => ElevatedButton.icon(
                    onPressed: product.stock <= 0 || cart.isActionLoading
                        ? null
                        : () async {
                            final success = await cart.addItem(product.id);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                content: Text(success ? 'Ditambahkan ke keranjang!' : cart.errorMessage ?? 'Gagal'),
                                backgroundColor: success ? AppColors.success : AppColors.error,
                              ));
                            }
                          },
                    icon: cart.isActionLoading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.add_shopping_cart_rounded),
                    label: Text(product.stock <= 0 ? 'Stok Habis' : 'Tambah ke Keranjang'),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildReviewSection(BuildContext context) {
    final auth = context.read<AuthProvider>();
    return Consumer<ReviewProvider>(
      builder: (_, reviewProv, __) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Ulasan Produk', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            // Review form (logged in only)
            if (auth.isLoggedIn) ...[
              ReviewForm(productId: widget.productId),
              const SizedBox(height: 24),
            ],
            // Review list
            if (reviewProv.isLoading && reviewProv.reviews.isEmpty)
              const LoadingIndicator()
            else if (reviewProv.reviews.isEmpty)
              const Padding(padding: EdgeInsets.symmetric(vertical: 24), child: Center(child: Text('Belum ada ulasan untuk produk ini', style: TextStyle(color: AppColors.textSecondary))))
            else
              ...reviewProv.reviews.map((review) {
                final isOwn = auth.userId == review.reviewer?.id || auth.userId == review.userId;
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(radius: 16, backgroundColor: AppColors.primary.withValues(alpha: 0.1), child: Text(review.reviewer?.fullName?.isNotEmpty == true ? review.reviewer!.fullName![0].toUpperCase() : '?', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 14))),
                            const SizedBox(width: 10),
                            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(review.reviewer?.fullName ?? 'Anonim', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                              Text(DateFormatter.timeAgo(review.createdAt), style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                            ])),
                            RatingStars(rating: review.rating.toDouble(), size: 14),
                            if (isOwn)
                              IconButton(
                                icon: const Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.error),
                                onPressed: () async {
                                  final confirm = await ConfirmDialog.show(context, title: 'Hapus Ulasan', message: 'Yakin ingin menghapus ulasan ini?', confirmColor: AppColors.error);
                                  if (confirm == true && context.mounted) {
                                    await reviewProv.deleteReview(review.id, widget.productId);
                                  }
                                },
                              ),
                          ],
                        ),
                        if (review.comment != null && review.comment!.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(review.comment!, style: const TextStyle(fontSize: 13, height: 1.4)),
                        ],
                      ],
                    ),
                  ),
                );
              }),
          ],
        );
      },
    );
  }
}
