import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../core/utils/notification_service.dart';
import '../../../providers/cart_provider.dart';
import '../../../providers/order_provider.dart';
import '../../auth/widgets/auth_text_field.dart';
import '../widgets/order_summary_card.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});
  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _addressController = TextEditingController();
  final _notesController = TextEditingController();

  @override
  void dispose() {
    _addressController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _checkout() async {
    if (!_formKey.currentState!.validate()) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Pesanan'),
        content: const Text('Apakah Anda yakin ingin membuat pesanan ini?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Ya, Pesan')),
        ],
      ),
    );

    if (confirm != true) return;
    if (!mounted) return;

    final orderProvider = context.read<OrderProvider>();
    final order = await orderProvider.checkout(
      shippingAddress: _addressController.text.trim(),
      notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
    );
    if (order != null && mounted) {
      // Tampilkan notifikasi lokal setelah checkout sukses (soal 5B)
      final shortId = order.id.length >= 8
          ? order.id.substring(0, 8).toUpperCase()
          : order.id.toUpperCase();
      await NotificationService.showNotification(
        title: '🎉 Pesanan Berhasil Dibuat!',
        body: 'No. Pesanan #$shortId sedang diproses. Terima kasih!',
      );
      if (!mounted) return;
      context.read<CartProvider>().loadCart();
      Navigator.of(context).pushReplacementNamed(AppRouter.checkoutSuccess, arguments: order.id);
    } else if (mounted && orderProvider.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(orderProvider.errorMessage!), backgroundColor: AppColors.error));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Consumer<CartProvider>(
        builder: (_, cart, __) {
          if (cart.cart == null || cart.cart!.isEmpty) {
            return const Center(child: Text('Keranjang kosong'));
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  OrderSummaryCard(cart: cart.cart!),
                  const SizedBox(height: 20),
                  AuthTextField(controller: _addressController, label: 'Alamat Pengiriman', hint: 'Masukkan alamat lengkap (min 10 karakter)', prefixIcon: Icons.location_on_outlined, validator: Validators.shippingAddress, maxLines: 3),
                  const SizedBox(height: 16),
                  AuthTextField(controller: _notesController, label: 'Catatan (opsional)', hint: 'Contoh: Tolong packing bubble wrap', prefixIcon: Icons.note_outlined, maxLines: 2),
                  const SizedBox(height: 24),
                  Consumer<OrderProvider>(
                    builder: (_, order, __) => SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: order.isCheckingOut ? null : _checkout,
                        child: order.isCheckingOut
                            ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : const Text('Buat Pesanan', style: TextStyle(fontSize: 16)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
