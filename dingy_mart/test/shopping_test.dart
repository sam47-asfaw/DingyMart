import 'package:dingy_mart/app.dart';
import 'package:dingy_mart/data/backend.dart';
import 'package:dingy_mart/data/demo_backend.dart';
import 'package:dingy_mart/data/local_store.dart';
import 'package:dingy_mart/models/order.dart';
import 'package:dingy_mart/models/shopper.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _BrokenOrders implements OrderRepository {
  @override
  Future<List<Order>> loadOrders(Shopper shopper) async => [];

  @override
  Future<void> placeOrder(Shopper shopper, Order order) async =>
      throw Exception('offline');
}

Future<void> _open(WidgetTester tester, Size size, [Backend? backend]) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final store = LocalStore.inMemory();
  await tester.pumpWidget(
    DingyMartApp(backend: backend ?? demoBackend(store), store: store),
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder _field(String label) => find.widgetWithText(TextFormField, label);

/// Finds the jebena, puts it in the cart and gets to checkout as a new user.
Future<void> _goToCheckout(WidgetTester tester) async {
  await _tap(tester, find.byTooltip('Search'));
  await tester.enterText(find.byType(TextField), 'coffee');
  await tester.pumpAndSettle();
  await _tap(tester, find.text('Clay Jebena'));
  await _tap(tester, find.byTooltip('One more'));
  await _tap(tester, find.text('Add to cart'));
  await _tap(tester, find.text('View cart'));
  expect(find.text(r'$64'), findsWidgets);
  await _tap(tester, find.text('Proceed to buy'));
  expect(find.text('Sign in to place your order.'), findsOneWidget);
  await tester.enterText(_field('Email'), 'sara@example.com');
  await tester.enterText(_field('Password'), 'made-up');
  await _tap(tester, find.widgetWithText(FilledButton, 'Sign in'));
  expect(find.text('Checkout'), findsOneWidget);
}

Future<void> _fillAddress(WidgetTester tester) async {
  await tester.enterText(_field('Full name'), 'Sara');
  await tester.enterText(_field('Phone number'), '+251 911 000 000');
  await tester.enterText(_field('Street or area'), 'Bole Road');
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
}

void main() {
  for (final (name, size) in [
    ('phone', const Size(390, 844)),
    ('small phone', const Size(320, 568)),
    ('desktop', const Size(1280, 800)),
  ]) {
    testWidgets('a guest can find, buy and look up an order on a $name', (
      tester,
    ) async {
      await _open(tester, size);
      await _goToCheckout(tester);

      final buy = find.text(r'Place order for $64');
      await _tap(tester, buy);
      expect(find.text('Enter your full name'), findsOneWidget);

      await _fillAddress(tester);
      await _tap(tester, buy);
      expect(find.text('Thank you! Your order is placed.'), findsOneWidget);

      await _tap(tester, find.text('Keep shopping'));
      expect(find.text('Deliver to Sara, Addis Ababa'), findsOneWidget);
      await _tap(tester, find.text('My cart').last);
      expect(find.text('Your cart is empty'), findsOneWidget);
      await _tap(tester, find.text('Profile').last);
      expect(find.text('1 placed'), findsOneWidget);
      await _tap(tester, find.text('My orders'));
      expect(find.textContaining('2 items'), findsOneWidget);
    });
  }

  testWidgets('a failed order keeps the cart and says so', (tester) async {
    final demo = demoBackend(LocalStore.inMemory());
    await _open(
      tester,
      const Size(390, 844),
      Backend(
        catalog: demo.catalog,
        auth: demo.auth,
        orders: _BrokenOrders(),
        isDemo: true,
      ),
    );
    await _goToCheckout(tester);
    await _fillAddress(tester);
    await _tap(tester, find.text(r'Place order for $64'));
    expect(find.textContaining('didn’t go through'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Clay Jebena'), findsWidgets);
  });

  testWidgets('hearts fill the wishlist', (tester) async {
    await _open(tester, const Size(390, 844));
    await _tap(tester, find.byTooltip('Add to wishlist').first);
    await _tap(tester, find.byTooltip('Wishlist'));
    expect(find.text('Aurora X2 Phone'), findsOneWidget);
    await _tap(tester, find.text('Remove all'));
    expect(find.text('Your wishlist is empty'), findsOneWidget);
  });
}
