import 'package:flutter/material.dart';

import '../../core/app_motion.dart';
import '../../widgets/app_bottom_nav.dart';
import '../home/home_tab.dart';
import '../levels/levels_tab.dart';

/// Two-tab shell: home dashboard and the level/stage campaign.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell>
    with SingleTickerProviderStateMixin {
  int _index = 0;
  int _direction = 1;
  late final AnimationController _transition = AnimationController(
    vsync: this,
    duration: AppMotion.enter,
    value: 1,
  );

  @override
  void dispose() {
    _transition.dispose();
    super.dispose();
  }

  void _select(int index) {
    if (index == _index) return;
    setState(() {
      _direction = index > _index ? 1 : -1;
      _index = index;
    });
    _transition.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: AnimatedBuilder(
          animation: _transition,
          child: IndexedStack(
            index: _index,
            children: [
              HomeTab(onOpenLevels: () => _select(1)),
              const LevelsTab(),
            ],
          ),
          builder: (context, child) {
            final t = Curves.easeOutCubic.transform(_transition.value);
            return Opacity(
              opacity: t,
              child: Transform.translate(
                offset: Offset(_direction * (1 - t) * 18, 0),
                child: child,
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: AppBottomNav(
        index: _index,
        onChanged: _select,
      ),
    );
  }
}
