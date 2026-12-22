import 'dart:ui' show PointerDeviceKind;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'data/backend.dart';
import 'data/local_store.dart';
import 'state/cart.dart';
import 'state/catalog.dart';
import 'state/orders.dart';
import 'state/session.dart';
import 'state/wishlist.dart';
import 'theme.dart';
import 'ui/shell.dart';

class DingyMartApp extends StatelessWidget {
  const DingyMartApp({super.key, required this.backend, required this.store});

  final Backend backend;
  final LocalStore store;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider.value(value: backend),
        ChangeNotifierProvider(create: (_) => Session(backend.auth)),
        ChangeNotifierProvider(create: (_) => Catalog(backend.catalog)),
        ChangeNotifierProxyProvider2<Catalog, Session, Cart>(
          create: (_) => Cart(store),
          update: (_, catalog, session, cart) => session.isReady
              ? (cart!..update(catalog, session.shopper))
              : cart!,
        ),
        ChangeNotifierProxyProvider2<Catalog, Session, Wishlist>(
          create: (_) => Wishlist(store),
          update: (_, catalog, session, wishlist) => session.isReady
              ? (wishlist!..update(catalog, session.shopper))
              : wishlist!,
        ),
        ChangeNotifierProxyProvider<Session, Orders>(
          create: (_) => Orders(backend.orders, store),
          update: (_, session, orders) =>
              session.isReady ? (orders!..update(session.shopper)) : orders!,
        ),
      ],
      child: MaterialApp(
        title: 'DingyMart',
        debugShowCheckedModeBanner: false,
        theme: shopTheme(),
        scrollBehavior: const _DragAnywhere(),
        home: const _Start(),
      ),
    );
  }
}

/// Lets a mouse drag the product rows, which touch can do already.
class _DragAnywhere extends MaterialScrollBehavior {
  const _DragAnywhere();

  @override
  Set<PointerDeviceKind> get dragDevices => PointerDeviceKind.values.toSet();
}

/// Shows the shop's name until the shop is ready to use.
class _Start extends StatelessWidget {
  const _Start();

  @override
  Widget build(BuildContext context) {
    final ready = context.select((Session session) => session.isReady);
    if (ready) return const Shell();
    return Scaffold(
      body: Center(
        child: Text(
          'DingyMart',
          style: Theme.of(context).textTheme.headlineMedium!
              .copyWith(color: ShopColors.indigo),
        ),
      ),
    );
  }
}
