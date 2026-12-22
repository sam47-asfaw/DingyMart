/// The person using the app. A guest can browse and fill a cart, and signs in
/// to place an order.
class Shopper {
  const Shopper({required this.id, required this.email});

  const Shopper.guest() : id = 'guest', email = null;

  final String id;
  final String? email;

  bool get isGuest => email == null;

  String get displayName => email?.split('@').first ?? 'Guest';
}
