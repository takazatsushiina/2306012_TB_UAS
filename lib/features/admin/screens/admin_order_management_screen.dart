import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/loading_indicator.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../providers/dashboard_provider.dart';
import '../widgets/order_status_dropdown.dart';

class AdminOrderManagementScreen extends StatefulWidget {
  const AdminOrderManagementScreen({super.key});
  @override
  State<AdminOrderManagementScreen> createState() => _AdminOrderManagementScreenState();
}

class _AdminOrderManagementScreenState extends State<AdminOrderManagementScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<DashboardProvider>().loadAllOrders(refresh: true));
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
        context.read<DashboardProvider>().loadMoreOrders();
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Pesanan')),
      body: Column(
        children: [
          // Filter chips
          SizedBox(
            height: 48,
            child: Consumer<DashboardProvider>(
              builder: (_, dash, __) => ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                children: [
                  _filterChip('Semua', null, dash.filterStatus, (s) => dash.setOrderFilter(s)),
                  const SizedBox(width: 8),
                  _filterChip('Menunggu', 'pending', dash.filterStatus, (s) => dash.setOrderFilter(s)),
                  const SizedBox(width: 8),
                  _filterChip('Diproses', 'processing', dash.filterStatus, (s) => dash.setOrderFilter(s)),
                  const SizedBox(width: 8),
                  _filterChip('Dikirim', 'shipped', dash.filterStatus, (s) => dash.setOrderFilter(s)),
                  const SizedBox(width: 8),
                  _filterChip('Selesai', 'delivered', dash.filterStatus, (s) => dash.setOrderFilter(s)),
                  const SizedBox(width: 8),
                  _filterChip('Dibatalkan', 'cancelled', dash.filterStatus, (s) => dash.setOrderFilter(s)),
                ],
              ),
            ),
          ),
          // Order list
          Expanded(
            child: Consumer<DashboardProvider>(
              builder: (_, dash, __) {
                if (dash.isLoadingOrders && dash.allOrders.isEmpty) return const LoadingIndicator();
                if (dash.errorMessage != null && dash.allOrders.isEmpty) return ErrorView(message: dash.errorMessage!, onRetry: () => dash.loadAllOrders(refresh: true));
                if (dash.allOrders.isEmpty) return const EmptyStateView(icon: Icons.receipt_long_outlined, title: 'Tidak ada pesanan');
                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: dash.allOrders.length + (dash.hasMoreOrders ? 1 : 0),
                  itemBuilder: (_, i) {
                    if (i >= dash.allOrders.length) return const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator(strokeWidth: 2)));
                    final order = dash.allOrders[i];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: isDark ? AppColors.cardDark : AppColors.surface, borderRadius: BorderRadius.circular(14),
                        boxShadow: isDark ? null : [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8)]),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          Text('#${order.orderNumber}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                          OrderStatusDropdown(
                            currentStatus: order.status,
                            onChanged: (newStatus) async {
                              final success = await dash.updateOrderStatus(order.id, newStatus);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                  content: Text(success ? 'Status berhasil diubah' : dash.errorMessage ?? 'Gagal mengubah status'),
                                  backgroundColor: success ? AppColors.success : AppColors.error,
                                ));
                              }
                            },
                          ),
                        ]),
                        const SizedBox(height: 8),
                        if (order.customerName != null) Text('Pembeli: ${order.customerName}', style: TextStyle(fontSize: 13, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary)),
                        Text(DateFormatter.formatFull(order.createdAt), style: TextStyle(fontSize: 12, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary)),
                        const SizedBox(height: 8),
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          order.displayItemCountOrNull != null
                              ? Text('${order.displayItemCountOrNull} item', style: const TextStyle(fontSize: 13))
                              : Text('Lihat detail', style: TextStyle(fontSize: 12, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary, fontStyle: FontStyle.italic)),
                          Text(CurrencyFormatter.format(order.totalAmount), style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                        ]),
                      ]),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String label, String? value, String? current, Function(String?) onTap) {
    final isSelected = current == value;
    return ChoiceChip(label: Text(label), selected: isSelected, onSelected: (_) => onTap(isSelected ? null : value));
  }
}
