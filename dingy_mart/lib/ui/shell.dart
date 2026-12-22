import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/cart.dart';
import 'screens/cart_screen.dart';
import 'screens/categories_screen.dart';
import 'screens/home_screen.dart';
import 'screens/profile_screen.dart';

enum ShopTab {
  home('Home', Icons.home_outlined, Icons.home),
  categories('Categories', Icons.grid_view_outlined, Icons.grid_view_rounded),
  cart('My cart', Icons.shopping_cart_outlined, Icons.shopping_cart),
  profile('Profile', Icons.person_outline, Icons.person);

  const ShopTab(this.label, this.icon, this.selectedIcon);
  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

/// The four main tabs: a bar at the bottom on phones, a rail on wide screens.
class Shell extends StatefulWidget {
  const Shell({super.key});

  /// Closes every page above the tabs and shows [tab].
  static void open(BuildContext context, ShopTab tab) {
    Navigator.of(context).popUntil((route) => route.isFirst);
    _current?._select(tab);
  }

  static _ShellState? _current;

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  ShopTab _tab = ShopTab.home;

  @override
  void initState() {
    super.initState();
    Shell._current = this;
  }

  @override
  void dispose() {
    if (Shell._current == this) Shell._current = null;
    super.dispose();
  }

  void _select(ShopTab tab) => setState(() => _tab = tab);

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 800;
    final body = IndexedStack(
      index: _tab.index,
      children: const [
        HomeScreen(),
        CategoriesScreen(),
        CartScreen(),
        ProfileScreen(),
      ],
    );
    return PopScope(
      canPop: _tab == ShopTab.home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _select(ShopTab.home);
      },
      child: Scaffold(
        body: wide
            ? Row(
                children: [
                  NavigationRail(
                    selectedIndex: _tab.index,
                    onDestinationSelected: (i) => _select(ShopTab.values[i]),
                    labelType: NavigationRailLabelType.all,
                    destinations: [
                      for (final tab in ShopTab.values)
                        NavigationRailDestination(
                          icon: _TabIcon(tab),
                          selectedIcon: _TabIcon(tab, selected: true),
                          label: Text(tab.label),
                        ),
                    ],
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(child: body),
                ],
              )
            : body,
        bottomNavigationBar: wide
            ? null
            : NavigationBar(
                selectedIndex: _tab.index,
                onDestinationSelected: (i) => _select(ShopTab.values[i]),
                destinations: [
                  for (final tab in ShopTab.values)
                    NavigationDestination(
                      icon: _TabIcon(tab),
                      selectedIcon: _TabIcon(tab, selected: true),
                      label: tab.label,
                    ),
                ],
              ),
      ),
    );
  }
}

class _TabIcon extends StatelessWidget {
  const _TabIcon(this.tab, {this.selected = false});

  final ShopTab tab;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final icon = Icon(selected ? tab.selectedIcon : tab.icon);
    if (tab != ShopTab.cart) return icon;
    final count = context.select((Cart cart) => cart.itemCount);
    return Badge(isLabelVisible: count > 0, label: Text('$count'), child: icon);
  }
}
