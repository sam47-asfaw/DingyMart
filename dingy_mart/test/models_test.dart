import 'package:dingy_mart/data/sample_products.dart';
import 'package:dingy_mart/models/category.dart';
import 'package:dingy_mart/models/money.dart';
import 'package:dingy_mart/models/order.dart';
import 'package:dingy_mart/models/product.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('money reads like a price tag', () {
    expect(formatMoney(0), r'$0');
    expect(formatMoney(1950), r'$19.50');
    expect(formatMoney(1905), r'$19.05');
    expect(formatMoney(129900), r'$1,299');
    expect(formatMoney(123456789), r'$1,234,567.89');
  });

  test('a Firestore product with missing fields still loads', () {
    final product = Product.fromJson('doc-1', {'name': 'Mug', 'price': 4.35});
    expect(product.id, 'doc-1');
    expect(product.priceCents, 435);
    expect(product.category, isNull);
    expect(product.isOnSale, isFalse);
  });

  test('a discount needs a sale and a higher old price', () {
    Product at(int? old, {bool sale = true}) => Product(
      id: 'x',
      name: 'x',
      description: '',
      category: null,
      imageUrl: '',
      priceCents: 7500,
      oldPriceCents: old,
      isOnSale: sale,
    );
    expect(at(10000).discountPercent, 25);
    expect(at(10000, sale: false).discountPercent, isNull);
    expect(at(7000).discountPercent, isNull);
    expect(at(null).discountPercent, isNull);
  });

  test('an order survives saving and loading', () {
    final order = Order(
      id: 'DM-1',
      placedAt: DateTime(2026, 1, 2, 3, 4),
      lines: [OrderLine.fromCart(CartLine(sampleProducts.first, 2))],
      deliveryCents: 500,
      address: const DeliveryAddress(
        name: 'Abebe',
        phone: '0911000000',
        street: 'Bole',
        city: 'Addis Ababa',
      ),
      payment: PaymentMethod.mobileMoney,
    );
    final copy = Order.fromJson(order.toJson());
    expect(copy.toJson(), order.toJson());
    expect(copy.placedAt, order.placedAt);
    expect(copy.totalCents, sampleProducts.first.priceCents * 2 + 500);
  });

  test('sample products are complete and have their pictures', () async {
    expect({for (final p in sampleProducts) p.id}, hasLength(30));
    for (final category in Category.values) {
      expect(sampleProducts.where((p) => p.category == category), isNotEmpty);
      await rootBundle.load(category.image);
    }
    for (final product in sampleProducts) {
      expect(product.isOnSale, product.discountPercent != null);
      await rootBundle.load(product.imageUrl);
    }
  });
}
