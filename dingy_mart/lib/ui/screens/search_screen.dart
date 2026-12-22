import 'package:material_ui/material_ui.dart';

import '../widgets/common.dart';
import '../widgets/product_widgets.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _controller.text.trim();
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        toolbarHeight: 72,
        title: Padding(
          padding: const EdgeInsets.only(right: 16),
          child: TextField(
            controller: _controller,
            autofocus: true,
            textInputAction: TextInputAction.search,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search for a product',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.close),
                      onPressed: () => setState(_controller.clear),
                    ),
            ),
          ),
        ),
      ),
      body: CatalogGate(
        builder: (context, catalog) {
          if (query.isEmpty) {
            return const EmptyState(
              icon: Icons.search,
              title: 'What are you after?',
              message: 'Try “phone”, “boots” or “coffee”.',
            );
          }
          final results = catalog.search(query);
          if (results.isEmpty) {
            return EmptyState(
              icon: Icons.search_off,
              title: 'No match for “$query”',
              message: 'Check the spelling or try a shorter word.',
            );
          }
          return PageWidth(child: ProductGrid(results));
        },
      ),
    );
  }
}
