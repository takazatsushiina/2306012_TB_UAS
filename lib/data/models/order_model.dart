import 'order_item_model.dart';

class OrderModel {
  final String id;
  final String? userId;
  final String status;
  final double totalAmount;
  final String? shippingAddress;
  final String? notes;
  final List<OrderItemModel> items;
  final String? createdAt;
  final String? updatedAt;
  // For admin — user info
  final Map<String, dynamic>? user;

  final int? rawItemCount;

  OrderModel({
    required this.id,
    this.userId,
    required this.status,
    required this.totalAmount,
    this.shippingAddress,
    this.notes,
    this.items = const [],
    this.createdAt,
    this.updatedAt,
    this.user,
    this.rawItemCount,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    List<dynamic> extractItems(Map<String, dynamic> map) {
      final keys = [
        'items',
        'order_items',
        'orderItems',
        'order_details',
        'orderDetails',
        'products',
        'cart_items',
        'cartItems',
        'details',
      ];
      for (final key in keys) {
        if (map[key] is List) {
          return map[key] as List<dynamic>;
        }
      }
      return [];
    }

    int? extractCount(Map<String, dynamic> map) {
      // Cek field count langsung (paling umum)
      final directKeys = [
        'total_items',
        'totalItems',
        'item_count',
        'itemCount',
        'total_quantity',
        'totalQuantity',
        'quantity',
        'count',
      ];
      for (final key in directKeys) {
        final val = map[key];
        if (val is num && val > 0) return val.toInt();
        if (val is String) {
          final p = int.tryParse(val);
          if (p != null && p > 0) return p;
        }
      }

      // Pola Prisma: _count.order_items atau _count.items
      final countObj = map['_count'];
      if (countObj is Map) {
        final countMap = Map<String, dynamic>.from(countObj);
        final countKeys = ['order_items', 'orderItems', 'items', 'details'];
        for (final key in countKeys) {
          final val = countMap[key];
          if (val is num && val > 0) return val.toInt();
        }
        // Jika ada _count dengan nilai apapun, ambil nilai pertamanya
        if (countMap.isNotEmpty) {
          final firstVal = countMap.values.first;
          if (firstVal is num && firstVal > 0) return firstVal.toInt();
        }
      }

      return null;
    }

    Map<String, dynamic>? extractMap(dynamic val) {
      if (val == null) return null;
      if (val is Map<String, dynamic>) return val;
      if (val is Map) return Map<String, dynamic>.from(val);
      if (val is List && val.isNotEmpty) {
        final first = val.first;
        if (first is Map<String, dynamic>) return first;
        if (first is Map) return Map<String, dynamic>.from(first);
      }
      return null;
    }

    final itemsList = extractItems(json);
    return OrderModel(
      id: json['id']?.toString() ?? '',
      userId: json['user_id']?.toString(),
      status: json['status']?.toString() ?? 'pending',
      totalAmount: json['total_amount'] != null
          ? (json['total_amount'] as num).toDouble()
          : json['total_price'] != null
              ? (json['total_price'] as num).toDouble()
              : 0,
      shippingAddress: json['shipping_address']?.toString(),
      notes: json['notes']?.toString(),
      items: itemsList
          .map((e) => extractMap(e))
          .where((m) => m != null)
          .map((m) => OrderItemModel.fromJson(m!))
          .toList(),
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
      user: extractMap(json['user']) ?? extractMap(json['profiles']),
      rawItemCount: extractCount(json),
    );
  }

  /// Menampilkan jumlah item pesanan yang akurat.
  /// Prioritas: items yang ter-load > rawItemCount dari API > null (tampilkan '-')
  int? get displayItemCountOrNull {
    if (items.isNotEmpty) {
      final totalQty = items.fold<int>(0, (sum, item) => sum + item.quantity);
      return totalQty > 0 ? totalQty : items.length;
    }
    if (rawItemCount != null && rawItemCount! > 0) {
      return rawItemCount!;
    }
    return null; // Tidak diketahui — API tidak mengembalikan count
  }

  /// Getter lama dipertahankan untuk kompatibilitas, gunakan displayItemCountOrNull
  int get displayItemCount => displayItemCountOrNull ?? 0;

  /// Nomor pesanan: 8 karakter pertama UUID
  String get orderNumber => id.length >= 8 ? id.substring(0, 8).toUpperCase() : id.toUpperCase();

  String? get customerName {
    if (user == null) return null;
    return user!['full_name'] ?? user!['email'];
  }
}
