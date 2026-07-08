import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../core/widgets/app_shimmer.dart';
import '../../../providers/product_provider.dart';
import '../../../providers/category_provider.dart';
import '../widgets/product_card.dart';
import '../widgets/product_search_bar.dart';
import '../widgets/category_filter_chips.dart';
import '../widgets/sort_dropdown.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});
  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CategoryProvider>().loadCategories();
      context.read<ProductProvider>().loadProducts(refresh: true);
    });
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      context.read<ProductProvider>().loadMore();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ShopEase'),
        automaticallyImplyLeading: false,
        actions: [
          Consumer<ProductProvider>(
            builder: (_, p, __) => SortDropdown(currentSort: p.sort, onChanged: (s) => p.setSort(s)),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Consumer<ProductProvider>(
              builder: (_, p, __) => ProductSearchBar(
                initialValue: p.searchQuery,
                onSearch: (q) => p.setSearch(q.isEmpty ? null : q),
              ),
            ),
          ),
          // Category chips
          Consumer<ProductProvider>(
            builder: (_, p, __) => CategoryFilterChips(selectedId: p.categoryId, onSelected: (id) => p.setCategory(id)),
          ),
          const SizedBox(height: 8),
          // Product grid
          Expanded(
            child: Consumer<ProductProvider>(
              builder: (_, provider, __) {
                if (provider.status == ViewStatus.loading) {
                  return GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 0.62),
                    itemCount: 6,
                    itemBuilder: (_, __) => AppShimmer.productCard(context),
                  );
                }
                if (provider.status == ViewStatus.error) {
                  return ErrorView(message: provider.errorMessage ?? 'Terjadi kesalahan', onRetry: () => provider.loadProducts(refresh: true));
                }
                if (provider.status == ViewStatus.empty) {
                  return EmptyStateView(
                    icon: Icons.search_off_rounded,
                    title: 'Produk tidak ditemukan',
                    subtitle: 'Coba ubah kata kunci atau filter',
                    action: TextButton(onPressed: () => provider.clearFilters(), child: const Text('Reset Filter')),
                  );
                }
                return GridView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 0.62),
                  itemCount: provider.products.length + (provider.hasMore ? 1 : 0),
                  itemBuilder: (_, index) {
                    if (index >= provider.products.length) {
                      return const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator(strokeWidth: 2)));
                    }
                    return ProductCard(product: provider.products[index]);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
