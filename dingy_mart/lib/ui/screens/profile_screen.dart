import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../state/orders.dart';
import '../../state/session.dart';
import '../../state/wishlist.dart';
import '../../theme.dart';
import '../widgets/address_form.dart';
import '../widgets/common.dart';
import 'login_screen.dart';
import 'orders_screen.dart';
import 'wishlist_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<Session>();
    final shopper = session.shopper;
    final orders = context.watch<Orders>();
    final address = orders.address;
    final wished = context.watch<Wishlist>().products.length;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        child: PageWidth(
          max: 620,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: ShopColors.wash,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: ShopColors.indigo,
                      foregroundColor: Colors.white,
                      child: shopper.isGuest
                          ? const Icon(Icons.person)
                          : Text(
                              shopper.displayName[0].toUpperCase(),
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            shopper.isGuest
                                ? 'Browsing as a guest'
                                : shopper.displayName,
                            style: text.titleMedium,
                          ),
                          Text(
                            shopper.email ??
                                'Sign in to order and keep your cart.',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (shopper.isGuest)
                FilledButton(
                  onPressed: () => openPage(context, const LoginScreen()),
                  child: const Text('Sign in or create account'),
                )
              else ...[
                _ProfileRow(
                  icon: Icons.receipt_long_outlined,
                  title: 'My orders',
                  detail: orders.orders.isEmpty
                      ? 'No orders yet'
                      : '${orders.orders.length} placed',
                  onTap: () => openPage(context, const OrdersScreen()),
                ),
                _ProfileRow(
                  icon: Icons.location_on_outlined,
                  title: 'Delivery address',
                  detail: address == null
                      ? 'Not set'
                      : '${address.street}, ${address.city}',
                  onTap: () => openPage(context, const _AddressScreen()),
                ),
              ],
              _ProfileRow(
                icon: Icons.favorite_border,
                title: 'Wishlist',
                detail: wished == 1 ? '1 product' : '$wished products',
                onTap: () => openPage(context, const WishlistScreen()),
              ),
              if (!shopper.isGuest)
                _ProfileRow(
                  icon: Icons.logout,
                  title: 'Sign out',
                  onTap: session.signOut,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({
    required this.icon,
    required this.title,
    this.detail,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String? detail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    leading: Icon(icon, color: ShopColors.indigo),
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
    subtitle: detail == null ? null : Text(detail!),
    trailing: const Icon(Icons.chevron_right),
    onTap: onTap,
  );
}

class _AddressScreen extends StatefulWidget {
  const _AddressScreen();

  @override
  State<_AddressScreen> createState() => _AddressScreenState();
}

class _AddressScreenState extends State<_AddressScreen> {
  final _form = GlobalKey<AddressFormState>();

  void _save() {
    final address = _form.currentState!.submit();
    if (address == null) return;
    context.read<Orders>().saveAddress(address);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Delivery address')),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: PageWidth(
        max: 620,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AddressForm(key: _form, initial: context.read<Orders>().address),
            const SizedBox(height: 8),
            FilledButton(onPressed: _save, child: const Text('Save address')),
          ],
        ),
      ),
    ),
  );
}
