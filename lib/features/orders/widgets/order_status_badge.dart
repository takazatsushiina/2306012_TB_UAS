import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class OrderStatusBadge extends StatelessWidget {
  final String status;
  const OrderStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final (color, label) = _getStatusInfo(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)),
      child: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 11)),
    );
  }

  static (Color, String) _getStatusInfo(String status) {
    return switch (status.toLowerCase()) {
      'pending' => (AppColors.pending, 'Menunggu'),
      'processing' => (AppColors.processing, 'Diproses'),
      'shipped' => (AppColors.shipped, 'Dikirim'),
      'delivered' => (AppColors.delivered, 'Selesai'),
      'cancelled' => (AppColors.cancelled, 'Dibatalkan'),
      _ => (AppColors.textSecondary, status),
    };
  }

  static Color getColor(String status) => _getStatusInfo(status).$1;
  static String getLabel(String status) => _getStatusInfo(status).$2;
}
