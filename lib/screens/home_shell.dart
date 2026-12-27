import 'package:flutter/material.dart';

import '../data/store.dart';
import '../l10n.dart';
import 'add_meal_screen.dart';
import 'dashboard_screen.dart';
import 'water_screen.dart';
import 'week_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.store});

  final GymStore store;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  Future<void> _openAddMeal() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => AddMealScreen(store: widget.store),
        fullscreenDialog: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S(widget.store.lang);
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: <Widget>[
          DashboardScreen(
            store: widget.store,
            onAddMeal: _openAddMeal,
            onOpenWater: () => setState(() => _index = 2),
          ),
          AddMealScreen(store: widget.store, embedded: true),
          WaterScreen(store: widget.store),
          WeekScreen(store: widget.store),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: <NavigationDestination>[
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: s.home,
          ),
          NavigationDestination(
            icon: const Icon(Icons.restaurant_outlined),
            selectedIcon: const Icon(Icons.restaurant_rounded),
            label: s.addMeal,
          ),
          NavigationDestination(
            icon: const Icon(Icons.water_drop_outlined),
            selectedIcon: const Icon(Icons.water_drop_rounded),
            label: s.water,
          ),
          NavigationDestination(
            icon: const Icon(Icons.bar_chart_outlined),
            selectedIcon: const Icon(Icons.bar_chart_rounded),
            label: s.week,
          ),
        ],
      ),
    );
  }
}
