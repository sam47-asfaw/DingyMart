import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/backend.dart';
import '../../models/money.dart';
import '../../models/order.dart';
import '../../state/cart.dart';
import '../../state/orders.dart';
import '../../state/session.dart';
import '../../theme.dart';
import '../widgets/address_form.dart';
import '../widgets/common.dart';
import '../widgets/order_widgets.dart';
import 'login_screen.dart';
import 'order_screen.dart';

/// Opens checkout for [lines], asking a guest to sign in first.
Future<void> openCheckout(
  BuildContext context,
  List<CartLine> lines, {
  required bool fromCart,
}) async {
  if (context.read<Session>().shopper.isGuest) {
    final signedIn = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) =>
            const LoginScreen(reason: 'Sign in to place your order.'),
      ),
    );
    if (signedIn != true || !context.mounted) return;
  }
  openPage(context, CheckoutScreen(lines: lines, fromCart: fromCart));
}

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({
    super.key,
    required this.lines,
    required this.fromCart,
  });

  final List<CartLine> lines;

  /// Whether to take the bought items out of the cart afterwards.
  final bool fromCart;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _address = GlobalKey<AddressFormState>();
  PaymentMethod _payment = PaymentMethod.cashOnDelivery;
  bool _placing = false;

  int get _subtotal =>
      widget.lines.fold(0, (sum, line) => sum + line.totalCents);

  Future<void> _placeOrder() async {
    final address = _address.currentState!.submit();
    if (address == null) {
      // The button is far below the form on a small phone.
      Scrollable.ensureVisible(
        _address.currentContext!,
        duration: const Duration(milliseconds: 300),
      );
      return;
    }
    final cart = context.read<Cart>();
    final navigator = Navigator.of(context);
    setState(() => _placing = true);
    try {
      final order = await context.read<Orders>().place(
        lines: widget.lines,
        deliveryCents: deliveryFor(_subtotal),
        address: address,
        payment: _payment,
      );
      if (widget.fromCart) {
        for (final line in widget.lines) {
          cart.remove(line.product);
        }
      }
      navigator.pushAndRemoveUntil(
        MaterialPageRoute<void>(
          builder: (_) => OrderScreen(order, justPlaced: true),
        ),
        (route) => route.isFirst,
      );
    } on ShopException catch (error) {
      if (!mounted) return;
      setState(() => _placing = false);
      showMessage(context, error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final total = _subtotal + deliveryFor(_subtotal);
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        child: PageWidth(
          max: 620,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Delivery address', style: text.titleLarge),
              const SizedBox(height: 14),
              AddressForm(
                key: _address,
                initial: context.read<Orders>().address,
              ),
              const SizedBox(height: 26),
              Text('Payment', style: text.titleLarge),
              RadioGroup<PaymentMethod>(
                groupValue: _payment,
                onChanged: (method) => setState(() => _payment = method!),
                child: Column(
                  children: [
                    for (final method in PaymentMethod.values)
                      RadioListTile(
                        value: method,
                        title: Text(method.label),
                        contentPadding: EdgeInsets.zero,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Text('Your order', style: text.titleLarge),
              const SizedBox(height: 6),
              for (final line in widget.lines)
                OrderLineRow(OrderLine.fromCart(line)),
              const Divider(height: 24),
              TotalsTable(
                subtotalCents: _subtotal,
                deliveryCents: deliveryFor(_subtotal),
              ),
              const SizedBox(height: 18),
              FilledButton(
                style: buyButtonStyle,
                onPressed: _placing ? null : _placeOrder,
                child: Text(
                  _placing
                      ? 'Placing order…'
                      : 'Place order for ${formatMoney(total)}',
                ),
              ),
              if (context.read<Backend>().isDemo)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    'Demo shop: nothing is charged and nothing is sent.',
                    textAlign: TextAlign.center,
                    style: text.bodySmall,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
