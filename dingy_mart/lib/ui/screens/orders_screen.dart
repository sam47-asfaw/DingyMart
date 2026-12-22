import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/category.dart';
import '../../models/money.dart';
import '../../state/catalog.dart' show LoadStatus;
import '../../state/orders.dart';
import '../shell.dart';
import '../widgets/common.dart';
import '../widgets/product_widgets.dart';
import 'order_screen.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<Orders>();
    final dates = MaterialLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('My orders')),
      body: switch (orders.status) {
        LoadStatus.loading => const Center(child: CircularProgressIndicator()),
        LoadStatus.failed => EmptyState(
          icon: Icons.cloud_off,
          title: 'Orders didn’t load',
          message: 'Check your connection and try again.',
          actionLabel: 'Try again',
          onAction: orders.reload,
        ),
        LoadStatus.ready when orders.orders.isEmpty => EmptyState(
          icon: Icons.receipt_long_outlined,
          title: 'No orders yet',
          message: 'What you buy will be listed here.',
          actionLabel: 'Start shopping',
          onAction: () => Shell.open(context, ShopTab.home),
        ),
        LoadStatus.ready => PageWidth(
          max: 620,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: orders.orders.length,
            separatorBuilder: (_, _) => const Divider(),
            itemBuilder: (context, i) {
              final order = orders.orders[i];
              final first = order.lines.first;
              final items = order.itemCount == 1
                  ? '1 item'
                  : '${order.itemCount} items';
              return ListTile(
                leading: ProductImage(
                  first.imageUrl,
                  category: Category.fromId(first.categoryId),
                  size: 52,
                  radius: 12,
                ),
                title: Text(dates.formatMediumDate(order.placedAt)),
                subtitle: Text('$items · ${order.id}'),
                trailing: Text(
                  formatMoney(order.totalCents),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                onTap: () => openPage(context, OrderScreen(order)),
              );
            },
          ),
        ),
      },
    );
  }
}
