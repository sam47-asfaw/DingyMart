import 'package:flutter/foundation.dart';

import '../data/local_store.dart';
import '../models/product.dart';
import '../models/shopper.dart';
import 'catalog.dart';

class Wishlist extends ChangeNotifier {
  Wishlist(this._store);

  final LocalStore _store;
  final Set<String> _ids = {};
  Catalog? _catalog;
  Shopper? _shopper;

  /// Called whenever the catalogue or the signed-in shopper changes.
  void update(Catalog catalog, Shopper shopper) {
    _catalog = catalog;
    if (_shopper?.id == shopper.id) {
      notifyListeners();
      return;
    }
    final guestIds = _shopper?.isGuest ?? false
        ? _ids.toList()
        : const <String>[];
    _shopper = shopper;
    _ids.clear();
    final saved = _store.read(_key);
    if (saved is List) _ids.addAll(saved.whereType<String>());
    if (guestIds.isNotEmpty && !shopper.isGuest) {
      _ids.addAll(guestIds);
      _store.remove('wishlist.${const Shopper.guest().id}');
      _save();
    }
    notifyListeners();
  }

  String get _key => 'wishlist.${_shopper!.id}';

  List<Product> get products => [for (final id in _ids) ?_catalog?.byId(id)];

  bool contains(Product product) => _ids.contains(product.id);

  /// Returns true when the product is on the list afterwards.
  bool toggle(Product product) {
    final added = !_ids.remove(product.id);
    if (added) _ids.add(product.id);
    _changed();
    return added;
  }

  void clear() {
    _ids.clear();
    _changed();
  }

  void _changed() {
    _save();
    notifyListeners();
  }

  void _save() => _store.write(_key, _ids.toList());
}
