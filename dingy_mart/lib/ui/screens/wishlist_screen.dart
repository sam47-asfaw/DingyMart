import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../state/wishlist.dart';
import '../widgets/common.dart';
import '../widgets/product_widgets.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final wishlist = context.watch<Wishlist>();
    final products = wishlist.products;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Wishlist'),
        actions: [
          if (products.isNotEmpty)
            TextButton(
              onPressed: wishlist.clear,
              child: const Text('Remove all'),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: products.isEmpty
          ? const EmptyState(
              icon: Icons.favorite_border,
              title: 'Your wishlist is empty',
              message: 'Tap the heart on a product to keep it here.',
            )
          : PageWidth(child: ProductGrid(products)),
    );
  }
}
