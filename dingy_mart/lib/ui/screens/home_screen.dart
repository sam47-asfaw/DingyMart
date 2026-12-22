import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../../data/backend.dart';
import '../../models/category.dart';
import '../../models/product.dart';
import '../../state/orders.dart';
import '../../state/wishlist.dart';
import '../../theme.dart';
import '../widgets/common.dart';
import '../widgets/product_widgets.dart';
import 'category_screen.dart';
import 'product_list_screen.dart';
import 'search_screen.dart';
import 'wishlist_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final wished = context.select(
      (Wishlist wishlist) => wishlist.products.length,
    );
    final address = context.watch<Orders>().address;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('DingyMart'),
            if (address != null)
              Text(
                'Deliver to ${address.name}, ${address.city}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Search',
            icon: const Icon(Icons.search),
            onPressed: () => openPage(context, const SearchScreen()),
          ),
          IconButton(
            tooltip: 'Wishlist',
            icon: Badge(
              isLabelVisible: wished > 0,
              label: Text('$wished'),
              child: const Icon(Icons.favorite_border),
            ),
            onPressed: () => openPage(context, const WishlistScreen()),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: CatalogGate(
        builder: (context, catalog) => SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 24),
          child: PageWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (catalog.deals.isNotEmpty) _DealsBanner(catalog.deals),
                const _CategoryStrip(),
                ProductRow(title: 'Deals of the day', products: catalog.deals),
                ProductRow(title: 'Top rated', products: catalog.topRated),
                ProductRow(title: 'Recommended', products: catalog.recommended),
                if (context.read<Backend>().isDemo)
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 28, 16, 0),
                    child: Text(
                      'Demo shop. The products are made up and nothing is '
                      'charged or delivered.',
                      style: TextStyle(fontSize: 13, color: ShopColors.muted),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DealsBanner extends StatelessWidget {
  const _DealsBanner(this.deals);

  final List<Product> deals;

  @override
  Widget build(BuildContext context) {
    final biggest = deals
        .map((product) => product.discountPercent ?? 0)
        .reduce((a, b) => a > b ? a : b);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: ColoredBox(
          color: ShopColors.indigo,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth > 640;
              final art = wide ? 210.0 : 132.0;
              return SizedBox(
                width: double.infinity,
                height: wide ? 250 : 212,
                child: Stack(
                  children: [
                    Positioned(
                      right: wide ? -40 : -70,
                      top: wide ? -60 : -30,
                      child: Container(
                        width: wide ? 440 : 250,
                        height: wide ? 440 : 250,
                        decoration: const BoxDecoration(
                          color: ShopColors.yellow,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    Positioned(
                      right: wide ? 40 : 4,
                      bottom: wide ? 14 : 24,
                      child: SvgPicture.asset(
                        'assets/products/puffer-jacket.svg',
                        width: art,
                        excludeFromSemantics: true,
                      ),
                    ),
                    if (wide)
                      Positioned(
                        right: 220,
                        bottom: 0,
                        child: SvgPicture.asset(
                          'assets/products/sneakers.svg',
                          width: 160,
                          excludeFromSemantics: true,
                        ),
                      ),
                    Padding(
                      padding: EdgeInsets.all(wide ? 32 : 20),
                      child: SizedBox(
                        width: constraints.maxWidth * (wide ? .46 : .56),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              biggest > 0
                                  ? 'Up to $biggest% off today'
                                  : 'Today’s deals',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: wide ? 34 : 22,
                                height: 1.15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 16),
                            FilledButton(
                              style: buyButtonStyle,
                              onPressed: () => openPage(
                                context,
                                ProductListScreen(
                                  title: 'Deals of the day',
                                  select: (catalog) => catalog.deals,
                                ),
                              ),
                              child: const Text('Shop deals'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _CategoryStrip extends StatelessWidget {
  const _CategoryStrip();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 124,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(10, 20, 10, 0),
        children: [
          for (final category in Category.values)
            InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => openPage(context, CategoryScreen(category)),
              child: SizedBox(
                width: 92,
                child: Column(
                  children: [
                    ProductImage(
                      category.image,
                      category: category,
                      size: 70,
                      radius: 35,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      category.label,
                      maxLines: 1,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
