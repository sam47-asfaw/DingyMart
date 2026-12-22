import 'category.dart';

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.imageUrl,
    required this.priceCents,
    this.oldPriceCents,
    this.stock = 0,
    this.isOnSale = false,
    this.isTopRated = false,
    this.isRecommended = false,
  });

  final String id;
  final String name;
  final String description;
  final Category? category;

  /// An `https://` address, or the path of a bundled asset.
  final String imageUrl;

  /// Money is kept in whole cents so that totals never drift.
  final int priceCents;

  /// The price before the sale, when there is one.
  final int? oldPriceCents;
  final int stock;
  final bool isOnSale;
  final bool isTopRated;
  final bool isRecommended;

  bool get inStock => stock > 0;

  int? get discountPercent {
    final old = oldPriceCents;
    if (!isOnSale || old == null || old <= priceCents) return null;
    return ((old - priceCents) * 100 / old).round();
  }

  /// Reads a document of the Firestore `products` collection. Prices there are
  /// in dollars, and any field may be missing.
  factory Product.fromJson(String documentId, Map<String, dynamic> json) {
    final id = json['id'];
    return Product(
      id: id is String && id.isNotEmpty ? id : documentId,
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      category: Category.fromId(json['category'] as String?),
      imageUrl: json['imgUrl'] as String? ?? '',
      priceCents: _cents(json['price']) ?? 0,
      oldPriceCents: _cents(json['oldPrice']),
      stock: (json['quantity'] as num?)?.toInt() ?? 1,
      isOnSale: json['isOnSale'] as bool? ?? false,
      isTopRated: json['isTopRated'] as bool? ?? false,
      isRecommended: json['isRecommended'] as bool? ?? false,
    );
  }

  static int? _cents(Object? dollars) =>
      dollars is num ? (dollars * 100).round() : null;
}
