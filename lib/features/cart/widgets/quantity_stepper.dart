import 'package:flutter/material.dart';

class QuantityStepper extends StatelessWidget {
  final int quantity;
  final Function(int) onChanged;
  final bool isLoading;
  const QuantityStepper({super.key, required this.quantity, required this.onChanged, this.isLoading = false});

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      _btn(Icons.remove, () { if (quantity > 1) onChanged(quantity - 1); }),
      Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Text('$quantity', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15))),
      _btn(Icons.add, () => onChanged(quantity + 1)),
    ]);
  }

  Widget _btn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: Container(
        width: 32, height: 32,
        decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(8)),
        child: Icon(icon, size: 16),
      ),
    );
  }
}
