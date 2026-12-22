import 'package:material_ui/material_ui.dart';

import '../../models/category.dart';
import '../../state/catalog.dart';
import '../widgets/common.dart';
import '../widgets/product_widgets.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen(this.category, {super.key});

  final Category category;

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  ProductSort _sort = ProductSort.featured;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category.label),
        actions: [
          PopupMenuButton<ProductSort>(
            tooltip: 'Sort products',
            icon: const Icon(Icons.sort),
            initialValue: _sort,
            onSelected: (sort) => setState(() => _sort = sort),
            itemBuilder: (_) => [
              for (final sort in ProductSort.values)
                PopupMenuItem(value: sort, child: Text(sort.label)),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: CatalogGate(
        builder: (context, catalog) {
          final products = catalog.inCategory(widget.category, sort: _sort);
          if (products.isEmpty) {
            return const EmptyState(
              icon: Icons.inventory_2_outlined,
              title: 'Nothing here yet',
              message: 'New products are on the way.',
            );
          }
          return PageWidth(child: ProductGrid(products));
        },
      ),
    );
  }
}
