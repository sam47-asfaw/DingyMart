import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/money.dart';
import '../../models/product.dart';
import '../../models/order.dart';
import '../../state/cart.dart';
import '../../state/catalog.dart';
import '../../theme.dart';
import '../widgets/common.dart';
import '../widgets/product_widgets.dart';
import 'checkout_screen.dart';

class ProductScreen extends StatefulWidget {
  const ProductScreen(this.product, {super.key});

  final Product product;

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  int _quantity = 1;

  Product get product => widget.product;

  @override
  Widget build(BuildContext context) {
    final category = product.category;
    final related = category == null
        ? const <Product>[]
        : [
            for (final other in context.read<Catalog>().inCategory(category))
              if (other.id != product.id) other,
          ];
    return Scaffold(
      appBar: AppBar(
        title: Text(category?.label ?? 'Product'),
        actions: [WishButton(product), const SizedBox(width: 8)],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 24),
        child: PageWidth(
          max: 1000,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 720;
              final picture = SizedBox(
                height: wide ? 440 : 320,
                width: double.infinity,
                child: ProductImage(
                  product.imageUrl,
                  category: category,
                  radius: 22,
                ),
              );
              final details = _details(context);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                    child: wide
                        ? Row(
                            children: [
                              Expanded(child: picture),
                              const SizedBox(width: 36),
                              Expanded(child: details),
                            ],
                          )
                        : Column(
                            children: [
                              picture,
                              const SizedBox(height: 20),
                              details,
                            ],
                          ),
                  ),
                  ProductRow(title: 'More like this', products: related),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _details(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final discount = product.discountPercent;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(product.name, style: text.headlineMedium),
        const SizedBox(height: 8),
        Row(
          children: [
            PriceText(product, size: 24),
            if (discount != null) ...[
              const SizedBox(width: 12),
              SaleTag(discount),
            ],
          ],
        ),
        const SizedBox(height: 14),
        Text(product.description, style: text.bodyLarge),
        const SizedBox(height: 18),
        if (product.inStock) ...[
          Row(
            children: [
              QuantityStepper(
                value: _quantity,
                max: product.stock,
                onChanged: (value) => setState(() => _quantity = value),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  product.stock <= 10
                      ? 'Only ${product.stock} left'
                      : 'In stock',
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    color: product.stock <= 10
                        ? ShopColors.sale
                        : ShopColors.muted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => addToCart(context, product, _quantity),
                  child: const Text('Add to cart'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  style: buyButtonStyle,
                  onPressed: () => openCheckout(context, [
                    CartLine(product, _quantity),
                  ], fromCart: false),
                  child: const Text('Buy now'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Free delivery on orders of ${formatMoney(freeDeliveryFromCents)} '
            'or more.',
            style: text.bodySmall,
          ),
        ] else
          Text(
            'Sold out. Save it to your wishlist to find it again.',
            style: text.bodyMedium,
          ),
      ],
    );
  }
}
