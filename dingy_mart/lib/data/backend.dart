import '../models/order.dart';
import '../models/product.dart';
import '../models/shopper.dart';

/// A problem worth showing to the shopper, already in plain words.
class ShopException implements Exception {
  const ShopException(this.message);
  final String message;

  @override
  String toString() => message;
}

abstract interface class CatalogRepository {
  Future<List<Product>> loadProducts();
}

abstract interface class AuthRepository {
  /// Emits the current shopper on listen and again after every change.
  Stream<Shopper> get shopper;

  Future<void> signIn(String email, String password);
  Future<void> signUp(String email, String password);
  Future<void> signOut();
}

abstract interface class OrderRepository {
  /// Newest first.
  Future<List<Order>> loadOrders(Shopper shopper);
  Future<void> placeOrder(Shopper shopper, Order order);
}

/// Everything the app needs from the outside world.
class Backend {
  const Backend({
    required this.catalog,
    required this.auth,
    required this.orders,
    required this.isDemo,
  });

  final CatalogRepository catalog;
  final AuthRepository auth;
  final OrderRepository orders;

  /// True when the app runs on sample data and no order reaches anyone.
  final bool isDemo;
}
