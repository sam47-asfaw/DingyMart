import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/money.dart';
import '../../models/order.dart';
import '../../state/cart.dart';
import '../../theme.dart';
import '../shell.dart';
import '../widgets/common.dart';
import '../widgets/order_widgets.dart';
import '../widgets/product_widgets.dart';
import 'checkout_screen.dart';
import 'product_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My cart'),
        actions: [
          if (!context.select((Cart cart) => cart.isEmpty))
            TextButton(
              onPressed: () => _confirmClear(context),
              child: const Text('Remove all'),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: CatalogGate(
        builder: (context, _) {
          final cart = context.watch<Cart>();
          final lines = cart.lines;
          if (lines.isEmpty) {
            return EmptyState(
              image: 'assets/illustrations/empty_cart.png',
              title: 'Your cart is empty',
              message: 'Add something you like and it will wait for you here.',
              actionLabel: 'Start shopping',
              onAction: () => Shell.open(context, ShopTab.home),
            );
          }
          final summary = Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TotalsTable(
                subtotalCents: cart.subtotalCents,
                deliveryCents: cart.deliveryCents,
              ),
              if (cart.deliveryCents > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    'Add ${formatMoney(freeDeliveryFromCents - cart.subtotalCents)} '
                    'more for free delivery.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              const SizedBox(height: 14),
              FilledButton(
                style: buyButtonStyle,
                onPressed: () => openCheckout(context, lines, fromCart: true),
                child: const Text('Proceed to buy'),
              ),
            ],
          );
          return LayoutBuilder(
            builder: (context, constraints) {
              final list = ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: lines.length,
                separatorBuilder: (_, _) => const Divider(),
                itemBuilder: (_, i) => _CartRow(lines[i]),
              );
              if (constraints.maxWidth >= 760) {
                return PageWidth(
                  max: 1000,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: list),
                      Container(
                        width: 330,
                        margin: const EdgeInsets.all(16),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: ShopColors.wash,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: summary,
                      ),
                    ],
                  ),
                );
              }
              return Column(
                children: [
                  Expanded(child: list),
                  const Divider(),
                  Padding(padding: const EdgeInsets.all(16), child: summary),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _confirmClear(BuildContext context) async {
    final cart = context.read<Cart>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove everything?'),
        content: const Text('This empties your cart.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep items'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove all'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) cart.clear();
  }
}

class _CartRow extends StatelessWidget {
  const _CartRow(this.line);

  final CartLine line;

  void _remove(BuildContext context) {
    final cart = context.read<Cart>();
    cart.remove(line.product);
    showMessage(
      context,
      '${line.product.name} removed',
      action: SnackBarAction(
        label: 'Undo',
        onPressed: () => cart.setQuantity(line.product, line.quantity),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final product = line.product;
    return Dismissible(
      key: ValueKey(product.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: ShopColors.sale,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      onDismissed: (_) => _remove(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            InkWell(
              onTap: () => openPage(context, ProductScreen(product)),
              child: ProductImage(
                product.imageUrl,
                category: product.category,
                size: 92,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    formatMoney(line.totalCents),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  QuantityStepper(
                    value: line.quantity,
                    max: product.stock,
                    onChanged: (value) =>
                        context.read<Cart>().setQuantity(product, value),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Remove ${product.name}',
              icon: const Icon(Icons.delete_outline, color: ShopColors.muted),
              onPressed: () => _remove(context),
            ),
          ],
        ),
      ),
    );
  }
}
