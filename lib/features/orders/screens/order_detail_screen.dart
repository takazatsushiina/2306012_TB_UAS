import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/loading_indicator.dart';
import '../../../core/widgets/error_view.dart';
import '../../../providers/order_provider.dart';
import '../widgets/order_status_badge.dart';

class OrderDetailScreen extends StatefulWidget {
  final String orderId;
  const OrderDetailScreen({super.key, required this.orderId});
  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<OrderProvider>().loadOrderDetail(widget.orderId));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Pesanan')),
      body: Consumer<OrderProvider>(
        builder: (_, provider, __) {
          if (provider.detailStatus == OrderStatus.loading) return const LoadingIndicator();
          if (provider.detailStatus == OrderStatus.error) return ErrorView(message: provider.errorMessage ?? 'Gagal', onRetry: () => provider.loadOrderDetail(widget.orderId));
          final order = provider.selectedOrder;
          if (order == null) return const SizedBox();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Text('#${order.orderNumber}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    OrderStatusBadge(status: order.status),
                  ]),
                  const SizedBox(height: 8),
                  Text(DateFormatter.formatFull(order.createdAt), style: TextStyle(color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary)),
                ]))),
                const SizedBox(height: 12),
                // Address
                if (order.shippingAddress != null) Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Row(children: [Icon(Icons.location_on_outlined, size: 18), SizedBox(width: 6), Text('Alamat Pengiriman', style: TextStyle(fontWeight: FontWeight.w600))]),
                  const SizedBox(height: 8),
                  Text(order.shippingAddress!, style: const TextStyle(height: 1.4)),
                  if (order.notes != null && order.notes!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text('Catatan: ${order.notes}', style: TextStyle(fontStyle: FontStyle.italic, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary)),
                  ],
                ]))),
                const SizedBox(height: 12),
                // Items
                Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Item Pesanan', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                  const SizedBox(height: 12),
                  if (order.items.isEmpty)
                    Text(
                      'Terdiri dari ${order.displayItemCount > 0 ? order.displayItemCount : 1} item pesanan',
                      style: const TextStyle(color: AppColors.textSecondary),
                    )
                  else
                    ...order.items.map((item) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(children: [
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(item.productName ?? 'Produk', style: const TextStyle(fontWeight: FontWeight.w500)),
                          Text('${item.quantity}x ${CurrencyFormatter.format(item.price)}', style: TextStyle(fontSize: 12, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary)),
                        ])),
                        Text(CurrencyFormatter.format(item.subtotal ?? (item.price ?? 0) * item.quantity)),
                      ]),
                    )),
                  const Divider(),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    const Text('Total', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Text(CurrencyFormatter.format(order.totalAmount), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: AppColors.primary)),
                  ]),
                ]))),
              ],
            ),
          );
        },
      ),
    );
  }
}
