import 'dart:async';

import '../models/order.dart';
import '../models/product.dart';
import '../models/shopper.dart';
import 'backend.dart';
import 'local_store.dart';
import 'sample_products.dart';

/// Runs the whole shop on this device with sample products.
Backend demoBackend(LocalStore store) => Backend(
  catalog: const _SampleCatalog(),
  auth: _DemoAuth(store),
  orders: _LocalOrders(store),
  isDemo: true,
);

class _SampleCatalog implements CatalogRepository {
  const _SampleCatalog();

  @override
  Future<List<Product>> loadProducts() async => sampleProducts;
}

/// Accepts any email and password. The password is never checked or saved.
class _DemoAuth implements AuthRepository {
  _DemoAuth(this._store) {
    final email = _store.read(_key);
    if (email is String) _current = _shopper(email);
  }

  static const _key = 'demo.email';

  final LocalStore _store;
  final _changes = StreamController<Shopper>.broadcast();
  Shopper _current = const Shopper.guest();

  static Shopper _shopper(String email) =>
      Shopper(id: 'demo:${email.toLowerCase()}', email: email);

  @override
  Stream<Shopper> get shopper async* {
    yield _current;
    yield* _changes.stream;
  }

  @override
  Future<void> signIn(String email, String password) async {
    await _store.write(_key, email);
    _changes.add(_current = _shopper(email));
  }

  @override
  Future<void> signUp(String email, String password) => signIn(email, password);

  @override
  Future<void> signOut() async {
    await _store.remove(_key);
    _changes.add(_current = const Shopper.guest());
  }
}

class _LocalOrders implements OrderRepository {
  _LocalOrders(this._store);

  final LocalStore _store;

  String _key(Shopper shopper) => 'orders.${shopper.id}';

  @override
  Future<List<Order>> loadOrders(Shopper shopper) async {
    final saved = _store.read(_key(shopper));
    if (saved is! List) return [];
    return [
      for (final order in saved)
        Order.fromJson(Map<String, dynamic>.from(order as Map)),
    ];
  }

  @override
  Future<void> placeOrder(Shopper shopper, Order order) async {
    final orders = [order, ...await loadOrders(shopper)];
    await _store.write(_key(shopper), [
      for (final order in orders) order.toJson(),
    ]);
  }
}
