import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class MainShell extends StatelessWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  static const _tabs = [
    (label: 'History',  icon: LucideIcons.clock,    path: '/'),
    (label: 'Settings', icon: LucideIcons.settings, path: '/settings'),
  ];

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    int selectedIndex = _tabs.indexWhere((t) => t.path == location);
    if (selectedIndex < 0) selectedIndex = 0;

    return Scaffold(
      body: child,
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          FloatingActionButton.small(
            heroTag: 'fab_unlock',
            onPressed: () => context.push('/unlock'),
            tooltip: 'Unlock PDF',
            child: const Icon(LucideIcons.lockOpen),
          ),
          const SizedBox(height: 10),
          FloatingActionButton.extended(
            heroTag: 'fab_protect',
            onPressed: () => context.push('/protect'),
            icon: const Icon(LucideIcons.lock),
            label: const Text('Protect PDF'),
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endDocked,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (i) => context.go(_tabs[i].path),
        destinations: _tabs
            .map((t) => NavigationDestination(
                  icon: Icon(t.icon),
                  label: t.label,
                ))
            .toList(),
      ),
    );
  }
}
