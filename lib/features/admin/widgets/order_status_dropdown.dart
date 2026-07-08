import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class OrderStatusDropdown extends StatelessWidget {
  final String currentStatus;
  final Function(String) onChanged;
  const OrderStatusDropdown({super.key, required this.currentStatus, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final validTransitions = _getValidTransitions(currentStatus);
    if (validTransitions.isEmpty) {
      return Text(_labelFor(currentStatus), style: TextStyle(color: _colorFor(currentStatus), fontWeight: FontWeight.w600, fontSize: 12));
    }
    return PopupMenuButton<String>(
      onSelected: onChanged,
      itemBuilder: (_) => validTransitions.map((s) => PopupMenuItem(value: s, child: Row(children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: _colorFor(s), shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Text(_labelFor(s)),
      ]))).toList(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: _colorFor(currentStatus).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: _colorFor(currentStatus).withValues(alpha: 0.3)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(_labelFor(currentStatus), style: TextStyle(color: _colorFor(currentStatus), fontWeight: FontWeight.w600, fontSize: 12)),
          const SizedBox(width: 4),
          Icon(Icons.arrow_drop_down, size: 16, color: _colorFor(currentStatus)),
        ]),
      ),
    );
  }

  static List<String> _getValidTransitions(String current) {
    return switch (current.toLowerCase()) {
      'pending' => ['processing', 'cancelled'],
      'processing' => ['shipped', 'cancelled'],
      'shipped' => ['delivered'],
      _ => [], // delivered & cancelled are final
    };
  }

  static String _labelFor(String s) => switch (s.toLowerCase()) {
    'pending' => 'Menunggu',
    'processing' => 'Diproses',
    'shipped' => 'Dikirim',
    'delivered' => 'Selesai',
    'cancelled' => 'Dibatalkan',
    _ => s,
  };

  static Color _colorFor(String s) => switch (s.toLowerCase()) {
    'pending' => AppColors.pending,
    'processing' => AppColors.processing,
    'shipped' => AppColors.shipped,
    'delivered' => AppColors.delivered,
    'cancelled' => AppColors.cancelled,
    _ => AppColors.textSecondary,
  };
}
