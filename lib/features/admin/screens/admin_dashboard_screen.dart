import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/loading_indicator.dart';
import '../../../providers/dashboard_provider.dart';
import '../widgets/stat_card.dart';
import '../widgets/top_products_chart.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});
  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<DashboardProvider>().loadDashboard());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Dashboard')),
      body: Consumer<DashboardProvider>(
        builder: (_, dash, __) {
          if (dash.isLoadingStats && dash.stats == null) return const LoadingIndicator(message: 'Memuat dashboard...');
          return RefreshIndicator(
            onRefresh: () => dash.loadDashboard(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                // Stat cards
                if (dash.stats != null) GridView.count(
                  crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 1.4,
                  children: [
                    StatCard(title: 'Total Produk', value: '${dash.stats!.totalProducts}', icon: Icons.inventory_2_rounded, color: AppColors.primary),
                    StatCard(title: 'Total Pesanan', value: '${dash.stats!.totalOrders}', icon: Icons.receipt_long_rounded, color: AppColors.info),
                    StatCard(title: 'Total Pengguna', value: '${dash.stats!.totalUsers}', icon: Icons.people_rounded, color: AppColors.shipped),
                    StatCard(title: 'Pendapatan', value: CurrencyFormatter.format(dash.stats!.totalRevenue), icon: Icons.payments_rounded, color: AppColors.success),
                    // Pesanan pending — wajib ditampilkan sesuai soal UAS 5A
                    StatCard(title: 'Pesanan Pending', value: '${dash.stats!.pendingOrders}', icon: Icons.hourglass_empty_rounded, color: AppColors.pending),
                  ],
                ),
                const SizedBox(height: 24),
                // Top products chart
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  const Text('Produk Terlaris', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                  TextButton(
                    onPressed: () => Navigator.of(context).pushNamed(AppRouter.adminTopProducts),
                    child: const Text('Lihat Semua'),
                  ),
                ]),
                const SizedBox(height: 8),
                if (dash.isLoadingTopProducts) const Center(child: CircularProgressIndicator(strokeWidth: 2))
                else TopProductsChart(products: dash.topProducts),
                const SizedBox(height: 24),
                // Quick action
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  const Text('Kelola Pesanan', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                  TextButton(
                    onPressed: () => Navigator.of(context).pushNamed(AppRouter.adminOrderManagement),
                    child: const Text('Lihat Semua'),
                  ),
                ]),
                // Orders by status summary
                if (dash.stats != null) Wrap(
                  spacing: 8, runSpacing: 8,
                  children: dash.stats!.ordersByStatus.entries.map((e) => Chip(
                    label: Text('${_statusLabel(e.key)}: ${e.value}', style: const TextStyle(fontSize: 12)),
                    backgroundColor: _statusColor(e.key).withValues(alpha: 0.1),
                  )).toList(),
                ),
              ]),
            ),
          );
        },
      ),
    );
  }

  String _statusLabel(String s) => switch (s.toLowerCase()) {
    'pending' => 'Menunggu', 'processing' => 'Diproses', 'shipped' => 'Dikirim',
    'delivered' => 'Selesai', 'cancelled' => 'Dibatalkan', _ => s,
  };

  Color _statusColor(String s) => switch (s.toLowerCase()) {
    'pending' => AppColors.pending, 'processing' => AppColors.processing,
    'shipped' => AppColors.shipped, 'delivered' => AppColors.delivered,
    'cancelled' => AppColors.cancelled, _ => AppColors.textSecondary,
  };
}
