import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/widgets/loading_indicator.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/theme/app_colors.dart';
import '../../../providers/cart_provider.dart';
import '../widgets/cart_item_tile.dart';
import '../widgets/cart_summary_bar.dart';

class CartScreen extends StatefulWidget {
  /// Callback untuk navigasi ke tab Produk saat keranjang kosong.
  /// Dipanggil oleh HomeScreen melalui IndexedStack.
  final VoidCallback? onBrowseProducts;
  const CartScreen({super.key, this.onBrowseProducts});
  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<CartProvider>().loadCart(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Keranjang'),
        automaticallyImplyLeading: false,
        actions: [
          Consumer<CartProvider>(
            builder: (_, cart, __) {
              if (cart.cart == null || cart.cart!.isEmpty) return const SizedBox();
              return IconButton(
                icon: const Icon(Icons.delete_sweep_rounded, color: AppColors.error),
                tooltip: 'Kosongkan',
                onPressed: () async {
                  final confirm = await ConfirmDialog.show(
                    context,
                    title: 'Kosongkan Keranjang',
                    message: 'Hapus semua item dari keranjang?',
                    confirmColor: AppColors.error,
                  );
                  if (confirm == true && context.mounted) cart.clearCart();
                },
              );
            },
          ),
        ],
      ),
      body: Consumer<CartProvider>(
        builder: (_, cart, __) {
          if (cart.status == CartStatus.loading) {
            return const LoadingIndicator(message: 'Memuat keranjang...');
          }
          if (cart.status == CartStatus.error) {
            return ErrorView(
              message: cart.errorMessage ?? 'Gagal memuat',
              onRetry: () => cart.loadCart(),
            );
          }
          if (cart.status == CartStatus.empty ||
              cart.cart == null ||
              cart.cart!.isEmpty) {
            return EmptyStateView(
              icon: Icons.shopping_cart_outlined,
              title: 'Keranjang masih kosong',
              subtitle: 'Ayo mulai belanja dan temukan produk favoritmu!',
              // Tombol "Lihat Produk" sekarang berfungsi navigasi ke tab Produk (soal 3B)
              action: ElevatedButton.icon(
                onPressed: widget.onBrowseProducts,
                icon: const Icon(Icons.storefront_rounded, size: 18),
                label: const Text('Lihat Produk'),
              ),
            );
          }
          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: cart.cart!.items.length,
                  itemBuilder: (_, i) {
                    final item = cart.cart!.items[i];
                    return CartItemTile(
                      item: item,
                      isLoading: cart.isActionLoading,
                      onQuantityChanged: (q) => cart.updateItem(item.id, q),
                      onDelete: () => cart.deleteItem(item.id),
                    );
                  },
                ),
              ),
              CartSummaryBar(
                total: cart.grandTotal,
                itemCount: cart.badgeCount,
                isLoading: cart.isActionLoading,
                onCheckout: () => Navigator.of(context).pushNamed(AppRouter.checkout),
              ),
            ],
          );
        },
      ),
    );
  }
}
