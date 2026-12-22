import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/demo_backend.dart';
import 'data/firebase_backend.dart';
import 'data/local_store.dart';

/// Build with `--dart-define=USE_FIREBASE=true` to use the live shop. Without
/// it the app runs on sample products and keeps everything on the device.
const _useFirebase = bool.fromEnvironment('USE_FIREBASE');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await LocalStore.open();
  final backend = _useFirebase ? await firebaseBackend() : demoBackend(store);
  runApp(DingyMartApp(backend: backend, store: store));
}
