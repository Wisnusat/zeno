import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// The five logical destinations in the bottom bar. The center slot is the
/// record-transaction FAB, not a tab — so only four tabs carry an index.
enum ZenoTab { home, insights, goals, settings }

/// Bottom navigation bar with a center FAB notch.
///
/// Tabs: Home · Insights · ( + ) · Goals · Settings.
/// The selected tab shows an animated pill indicator behind its icon (Material 3
/// style). A soft upward shadow lifts the bar off the content.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.currentTab,
    required this.onTabSelected,
  });

  final ZenoTab currentTab;
  final ValueChanged<ZenoTab> onTabSelected;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.canvas,
        boxShadow: [
          BoxShadow(
            color: Color(0x14003770), // rgba(0,55,112,0.08)
            blurRadius: 16,
            offset: Offset(0, -3),
          ),
        ],
      ),
      child: BottomAppBar(
        color: AppColors.canvas,
        elevation: 0,
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        height: 64,
        padding: EdgeInsets.zero,
        child: Row(
          children: [
            _NavItem(
              icon: Icons.home_outlined,
              activeIcon: Icons.home_rounded,
              label: 'Home',
              selected: currentTab == ZenoTab.home,
              onTap: () => onTabSelected(ZenoTab.home),
            ),
            _NavItem(
              icon: Icons.bar_chart_outlined,
              activeIcon: Icons.bar_chart_rounded,
              label: 'Insights',
              selected: currentTab == ZenoTab.insights,
              onTap: () => onTabSelected(ZenoTab.insights),
            ),
            // Gap reserved for the center FAB.
            const SizedBox(width: 56),
            _NavItem(
              icon: Icons.savings_outlined,
              activeIcon: Icons.savings_rounded,
              label: 'Goals',
              selected: currentTab == ZenoTab.goals,
              onTap: () => onTabSelected(ZenoTab.goals),
            ),
            _NavItem(
              icon: Icons.settings_outlined,
              activeIcon: Icons.settings_rounded,
              label: 'Settings',
              selected: currentTab == ZenoTab.settings,
              onTap: () => onTabSelected(ZenoTab.settings),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  static const _duration = Duration(milliseconds: 220);
  static const _curve = Curves.easeOut;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.inkMute;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Animated pill indicator behind the active icon.
            AnimatedContainer(
              duration: _duration,
              curve: _curve,
              padding: EdgeInsets.symmetric(
                horizontal: selected ? 16 : 0,
                vertical: selected ? 4 : 0,
              ),
              decoration: ShapeDecoration(
                color: selected
                    ? AppColors.primarySubdued
                    : Colors.transparent,
                shape: const StadiumBorder(),
              ),
              child: AnimatedSwitcher(
                duration: _duration,
                transitionBuilder: (child, anim) =>
                    ScaleTransition(scale: anim, child: child),
                child: Icon(
                  selected ? activeIcon : icon,
                  key: ValueKey(selected),
                  color: color,
                  size: 22,
                ),
              ),
            ),
            const SizedBox(height: 2),
            AnimatedDefaultTextStyle(
              duration: _duration,
              curve: _curve,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 11,
                color: color,
                fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
              ),
              child: Text(label),
            ),
          ],
        ),
      ),
    );
  }
}
