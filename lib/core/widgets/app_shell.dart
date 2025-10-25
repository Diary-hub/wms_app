import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class AppShell extends StatelessWidget {
  final Widget child; // The page content will be injected here

  const AppShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    // We use LayoutBuilder to make it responsive
    return LayoutBuilder(
      builder: (context, constraints) {
        // --- Mobile View ---
        if (constraints.maxWidth < 600) {
          return Scaffold(
            body: child, // The active page
            bottomNavigationBar: BottomNavigationBar(
              currentIndex: _calculateSelectedIndex(context),
              onTap: (index) => _onItemTapped(index, context),
              items: [
                BottomNavigationBarItem(icon: Icon(PhosphorIcons.gauge()), label: 'داشبۆرد'),
                BottomNavigationBarItem(icon: Icon(PhosphorIcons.package()), label: 'کۆگا'),
                BottomNavigationBarItem(
                  icon: Icon(PhosphorIcons.arrowsLeftRight()),
                  label: 'Stock',
                ),
                BottomNavigationBarItem(icon: Icon(PhosphorIcons.factory()), label: 'بەرهەمهێنان'),
              ],
            ),
          );
        }

        // --- Desktop View ---
        return Scaffold(
          body: Row(
            textDirection: TextDirection.rtl,

            children: [
              NavigationRail(
                selectedIndex: _calculateSelectedIndex(context),
                onDestinationSelected: (index) => _onItemTapped(index, context),
                labelType: NavigationRailLabelType.all,
                extended: false, // Set to true for a wider, labeled rail
                destinations: [
                  NavigationRailDestination(
                    icon: Icon(PhosphorIcons.gauge()),
                    label: Text('داشبۆرد'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(PhosphorIcons.package()),
                    label: Text('کۆگا'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(PhosphorIcons.arrowsLeftRight()),
                    label: Text('مامەڵەکان'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(PhosphorIcons.factory()),
                    label: Text('بەرهەمهێنان'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(PhosphorIcons.chartBar()),
                    label: Text('پوختە'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(PhosphorIcons.gear()),
                    label: Text('ڕێکخستن'),
                  ),
                ],
              ),
              const VerticalDivider(thickness: 1, width: 1),
              // Main content area
              Expanded(
                child: child, // The active page
              ),
            ],
          ),
        );
      },
    );
  }

  // Helper method to determine the selected index from the route
  int _calculateSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.toString();
    if (location.startsWith('/dashboard')) return 0;
    if (location.startsWith('/items')) return 1;
    if (location.startsWith('/transactions')) return 2;
    if (location.startsWith('/production')) return 3;
    if (location.startsWith('/summary')) return 4;
    if (location.startsWith('/settings')) return 5;
    return 0;
  }

  // Helper method to navigate when an item is tapped
  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go('/dashboard');
        break;
      case 1:
        context.go('/items');
        break;
      case 2:
        context.go('/transactions');
        break;
      case 3:
        context.go('/production');
        break;
      case 4:
        context.go('/summary');
        break;
      case 5:
        context.go('/settings');
        break;
    }
  }
}
