import 'package:material_ui/material_ui.dart';

/// The ten shop departments. [id] is the value stored in a product's
/// `category` field in Firestore.
enum Category {
  mobiles('mobiles', 'Mobiles', Color(0xFFE3E7FD), 'phone-aurora'),
  electronics('electronics', 'Electronics', Color(0xFFFFE4E1), 'headphones'),
  bottomWear('bottomWear', 'Bottoms', Color(0xFFDDEBFA), 'jeans'),
  footWear('footWear', 'Shoes', Color(0xFFFFE9D9), 'sneakers'),
  innerWear('innerWear', 'Innerwear', Color(0xFFDCF3F6), 'crew-socks'),
  topWear('topWear', 'Tops', Color(0xFFFFF4CF), 'classic-tee'),
  sportsWear('sportsWear', 'Sports', Color(0xFFDFF3E1), 'football-jersey'),
  winterWear('winterWear', 'Winter', Color(0xFFDCEBFB), 'wool-beanie'),
  accessories(
    'accessories',
    'Accessories',
    Color(0xFFEAF0DC),
    'canvas-backpack',
  ),
  home('home', 'Home', Color(0xFFF6E6DA), 'jebena');

  const Category(this.id, this.label, this.tint, this._art);

  final String id;
  final String label;

  /// Background behind this category's product pictures.
  final Color tint;
  final String _art;

  String get image => 'assets/products/$_art.svg';

  /// Returns null for a category this version of the app doesn't know.
  static Category? fromId(String? id) {
    for (final category in values) {
      if (category.id == id) return category;
    }
    return null;
  }
}
