import 'package:flutter/material.dart';
import 'package:meal_planing/meals_page.dart';
import 'package:meal_planing/profile_screen.dart';
import 'package:meal_planing/progress_page.dart';
import 'package:meal_planing/reports_page.dart';

import 'app_colors.dart';
import 'home_page.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  // Switch tab from any child widget
  void _switchTab(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    // Pages — HomePage needs tab-switch callbacks
    final pages = [
      HomePage(
        onLogMealTap: () => _switchTab(1), // → Meals tab
        onViewProgressTap: () => _switchTab(2), // → Progress tab
      ),
      const MealPage(),
      const ProgressPage(),
      const ReportsPage(),
      const ProfilePage(),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: pages[_currentIndex],
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFD8DEE6), width: 1.2)),
        ),
        child: SafeArea(
          top: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isCompact = constraints.maxWidth < 390;

              return SizedBox(
                height: isCompact ? 86 : 96,
                child: Row(
                  children: [
                    Expanded(
                      child: _NavItem(
                        icon: Icons.home_outlined,
                        activeIcon: Icons.home_rounded,
                        label: 'Home',
                        active: _currentIndex == 0,
                        compact: isCompact,
                        onTap: () => setState(() => _currentIndex = 0),
                      ),
                    ),
                    Expanded(
                      child: _NavItem(
                        icon: Icons.restaurant_outlined,
                        activeIcon: Icons.restaurant,
                        label: 'Meals',
                        active: _currentIndex == 1,
                        compact: isCompact,
                        onTap: () => setState(() => _currentIndex = 1),
                      ),
                    ),
                    Expanded(
                      child: _NavItem(
                        icon: Icons.show_chart_rounded,
                        activeIcon: Icons.show_chart_rounded,
                        label: 'Progress',
                        active: _currentIndex == 2,
                        compact: isCompact,
                        onTap: () => setState(() => _currentIndex = 2),
                      ),
                    ),
                    Expanded(
                      child: _NavItem(
                        icon: Icons.description_outlined,
                        activeIcon: Icons.description,
                        label: 'Reports',
                        active: _currentIndex == 3,
                        compact: isCompact,
                        onTap: () => setState(() => _currentIndex = 3),
                      ),
                    ),
                    Expanded(
                      child: _NavItem(
                        icon: Icons.person_outline_rounded,
                        activeIcon: Icons.person,
                        label: 'Profile',
                        active: _currentIndex == 4,
                        compact: isCompact,
                        onTap: () => setState(() => _currentIndex = 4),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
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
    required this.active,
    required this.compact,
    required this.onTap,
  });

  final IconData icon, activeIcon;
  final String label;
  final bool active;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final activeColor = AppColors.brandGreen;
    const inactiveColor = Color(0xFF4C586E);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: compact ? 2 : 4, vertical: 8),
        height: compact ? 64 : 74,
        decoration: BoxDecoration(
          color: active ? const Color(0xFFE5F4EE) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              active ? activeIcon : icon,
              size: compact ? 28 : 34,
              color: active ? activeColor : inactiveColor,
            ),
            SizedBox(height: compact ? 4 : 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: compact ? 12 : 15,
                fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                color: active ? activeColor : inactiveColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
