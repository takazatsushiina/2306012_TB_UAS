import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ecommerce_app/data/models/product_model.dart';
import 'package:ecommerce_app/features/products/widgets/product_card.dart';

void main() {
  testWidgets('ProductCard displays product details correctly', (WidgetTester tester) async {
    final product = ProductModel(
      id: 'prod-1',
      name: 'Sepatu Running Nike',
      slug: 'sepatu-running-nike',
      description: 'Sepatu lari nyaman',
      price: 1200000,
      stock: 10,
      categoryId: 'cat-1',
      categories: {'name': 'Sepatu'},
      imageUrl: '',
      averageRating: 4.5,
      totalReviews: 20,
      createdAt: DateTime.now().toIso8601String(),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 180,
              height: 360,
              child: ProductCard(product: product),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Sepatu Running Nike'), findsOneWidget);
    expect(find.text('Sepatu'), findsOneWidget);
  });
}
