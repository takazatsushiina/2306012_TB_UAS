import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/cart_item_model.dart';
import 'quantity_stepper.dart';

class CartItemTile extends StatelessWidget {
  final CartItemModel item;
  final Function(int) onQuantityChanged;
  final VoidCallback onDelete;
  final bool isLoading;

  const CartItemTile({super.key, required this.item, required this.onQuantityChanged, required this.onDelete, this.isLoading = false});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        boxShadow: isDark ? null : [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8)],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 72, height: 72,
              child: item.productImageUrl != null && item.productImageUrl!.isNotEmpty
                  ? CachedNetworkImage(imageUrl: item.productImageUrl!, fit: BoxFit.cover, errorWidget: (_, __, ___) => Container(color: AppColors.shimmerBase, child: const Icon(Icons.image_not_supported, size: 24)))
                  : Container(color: isDark ? AppColors.shimmerBaseDark : AppColors.shimmerBase, child: const Icon(Icons.shopping_bag, size: 24)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(item.productName ?? 'Produk', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
            const SizedBox(height: 4),
            Text(CurrencyFormatter.format(item.productPrice), style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                QuantityStepper(quantity: item.quantity, onChanged: onQuantityChanged, isLoading: isLoading),
                IconButton(icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error, size: 20), onPressed: onDelete),
              ],
            ),
          ])),
        ],
      ),
    );
  }
}
