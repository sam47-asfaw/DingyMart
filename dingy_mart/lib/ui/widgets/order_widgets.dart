import 'package:material_ui/material_ui.dart';

import '../../models/category.dart';
import '../../models/money.dart';
import '../../models/order.dart';
import 'product_widgets.dart';

class TotalsTable extends StatelessWidget {
  const TotalsTable({
    super.key,
    required this.subtotalCents,
    required this.deliveryCents,
  });

  final int subtotalCents;
  final int deliveryCents;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    Widget row(String label, String value, TextStyle? style) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(value, style: style),
        ],
      ),
    );
    return Column(
      children: [
        row('Subtotal', formatMoney(subtotalCents), text.bodyMedium),
        row(
          'Delivery',
          deliveryCents == 0 ? 'Free' : formatMoney(deliveryCents),
          text.bodyMedium,
        ),
        row(
          'Total',
          formatMoney(subtotalCents + deliveryCents),
          text.titleLarge,
        ),
      ],
    );
  }
}

class OrderLineRow extends StatelessWidget {
  const OrderLineRow(this.line, {super.key});

  final OrderLine line;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      children: [
        ProductImage(
          line.imageUrl,
          category: Category.fromId(line.categoryId),
          size: 60,
          radius: 12,
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            line.quantity == 1 ? line.name : '${line.name} × ${line.quantity}',
          ),
        ),
        Text(
          formatMoney(line.totalCents),
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ],
    ),
  );
}
