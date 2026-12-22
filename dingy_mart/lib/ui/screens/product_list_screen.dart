import 'package:material_ui/material_ui.dart';

import '../../models/product.dart';
import '../../state/catalog.dart';
import '../widgets/common.dart';
import '../widgets/product_widgets.dart';

/// A plain grid of whatever [select] picks from the catalogue.
class ProductListScreen extends StatelessWidget {
  const ProductListScreen({
    super.key,
    required this.title,
    required this.select,
  });

  final String title;
  final List<Product> Function(Catalog catalog) select;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: CatalogGate(
      builder: (context, catalog) =>
          PageWidth(child: ProductGrid(select(catalog))),
    ),
  );
}
