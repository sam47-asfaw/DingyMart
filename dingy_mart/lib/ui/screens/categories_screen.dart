import 'package:material_ui/material_ui.dart';

import '../../models/category.dart';
import '../widgets/common.dart';
import '../widgets/product_widgets.dart';
import 'category_screen.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Categories')),
      body: CatalogGate(
        builder: (context, catalog) => PageWidth(
          child: GridView.extent(
            padding: const EdgeInsets.all(16),
            maxCrossAxisExtent: 270,
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            childAspectRatio: 1.05,
            children: [
              for (final category in Category.values)
                _CategoryTile(category, catalog.inCategory(category).length),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile(this.category, this.count);

  final Category category;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: category.tint,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openPage(context, CategoryScreen(category)),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Center(
                  child: ProductImage(category.image, category: category),
                ),
              ),
              Text(
                category.label,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text(
                count == 1 ? '1 product' : '$count products',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
