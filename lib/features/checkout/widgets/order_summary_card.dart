import 'package:flutter/material.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/cart_model.dart';

class OrderSummaryCard extends StatelessWidget {
  final CartModel cart;
  const OrderSummaryCard({super.key, required this.cart});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Ringkasan Pesanan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ...cart.items.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(children: [
                Expanded(child: Text('${item.productName ?? "Produk"} x${item.quantity}', style: const TextStyle(fontSize: 13))),
                Text(CurrencyFormatter.format(item.subtotal ?? (item.productPrice ?? 0) * item.quantity), style: const TextStyle(fontSize: 13)),
              ]),
            )),
            const Divider(),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Total', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              Text(CurrencyFormatter.format(cart.grandTotal), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primary)),
            ]),
          ],
        ),
      ),
    );
  }
}
