import 'package:material_ui/material_ui.dart';

import '../../models/order.dart';
import '../../theme.dart';
import '../shell.dart';
import '../widgets/common.dart';
import '../widgets/order_widgets.dart';

/// One order. Straight after buying it opens with a thank-you.
class OrderScreen extends StatelessWidget {
  const OrderScreen(this.order, {super.key, this.justPlaced = false});

  final Order order;
  final bool justPlaced;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final address = order.address;
    return Scaffold(
      appBar: AppBar(title: const Text('Order details')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        child: PageWidth(
          max: 620,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (justPlaced)
                Container(
                  margin: const EdgeInsets.only(bottom: 22),
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: ShopColors.indigo,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.check_circle,
                        color: ShopColors.yellow,
                        size: 40,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          'Thank you! Your order is placed.',
                          style: text.titleLarge!.copyWith(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              Text('Order ${order.id}', style: text.titleMedium),
              Text(
                'Placed ${MaterialLocalizations.of(context).formatFullDate(order.placedAt)}',
              ),
              const SizedBox(height: 12),
              for (final line in order.lines) OrderLineRow(line),
              const Divider(height: 24),
              TotalsTable(
                subtotalCents: order.subtotalCents,
                deliveryCents: order.deliveryCents,
              ),
              const SizedBox(height: 22),
              Text('Delivering to', style: text.titleMedium),
              Text(
                '${address.name}\n${address.street}, ${address.city}\n'
                '${address.phone}',
              ),
              const SizedBox(height: 16),
              Text('Payment', style: text.titleMedium),
              Text(order.payment.label),
              if (justPlaced) ...[
                const SizedBox(height: 26),
                FilledButton(
                  onPressed: () => Shell.open(context, ShopTab.home),
                  child: const Text('Keep shopping'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
