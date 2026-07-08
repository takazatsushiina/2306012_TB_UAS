import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/widgets/loading_indicator.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../providers/order_provider.dart';
import '../widgets/order_card.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});
  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<OrderProvider>().loadOrders(refresh: true));
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
        context.read<OrderProvider>().loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Pesanan'), automaticallyImplyLeading: false),
      body: Consumer<OrderProvider>(
        builder: (_, provider, __) {
          if (provider.status == OrderStatus.loading) return const LoadingIndicator(message: 'Memuat pesanan...');
          if (provider.status == OrderStatus.error) return ErrorView(message: provider.errorMessage ?? 'Gagal memuat', onRetry: () => provider.loadOrders(refresh: true));
          if (provider.status == OrderStatus.empty) return const EmptyStateView(icon: Icons.receipt_long_outlined, title: 'Belum ada pesanan', subtitle: 'Pesanan Anda akan muncul di sini');
          return RefreshIndicator(
            onRefresh: () => provider.loadOrders(refresh: true),
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: provider.orders.length + (provider.hasMore ? 1 : 0),
              itemBuilder: (_, i) {
                if (i >= provider.orders.length) return const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator(strokeWidth: 2)));
                return OrderCard(order: provider.orders[i]);
              },
            ),
          );
        },
      ),
    );
  }
}
