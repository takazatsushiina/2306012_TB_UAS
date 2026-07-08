import 'package:flutter/material.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/auth/screens/profile_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/products/screens/product_list_screen.dart';
import '../../features/products/screens/product_detail_screen.dart';
import '../../features/cart/screens/cart_screen.dart';
import '../../features/checkout/screens/checkout_screen.dart';
import '../../features/checkout/screens/checkout_success_screen.dart';
import '../../features/orders/screens/order_history_screen.dart';
import '../../features/orders/screens/order_detail_screen.dart';
import '../../features/admin/screens/admin_dashboard_screen.dart';
import '../../features/admin/screens/admin_top_products_screen.dart';
import '../../features/admin/screens/admin_order_management_screen.dart';
import '../../features/wishlist/screens/wishlist_screen.dart';

class AppRouter {
  AppRouter._();

  // Route names
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String profile = '/profile';
  static const String productList = '/products';
  static const String productDetail = '/products/detail';
  static const String cart = '/cart';
  static const String checkout = '/checkout';
  static const String checkoutSuccess = '/checkout/success';
  static const String orderHistory = '/orders';
  static const String orderDetail = '/orders/detail';
  static const String adminDashboard = '/admin';
  static const String adminTopProducts = '/admin/top-products';
  static const String adminOrderManagement = '/admin/orders';
  static const String wishlist = '/wishlist';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return _buildRoute(const SplashScreen(), settings);
      case login:
        return _buildRoute(const LoginScreen(), settings);
      case register:
        return _buildRoute(const RegisterScreen(), settings);
      case home:
        return _buildRoute(const HomeScreen(), settings);
      case profile:
        return _buildRoute(const ProfileScreen(), settings);
      case productList:
        return _buildRoute(const ProductListScreen(), settings);
      case productDetail:
        final productId = settings.arguments is String
            ? settings.arguments as String
            : (settings.arguments?.toString() ?? '');
        if (productId.isEmpty) {
          return _buildRoute(const ProductListScreen(), settings);
        }
        return _buildRoute(
            ProductDetailScreen(productId: productId), settings);
      case cart:
        return _buildRoute(const CartScreen(), settings);
      case checkout:
        return _buildRoute(const CheckoutScreen(), settings);
      case checkoutSuccess:
        final orderId = settings.arguments?.toString();
        return _buildRoute(
            CheckoutSuccessScreen(orderId: orderId), settings);
      case orderHistory:
        return _buildRoute(const OrderHistoryScreen(), settings);
      case orderDetail:
        final orderId = settings.arguments is String
            ? settings.arguments as String
            : (settings.arguments?.toString() ?? '');
        if (orderId.isEmpty) {
          return _buildRoute(const OrderHistoryScreen(), settings);
        }
        return _buildRoute(
            OrderDetailScreen(orderId: orderId), settings);
      case adminDashboard:
        return _buildRoute(const AdminDashboardScreen(), settings);
      case adminTopProducts:
        return _buildRoute(const AdminTopProductsScreen(), settings);
      case adminOrderManagement:
        return _buildRoute(const AdminOrderManagementScreen(), settings);
      case wishlist:
        return _buildRoute(const WishlistScreen(), settings);
      default:
        return _buildRoute(
          Scaffold(
            body: Center(
              child: Text('Route tidak ditemukan: ${settings.name}'),
            ),
          ),
          settings,
        );
    }
  }

  static MaterialPageRoute _buildRoute(Widget page, RouteSettings settings) {
    return MaterialPageRoute(
      builder: (_) => page,
      settings: settings,
    );
  }
}
