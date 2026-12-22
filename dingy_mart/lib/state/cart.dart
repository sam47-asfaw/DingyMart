import 'dart:math';

import 'package:flutter/foundation.dart';

import '../data/local_store.dart';
import '../models/order.dart';
import '../models/product.dart';
import '../models/shopper.dart';
import 'catalog.dart';

/// Orders of [freeDeliveryFromCents] or more ship free.
const freeDeliveryFromCents = 5000;
const deliveryFeeCents = 500;

int deliveryFor(int subtotalCents) =>
    subtotalCents == 0 || subtotalCents >= freeDeliveryFromCents
    ? 0
    : deliveryFeeCents;

/// The shopper's cart. Only product ids and quantities are saved, so prices
/// and stock always come from the current catalogue.
class Cart extends ChangeNotifier {
  Cart(this._store);

  final LocalStore _store;
  final Map<String, int> _quantities = {};
  Catalog? _catalog;
  Shopper? _shopper;

  /// Called whenever the catalogue or the signed-in shopper changes.
  void update(Catalog catalog, Shopper shopper) {
    _catalog = catalog;
    if (_shopper?.id == shopper.id) {
      notifyListeners();
      return;
    }
    final guestItems = _shopper?.isGuest ?? false
        ? Map.of(_quantities)
        : const <String, int>{};
    _shopper = shopper;
    _quantities.clear();
    final saved = _store.read(_key);
    if (saved is Map) {
      saved.forEach((id, quantity) {
        if (id is String && quantity is int && quantity > 0) {
          _quantities[id] = quantity;
        }
      });
    }
    // What a guest picked comes along when they sign in.
    if (guestItems.isNotEmpty && !shopper.isGuest) {
      guestItems.forEach((id, quantity) {
        _quantities[id] = max(_quantities[id] ?? 0, quantity);
      });
      _store.remove('cart.${const Shopper.guest().id}');
      _save();
    }
    notifyListeners();
  }

  String get _key => 'cart.${_shopper!.id}';

  /// Items that are still for sale, each capped at what is in stock.
  List<CartLine> get lines {
    final catalog = _catalog;
    if (catalog == null) return const [];
    return [
      for (final MapEntry(key: id, value: quantity) in _quantities.entries)
        if (catalog.byId(id) case final product? when product.inStock)
          CartLine(product, min(quantity, product.stock)),
    ];
  }

  bool get isEmpty => lines.isEmpty;
  int get itemCount => lines.fold(0, (sum, line) => sum + line.quantity);
  int get subtotalCents => lines.fold(0, (sum, line) => sum + line.totalCents);
  int get deliveryCents => deliveryFor(subtotalCents);
  int get totalCents => subtotalCents + deliveryCents;

  int quantityOf(Product product) => _quantities[product.id] ?? 0;

  /// Returns false when the stock doesn't allow all of [quantity].
  bool add(Product product, [int quantity = 1]) {
    final wanted = quantityOf(product) + quantity;
    setQuantity(product, wanted);
    return wanted <= product.stock;
  }

  void setQuantity(Product product, int quantity) {
    final capped = min(quantity, product.stock);
    if (capped <= 0) {
      _quantities.remove(product.id);
    } else {
      _quantities[product.id] = capped;
    }
    _changed();
  }

  void remove(Product product) => setQuantity(product, 0);

  void clear() {
    _quantities.clear();
    _changed();
  }

  void _changed() {
    _save();
    notifyListeners();
  }

  void _save() => _store.write(_key, _quantities);
}
