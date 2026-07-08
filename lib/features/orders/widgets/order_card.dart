import 'package:flutter/material.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/order_model.dart';
import 'order_status_badge.dart';

class OrderCard extends StatelessWidget {
  final OrderModel order;
  final bool showCustomer;
  const OrderCard({super.key, required this.order, this.showCustomer = false});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: () => Navigator.of(context).pushNamed(AppRouter.orderDetail, arguments: order.id),
      child: Container(
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardDark : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          boxShadow: isDark ? null : [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('#${order.orderNumber}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                OrderStatusBadge(status: order.status),
              ],
            ),
            const SizedBox(height: 8),
            if (showCustomer && order.customerName != null)
              Text('Pembeli: ${order.customerName}', style: TextStyle(fontSize: 13, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary)),
            Text(DateFormatter.formatFull(order.createdAt), style: TextStyle(fontSize: 12, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary)),
            const SizedBox(height: 8),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              // Tampilkan jumlah item jika tersedia, atau teks fallback
              order.displayItemCountOrNull != null
                  ? Text('${order.displayItemCountOrNull} item', style: const TextStyle(fontSize: 13))
                  : Text('Tap untuk lihat detail', style: TextStyle(fontSize: 12, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary, fontStyle: FontStyle.italic)),
              Text(CurrencyFormatter.format(order.totalAmount), style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
            ]),
          ],
        ),
      ),
    );
  }
}
