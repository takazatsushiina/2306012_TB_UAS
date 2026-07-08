import 'package:flutter/material.dart';

class SortDropdown extends StatelessWidget {
  final String? currentSort;
  final Function(String?) onChanged;
  const SortDropdown({super.key, this.currentSort, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String?>(
      icon: const Icon(Icons.sort_rounded, size: 22),
      tooltip: 'Urutkan',
      onSelected: onChanged,
      itemBuilder: (_) => [
        PopupMenuItem(value: null, child: Text('Terbaru', style: TextStyle(fontWeight: currentSort == null ? FontWeight.bold : null))),
        PopupMenuItem(value: 'price_asc', child: Text('Harga Terendah', style: TextStyle(fontWeight: currentSort == 'price_asc' ? FontWeight.bold : null))),
        PopupMenuItem(value: 'price_desc', child: Text('Harga Tertinggi', style: TextStyle(fontWeight: currentSort == 'price_desc' ? FontWeight.bold : null))),
      ],
    );
  }
}
