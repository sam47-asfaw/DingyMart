import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../state/catalog.dart';
import '../../theme.dart';
import '../shell.dart';

void showMessage(BuildContext context, String text, {SnackBarAction? action}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(text),
        action: action,
        persist: false,
        duration: const Duration(seconds: 3),
      ),
    );
}

SnackBarAction viewCartAction(BuildContext context) => SnackBarAction(
  label: 'View cart',
  onPressed: () => Shell.open(context, ShopTab.cart),
);

void openPage(BuildContext context, Widget page) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

/// Centres content and stops it growing past a comfortable width.
class PageWidth extends StatelessWidget {
  const PageWidth({super.key, this.max = 1160, required this.child});

  final double max;
  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: max),
      child: child,
    ),
  );
}

/// A picture, a line of text and one way forward.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    this.icon,
    this.image,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData? icon;
  final String? image;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (image != null) Image.asset(image!, height: 200),
            if (icon != null) Icon(icon, size: 56, color: ShopColors.indigo),
            const SizedBox(height: 16),
            Text(title, style: text.titleLarge, textAlign: TextAlign.center),
            const SizedBox(height: 6),
            Text(message, style: text.bodyMedium, textAlign: TextAlign.center),
            if (actionLabel != null) ...[
              const SizedBox(height: 20),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

/// Shows [builder] once products are loaded, with loading and retry states.
class CatalogGate extends StatelessWidget {
  const CatalogGate({super.key, required this.builder});

  final Widget Function(BuildContext context, Catalog catalog) builder;

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<Catalog>();
    return switch (catalog.status) {
      LoadStatus.loading => const Center(child: CircularProgressIndicator()),
      LoadStatus.failed => EmptyState(
        icon: Icons.cloud_off,
        title: 'Products didn’t load',
        message: 'Check your connection and try again.',
        actionLabel: 'Try again',
        onAction: catalog.load,
      ),
      LoadStatus.ready => builder(context, catalog),
    };
  }
}
