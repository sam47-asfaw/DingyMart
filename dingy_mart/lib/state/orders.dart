import 'package:flutter/foundation.dart';

import '../data/backend.dart';
import '../data/local_store.dart';
import '../models/order.dart';
import '../models/shopper.dart';
import 'catalog.dart' show LoadStatus;

/// The shopper's past orders and last delivery address.
class Orders extends ChangeNotifier {
  Orders(this._repository, this._store);

  final OrderRepository _repository;
  final LocalStore _store;
  Shopper? _shopper;
  LoadStatus _status = LoadStatus.loading;
  List<Order> _orders = const [];
  DeliveryAddress? _address;

  LoadStatus get status => _status;
  List<Order> get orders => _orders;
  DeliveryAddress? get address => _address;

  void update(Shopper shopper) {
    if (_shopper?.id == shopper.id) return;
    _shopper = shopper;
    _orders = const [];
    final saved = _store.read(_addressKey);
    _address = saved is Map
        ? DeliveryAddress.fromJson(Map<String, dynamic>.from(saved))
        : null;
    _status = LoadStatus.loading;
    notifyListeners();
    _load(shopper);
  }

  String get _addressKey => 'address.${_shopper!.id}';

  Future<void> reload() {
    _status = LoadStatus.loading;
    notifyListeners();
    return _load(_shopper!);
  }

  Future<void> _load(Shopper shopper) async {
    List<Order> loaded = const [];
    var status = LoadStatus.ready;
    try {
      loaded = await _repository.loadOrders(shopper);
    } catch (error) {
      debugPrint('Could not load orders: $error');
      status = LoadStatus.failed;
    }
    if (_shopper?.id != shopper.id) return; // Someone else signed in meanwhile.
    _orders = loaded;
    _status = status;
    notifyListeners();
  }

  void saveAddress(DeliveryAddress address) {
    _address = address;
    _store.write(_addressKey, address.toJson());
    notifyListeners();
  }

  /// Saves the order, or throws a [ShopException] and leaves everything as is.
  Future<Order> place({
    required List<CartLine> lines,
    required int deliveryCents,
    required DeliveryAddress address,
    required PaymentMethod payment,
  }) async {
    final now = DateTime.now();
    final order = Order(
      id: 'DM-${now.millisecondsSinceEpoch.toRadixString(36).toUpperCase()}',
      placedAt: now,
      lines: [for (final line in lines) OrderLine.fromCart(line)],
      deliveryCents: deliveryCents,
      address: address,
      payment: payment,
    );
    try {
      await _repository.placeOrder(_shopper!, order);
    } catch (error) {
      debugPrint('Could not place order: $error');
      throw const ShopException(
        'The order didn’t go through. Check your connection and try again.',
      );
    }
    _orders = [order, ..._orders];
    saveAddress(address);
    return order;
  }
}
