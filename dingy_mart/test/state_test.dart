import 'package:dingy_mart/data/backend.dart';
import 'package:dingy_mart/data/local_store.dart';
import 'package:dingy_mart/data/sample_products.dart';
import 'package:dingy_mart/models/category.dart';
import 'package:dingy_mart/models/product.dart';
import 'package:dingy_mart/models/shopper.dart';
import 'package:dingy_mart/state/cart.dart';
import 'package:dingy_mart/state/catalog.dart';
import 'package:dingy_mart/state/wishlist.dart';
import 'package:flutter_test/flutter_test.dart';

class _Products implements CatalogRepository {
  bool fail = false;

  @override
  Future<List<Product>> loadProducts() async =>
      fail ? throw Exception('offline') : sampleProducts;
}

Future<Catalog> _loadedCatalog() async {
  final catalog = Catalog(_Products());
  await pumpEventQueue();
  return catalog;
}

const _guest = Shopper.guest();
const _sara = Shopper(id: 'sara', email: 'sara@example.com');
const _dawit = Shopper(id: 'dawit', email: 'dawit@example.com');

void main() {
  group('catalogue', () {
    test('search finds partial words in any case, names first', () async {
      final catalog = await _loadedCatalog();
      expect(catalog.search('PHONE').first.name, contains('Phone'));
      expect(catalog.search('coffee').single.id, 'jebena');
      expect(catalog.search('leather boots').first.id, 'leather-boots');
      expect(catalog.search('   '), isEmpty);
      expect(catalog.search('zzz'), isEmpty);
    });

    test('sorting by price', () async {
      final catalog = await _loadedCatalog();
      final prices = [
        for (final p in catalog.inCategory(
          Category.mobiles,
          sort: ProductSort.priceHigh,
        ))
          p.priceCents,
      ];
      expect(prices, [129900, 82900, 64900]);
    });

    test('a failed load can be retried', () async {
      final repository = _Products()..fail = true;
      final catalog = Catalog(repository);
      await pumpEventQueue();
      expect(catalog.status, LoadStatus.failed);
      repository.fail = false;
      await catalog.load();
      expect(catalog.status, LoadStatus.ready);
    });
  });

  group('cart', () {
    late Catalog catalog;
    late LocalStore store;
    late Cart cart;

    setUp(() async {
      catalog = await _loadedCatalog();
      store = LocalStore.inMemory();
      cart = Cart(store)..update(catalog, _guest);
    });

    test('adding twice raises the quantity instead of a second row', () {
      final jeans = catalog.byId('jeans')!;
      cart
        ..add(jeans)
        ..add(jeans, 2);
      expect(cart.lines, hasLength(1));
      expect(cart.itemCount, 3);
      expect(cart.subtotalCents, 3 * 4800);
    });

    test('never holds more than the stock', () {
      final fold = catalog.byId('phone-fold')!; // 3 in stock
      expect(cart.add(fold, 2), isTrue);
      expect(cart.add(fold, 2), isFalse);
      expect(cart.itemCount, 3);
      expect(cart.add(catalog.byId('training-cap')!), isFalse); // sold out
      expect(cart.lines, hasLength(1));
    });

    test('delivery is free from fifty dollars', () {
      expect(deliveryFor(0), 0);
      expect(deliveryFor(4999), 500);
      expect(deliveryFor(5000), 0);
    });

    test('is still there after a restart', () {
      cart.add(catalog.byId('jebena')!, 2);
      final reopened = Cart(store)..update(catalog, _guest);
      expect(reopened.itemCount, 2);
    });

    test('a guest cart follows them in, and accounts stay separate', () {
      cart.add(catalog.byId('jebena')!);
      cart.update(catalog, _sara);
      expect(cart.itemCount, 1);
      cart.update(catalog, _dawit);
      expect(cart.isEmpty, isTrue);
      cart.update(catalog, _guest);
      expect(cart.isEmpty, isTrue);
      cart.update(catalog, _sara);
      expect(cart.itemCount, 1);
    });
  });

  test('wishlist toggles and is saved', () async {
    final catalog = await _loadedCatalog();
    final store = LocalStore.inMemory();
    final wishlist = Wishlist(store)..update(catalog, _guest);
    final lamp = catalog.byId('desk-lamp')!;
    expect(wishlist.toggle(lamp), isTrue);
    expect((Wishlist(store)..update(catalog, _guest)).products, [lamp]);
    expect(wishlist.toggle(lamp), isFalse);
    expect(wishlist.products, isEmpty);
  });
}
