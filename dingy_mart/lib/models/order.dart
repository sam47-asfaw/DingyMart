import 'product.dart';

/// One row of a cart: a product and how many of it.
class CartLine {
  const CartLine(this.product, this.quantity);

  final Product product;
  final int quantity;

  int get totalCents => product.priceCents * quantity;
}

enum PaymentMethod {
  cashOnDelivery('Cash on delivery'),
  mobileMoney('Mobile money on delivery');

  const PaymentMethod(this.label);
  final String label;
}

class DeliveryAddress {
  const DeliveryAddress({
    required this.name,
    required this.phone,
    required this.street,
    required this.city,
  });

  final String name;
  final String phone;
  final String street;
  final String city;

  Map<String, dynamic> toJson() => {
    'name': name,
    'phone': phone,
    'street': street,
    'city': city,
  };

  factory DeliveryAddress.fromJson(Map<String, dynamic> json) =>
      DeliveryAddress(
        name: json['name'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        street: json['street'] as String? ?? '',
        city: json['city'] as String? ?? '',
      );
}

/// What was bought, copied at the time of purchase so that later price or
/// catalogue changes don't rewrite history.
class OrderLine {
  const OrderLine({
    required this.productId,
    required this.name,
    required this.imageUrl,
    required this.priceCents,
    required this.quantity,
    this.categoryId,
  });

  final String productId;
  final String name;
  final String imageUrl;
  final int priceCents;
  final int quantity;
  final String? categoryId;

  int get totalCents => priceCents * quantity;

  factory OrderLine.fromCart(CartLine line) => OrderLine(
    productId: line.product.id,
    name: line.product.name,
    imageUrl: line.product.imageUrl,
    priceCents: line.product.priceCents,
    quantity: line.quantity,
    categoryId: line.product.category?.id,
  );

  Map<String, dynamic> toJson() => {
    'productId': productId,
    'name': name,
    'imgUrl': imageUrl,
    'priceCents': priceCents,
    'quantity': quantity,
    'category': categoryId,
  };

  factory OrderLine.fromJson(Map<String, dynamic> json) => OrderLine(
    productId: json['productId'] as String,
    name: json['name'] as String,
    imageUrl: json['imgUrl'] as String,
    priceCents: json['priceCents'] as int,
    quantity: json['quantity'] as int,
    categoryId: json['category'] as String?,
  );
}

class Order {
  const Order({
    required this.id,
    required this.placedAt,
    required this.lines,
    required this.deliveryCents,
    required this.address,
    required this.payment,
  });

  final String id;
  final DateTime placedAt;
  final List<OrderLine> lines;
  final int deliveryCents;
  final DeliveryAddress address;
  final PaymentMethod payment;

  int get itemCount => lines.fold(0, (sum, line) => sum + line.quantity);
  int get subtotalCents => lines.fold(0, (sum, line) => sum + line.totalCents);
  int get totalCents => subtotalCents + deliveryCents;

  Map<String, dynamic> toJson() => {
    'id': id,
    'placedAt': placedAt.toUtc().toIso8601String(),
    'lines': [for (final line in lines) line.toJson()],
    'deliveryCents': deliveryCents,
    'address': address.toJson(),
    'payment': payment.name,
  };

  factory Order.fromJson(Map<String, dynamic> json) => Order(
    id: json['id'] as String,
    placedAt: DateTime.parse(json['placedAt'] as String).toLocal(),
    lines: [
      for (final line in json['lines'] as List)
        OrderLine.fromJson(Map<String, dynamic>.from(line as Map)),
    ],
    deliveryCents: json['deliveryCents'] as int,
    address: DeliveryAddress.fromJson(
      Map<String, dynamic>.from(json['address'] as Map),
    ),
    payment: PaymentMethod.values.byName(json['payment'] as String),
  );
}
