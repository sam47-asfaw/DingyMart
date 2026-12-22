import 'package:flutter/foundation.dart' hide Category;

import '../data/backend.dart';
import '../models/category.dart';
import '../models/product.dart';

enum ProductSort {
  featured('Featured'),
  priceLow('Price: low to high'),
  priceHigh('Price: high to low'),
  name('Name');

  const ProductSort(this.label);
  final String label;
}

enum LoadStatus { loading, ready, failed }

/// The product list, loaded once and filtered in memory.
class Catalog extends ChangeNotifier {
  Catalog(this._repository) {
    load();
  }

  final CatalogRepository _repository;
  LoadStatus _status = LoadStatus.loading;
  List<Product> _products = const [];
  Map<String, Product> _byId = const {};

  LoadStatus get status => _status;
  List<Product> get products => _products;
  List<Product> get deals => _products.where((p) => p.isOnSale).toList();
  List<Product> get topRated => _products.where((p) => p.isTopRated).toList();
  List<Product> get recommended =>
      _products.where((p) => p.isRecommended).toList();

  Product? byId(String id) => _byId[id];

  Future<void> load() async {
    _status = LoadStatus.loading;
    notifyListeners();
    try {
      _products = List.unmodifiable(await _repository.loadProducts());
      _byId = {for (final product in _products) product.id: product};
      _status = LoadStatus.ready;
    } catch (error) {
      debugPrint('Could not load products: $error');
      _status = LoadStatus.failed;
    }
    notifyListeners();
  }

  List<Product> inCategory(
    Category category, {
    ProductSort sort = ProductSort.featured,
  }) {
    final result = _products.where((p) => p.category == category).toList();
    switch (sort) {
      case ProductSort.featured:
        break;
      case ProductSort.priceLow:
        result.sort((a, b) => a.priceCents.compareTo(b.priceCents));
      case ProductSort.priceHigh:
        result.sort((a, b) => b.priceCents.compareTo(a.priceCents));
      case ProductSort.name:
        result.sort((a, b) => a.name.compareTo(b.name));
    }
    return result;
  }

  /// Products matching every word of [query], with name matches first.
  List<Product> search(String query) {
    final words = query.toLowerCase().split(RegExp(r'\s+'))
      ..removeWhere((word) => word.isEmpty);
    if (words.isEmpty) return const [];
    final inName = <Product>[];
    final elsewhere = <Product>[];
    for (final product in _products) {
      final name = product.name.toLowerCase();
      final all =
          '$name ${product.description} ${product.category?.label ?? ''}'
              .toLowerCase();
      if (words.every(name.contains)) {
        inName.add(product);
      } else if (words.every(all.contains)) {
        elsewhere.add(product);
      }
    }
    return [...inName, ...elsewhere];
  }
}
