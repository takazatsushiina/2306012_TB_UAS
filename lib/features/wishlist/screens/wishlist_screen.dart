import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../providers/wishlist_provider.dart';
import '../../products/widgets/product_card.dart';

class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key});
  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WishlistProvider>().loadWishlist();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Wishlist Saya'),
        actions: [
          Consumer<WishlistProvider>(
            builder: (_, prov, __) {
              if (prov.items.isEmpty) return const SizedBox();
              return IconButton(
                icon: const Icon(Icons.delete_sweep_rounded, color: AppColors.error),
                tooltip: 'Hapus Semua',
                onPressed: () async {
                  final confirm = await ConfirmDialog.show(
                    context,
                    title: 'Kosongkan Wishlist',
                    message: 'Hapus semua produk dari wishlist?',
                    confirmColor: AppColors.error,
                  );
                  if (confirm == true && context.mounted) {
                    await prov.clear();
                  }
                },
              );
            },
          ),
        ],
      ),
      body: Consumer<WishlistProvider>(
        builder: (_, prov, __) {
          if (prov.items.isEmpty) {
            return const EmptyStateView(
              icon: Icons.favorite_border_rounded,
              title: 'Wishlist masih kosong',
              subtitle: 'Simpan produk favoritmu di sini agar mudah dicari nanti',
            );
          }
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.62,
            ),
            itemCount: prov.items.length,
            itemBuilder: (_, index) => ProductCard(product: prov.items[index]),
          );
        },
      ),
    );
  }
}
