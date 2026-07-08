import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/auth_provider.dart';
import '../products/screens/product_list_screen.dart';
import '../cart/screens/cart_screen.dart';
import '../orders/screens/order_history_screen.dart';
import '../auth/screens/profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  void _goToProducts() {
    setState(() => _currentIndex = 0);
  }

  List<Widget> get _pages => [
    const ProductListScreen(),
    CartScreen(onBrowseProducts: _goToProducts),
    const OrderHistoryScreen(),
    const ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    // Load cart for badge & refresh profile
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CartProvider>().loadCart();
      context.read<AuthProvider>().refreshProfile();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: Consumer<CartProvider>(
        builder: (_, cart, __) {
          return BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (idx) => setState(() => _currentIndex = idx),
            items: [
              const BottomNavigationBarItem(
                icon: Icon(Icons.storefront_rounded),
                label: 'Produk',
              ),
              BottomNavigationBarItem(
                icon: Badge(
                  isLabelVisible: cart.badgeCount > 0,
                  label: Text('${cart.badgeCount}', style: const TextStyle(fontSize: 10)),
                  child: const Icon(Icons.shopping_cart_rounded),
                ),
                label: 'Keranjang',
              ),
              const BottomNavigationBarItem(
                icon: Icon(Icons.receipt_long_rounded),
                label: 'Pesanan',
              ),
              const BottomNavigationBarItem(
                icon: Icon(Icons.person_rounded),
                label: 'Profil',
              ),
            ],
          );
        },
      ),
    );
  }
}
