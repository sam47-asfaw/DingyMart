import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../firebase_options.dart';
import '../models/order.dart';
import '../models/product.dart';
import '../models/shopper.dart';
import 'backend.dart';

/// Connects to the Firebase project configured for this platform.
Future<Backend> firebaseBackend() async {
  await Firebase.initializeApp(options: firebaseOptions);
  final firestore = FirebaseFirestore.instance;
  return Backend(
    catalog: _FirestoreCatalog(firestore),
    auth: _FirebaseAuth(FirebaseAuth.instance),
    orders: _FirestoreOrders(firestore),
    isDemo: false,
  );
}

class _FirestoreCatalog implements CatalogRepository {
  const _FirestoreCatalog(this._firestore);

  final FirebaseFirestore _firestore;

  @override
  Future<List<Product>> loadProducts() async {
    final snapshot = await _firestore.collection('products').get();
    return [
      for (final doc in snapshot.docs) Product.fromJson(doc.id, doc.data()),
    ];
  }
}

class _FirebaseAuth implements AuthRepository {
  const _FirebaseAuth(this._auth);

  final FirebaseAuth _auth;

  @override
  Stream<Shopper> get shopper => _auth.authStateChanges().map(
    (user) => user == null
        ? const Shopper.guest()
        : Shopper(id: user.uid, email: user.email ?? 'Shopper'),
  );

  @override
  Future<void> signIn(String email, String password) => _guard(
    () => _auth.signInWithEmailAndPassword(email: email, password: password),
  );

  @override
  Future<void> signUp(String email, String password) => _guard(
    () =>
        _auth.createUserWithEmailAndPassword(email: email, password: password),
  );

  @override
  Future<void> signOut() => _guard(_auth.signOut);

  Future<void> _guard(Future<Object?> Function() action) async {
    try {
      await action();
    } on FirebaseAuthException catch (error) {
      throw ShopException(switch (error.code) {
        'invalid-credential' ||
        'wrong-password' ||
        'user-not-found' => 'That email and password don’t match an account.',
        'email-already-in-use' =>
          'An account with this email already exists. Sign in instead.',
        'weak-password' => 'Choose a longer password.',
        'network-request-failed' => 'No connection. Check your internet.',
        'too-many-requests' => 'Too many attempts. Wait a minute and retry.',
        _ => error.message ?? 'Sign in failed. Please try again.',
      });
    }
  }
}

/// Orders live in `users/{uid}/orders/{orderId}`; see `firestore.rules`.
class _FirestoreOrders implements OrderRepository {
  const _FirestoreOrders(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _orders(Shopper shopper) =>
      _firestore.collection('users').doc(shopper.id).collection('orders');

  @override
  Future<List<Order>> loadOrders(Shopper shopper) async {
    if (shopper.isGuest) return [];
    final snapshot = await _orders(shopper)
        .orderBy('placedAt', descending: true)
        .get();
    return [for (final doc in snapshot.docs) Order.fromJson(doc.data())];
  }

  @override
  Future<void> placeOrder(Shopper shopper, Order order) =>
      _orders(shopper).doc(order.id).set(order.toJson());
}
