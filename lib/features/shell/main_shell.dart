import 'package:flutter/material.dart';

import '../../widgets/app_bottom_nav.dart';
import '../home/home_tab.dart';
import '../levels/levels_tab.dart';

/// Two-tab shell: home dashboard and the level/stage campaign.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _index,
          children: [
            HomeTab(onOpenLevels: () => setState(() => _index = 1)),
            const LevelsTab(),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNav(
        index: _index,
        onChanged: (index) => setState(() => _index = index),
      ),
    );
  }
}
