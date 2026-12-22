import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/backend.dart';
import '../models/shopper.dart';

/// Who is using the app right now.
class Session extends ChangeNotifier {
  Session(this._auth) {
    _subscription = _auth.shopper.listen((shopper) {
      _shopper = shopper;
      _isReady = true;
      notifyListeners();
    });
  }

  final AuthRepository _auth;
  late final StreamSubscription<Shopper> _subscription;
  Shopper _shopper = const Shopper.guest();
  bool _isReady = false;

  Shopper get shopper => _shopper;

  /// False until the saved sign-in has been checked.
  bool get isReady => _isReady;

  Future<void> signIn(String email, String password) =>
      _auth.signIn(email, password);
  Future<void> signUp(String email, String password) =>
      _auth.signUp(email, password);
  Future<void> signOut() => _auth.signOut();

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
