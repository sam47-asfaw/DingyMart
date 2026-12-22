import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/category.dart';
import '../../models/money.dart';
import '../../models/product.dart';
import '../../state/cart.dart';
import '../../state/wishlist.dart';
import '../../theme.dart';
import '../screens/product_screen.dart';
import 'common.dart';

/// A product picture on its category's colour. Reads bundled drawings and
/// photos from the web.
class ProductImage extends StatelessWidget {
  const ProductImage(
    this.url, {
    super.key,
    required this.category,
    this.size,
    this.radius = 16,
  });

  final String url;
  final Category? category;
  final double? size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    const missing = Center(
      child: Icon(Icons.image_outlined, color: ShopColors.muted),
    );
    final Widget picture;
    if (url.startsWith('assets/')) {
      picture = Padding(
        padding: EdgeInsets.all(size == null ? 14 : size! * .08),
        child: SvgPicture.asset(url, excludeFromSemantics: true),
      );
    } else if (url.isEmpty) {
      picture = missing;
    } else {
      picture = Image.network(
        url,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) => missing,
      );
    }
    return SizedBox(
      width: size,
      height: size,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: ColoredBox(
          color: category?.tint ?? ShopColors.wash,
          child: picture,
        ),
      ),
    );
  }
}

class PriceText extends StatelessWidget {
  const PriceText(this.product, {super.key, this.size = 16});

  final Product product;
  final double size;

  @override
  Widget build(BuildContext context) {
    final onSale = product.discountPercent != null;
    return Wrap(
      spacing: 7,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          formatMoney(product.priceCents),
          style: TextStyle(
            fontSize: size,
            fontWeight: FontWeight.w700,
            color: onSale ? ShopColors.sale : ShopColors.ink,
          ),
        ),
        if (onSale)
          Text(
            formatMoney(product.oldPriceCents!),
            semanticsLabel: 'was ${formatMoney(product.oldPriceCents!)}',
            style: TextStyle(
              fontSize: size * .8,
              color: ShopColors.muted,
              decoration: TextDecoration.lineThrough,
            ),
          ),
      ],
    );
  }
}

class SaleTag extends StatelessWidget {
  const SaleTag(this.percent, {super.key});

  final int percent;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: ShopColors.sale,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      child: Text(
        '$percent% off',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}

class WishButton extends StatelessWidget {
  const WishButton(this.product, {super.key});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final saved = context.select(
      (Wishlist wishlist) => wishlist.contains(product),
    );
    return IconButton(
      tooltip: saved ? 'Remove from wishlist' : 'Add to wishlist',
      style: IconButton.styleFrom(
        backgroundColor: Colors.white.withValues(alpha: .85),
      ),
      icon: Icon(
        saved ? Icons.favorite : Icons.favorite_border,
        size: 20,
        color: saved ? ShopColors.sale : ShopColors.indigo,
      ),
      onPressed: () {
        final added = context.read<Wishlist>().toggle(product);
        showMessage(
          context,
          added ? 'Saved to your wishlist' : 'Removed from wishlist',
        );
      },
    );
  }
}

/// Adds to the cart and says what happened.
void addToCart(BuildContext context, Product product, [int quantity = 1]) {
  final addedAll = context.read<Cart>().add(product, quantity);
  showMessage(
    context,
    addedAll
        ? '${product.name} added to cart'
        : 'Your cart has all ${product.stock} we have in stock',
    action: viewCartAction(context),
  );
}

class ProductCard extends StatelessWidget {
  const ProductCard(this.product, {super.key});

  /// Height of the text under the square picture. Grows with the reader's
  /// text size.
  static double captionHeight(BuildContext context) =>
      10 + MediaQuery.textScalerOf(context).scale(80);

  final Product product;

  @override
  Widget build(BuildContext context) {
    final discount = product.discountPercent;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => openPage(context, ProductScreen(product)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Opacity(
                  opacity: product.inStock ? 1 : .5,
                  child: ProductImage(
                    product.imageUrl,
                    category: product.category,
                  ),
                ),
                if (discount != null)
                  Positioned(top: 10, left: 10, child: SaleTag(discount)),
                Positioned(top: 4, right: 4, child: WishButton(product)),
              ],
            ),
          ),
          SizedBox(
            height: captionHeight(context),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            height: 1.3,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        product.inStock
                            ? PriceText(product)
                            : const Text(
                                'Sold out',
                                style: TextStyle(color: ShopColors.muted),
                              ),
                      ],
                    ),
                  ),
                ),
                if (product.inStock)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: IconButton.filled(
                      tooltip: 'Add ${product.name} to cart',
                      icon: const Icon(Icons.add, size: 22),
                      onPressed: () => addToCart(context, product),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A grid of cards as slivers, two columns on a phone and more when wider.
class ProductGrid extends StatelessWidget {
  const ProductGrid(this.products, {super.key});

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 14.0;
        final width = constraints.maxWidth - 32;
        final columns = (width / 230).floor().clamp(2, 5);
        final cell = (width - gap * (columns - 1)) / columns;
        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: gap,
            crossAxisSpacing: gap,
            mainAxisExtent: cell + ProductCard.captionHeight(context),
          ),
          itemCount: products.length,
          itemBuilder: (_, i) => ProductCard(products[i]),
        );
      },
    );
  }
}

/// A titled row of cards that scrolls sideways.
class ProductRow extends StatelessWidget {
  const ProductRow({super.key, required this.title, required this.products});

  final String title;
  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) return const SizedBox.shrink();
    const width = 190.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 26, 16, 12),
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
        SizedBox(
          height: width + ProductCard.captionHeight(context),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: products.length,
            separatorBuilder: (_, _) => const SizedBox(width: 14),
            itemBuilder: (_, i) =>
                SizedBox(width: width, child: ProductCard(products[i])),
          ),
        ),
      ],
    );
  }
}

class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.value,
    required this.max,
    required this.onChanged,
  });

  final int value;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: ShopColors.line),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'One fewer',
            icon: const Icon(Icons.remove, size: 20),
            onPressed: value > 1 ? () => onChanged(value - 1) : null,
          ),
          SizedBox(
            width: 26,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          IconButton(
            tooltip: 'One more',
            icon: const Icon(Icons.add, size: 20),
            onPressed: value < max ? () => onChanged(value + 1) : null,
          ),
        ],
      ),
    );
  }
}
