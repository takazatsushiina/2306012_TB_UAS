import 'package:flutter/material.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/theme/app_colors.dart';

class CheckoutSuccessScreen extends StatelessWidget {
  final String? orderId;
  const CheckoutSuccessScreen({super.key, this.orderId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 100, height: 100,
                  decoration: BoxDecoration(color: AppColors.success.withValues(alpha: 0.1), shape: BoxShape.circle),
                  child: const Icon(Icons.check_circle_rounded, size: 64, color: AppColors.success),
                ),
                const SizedBox(height: 24),
                const Text('Pesanan Berhasil!', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('Terima kasih atas pesanan Anda', style: TextStyle(color: Theme.of(context).brightness == Brightness.dark ? AppColors.textSecondaryDark : AppColors.textSecondary)),
                if (orderId != null) ...[
                  const SizedBox(height: 12),
                  Text('No. Pesanan: #${orderId!.length >= 8 ? orderId!.substring(0, 8).toUpperCase() : orderId!.toUpperCase()}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                ],
                const SizedBox(height: 32),
                SizedBox(width: double.infinity, height: 48, child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil(AppRouter.home, (_) => false),
                  child: const Text('Kembali ke Beranda'),
                )),
                const SizedBox(height: 12),
                if (orderId != null) TextButton(
                  onPressed: () {
                    Navigator.of(context).pushReplacementNamed(AppRouter.orderDetail, arguments: orderId);
                  },
                  child: const Text('Lihat Detail Pesanan'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
