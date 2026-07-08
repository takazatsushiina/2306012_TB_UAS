import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/product_model.dart';
import '../../../providers/wishlist_provider.dart';

class WishlistButton extends StatelessWidget {
  final ProductModel product;
  final double size;
  const WishlistButton({super.key, required this.product, this.size = 22});

  @override
  Widget build(BuildContext context) {
    return Consumer<WishlistProvider>(
      builder: (_, provider, __) {
        final isWished = provider.isInWishlist(product.id);
        return IconButton(
          icon: Icon(
            isWished ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            color: isWished ? AppColors.error : null,
            size: size,
          ),
          onPressed: () async {
            final result = await provider.toggle(product);
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(result
                      ? 'Ditambahkan ke wishlist'
                      : 'Dihapus dari wishlist'),
                  duration: const Duration(seconds: 1),
                ),
              );
            }
          },
        );
      },
    );
  }
}
