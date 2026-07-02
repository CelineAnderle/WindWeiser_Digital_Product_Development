import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'navi_leiste.dart';

/// Rahmen für alle Tab-Screens: zeigt den aktiven Branch als Body und
/// darunter die persistente [NaviLeiste].
class ScaffoldWithNav extends StatelessWidget {
  const ScaffoldWithNav({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NaviLeiste(
        currentIndex: navigationShell.currentIndex,
        onTap: (index) => navigationShell.goBranch(
          index,
          // Erneutes Tippen auf den aktiven Tab springt zu dessen Wurzel zurück.
          initialLocation: index == navigationShell.currentIndex,
        ),
      ),
    );
  }
}
