import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/history_provider.dart';
import '../screens/history_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/stats_screen.dart';
import '../screens/tdee_screen.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  void _go(BuildContext context, Widget screen) {
    Navigator.pop(context); // close drawer
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: const Color(0xFF0F1319),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(28)),
      ),
      child: SafeArea(
        child: Column(
          children: [
            _DrawerHeader(),
            const SizedBox(height: 8),
            _DrawerItem(
              icon: Icons.history_rounded,
              label: 'Meal History',
              subtitle: 'View & manage logged meals',
              color: const Color(0xFF00FFCC),
              onTap: () => _go(context, const HistoryScreen()),
            ),
            _DrawerItem(
              icon: Icons.bar_chart_rounded,
              label: 'Weekly Stats',
              subtitle: 'Charts, streaks & macro trends',
              color: const Color(0xFF1982C4),
              onTap: () => _go(context, const StatsScreen()),
            ),
            _DrawerItem(
              icon: Icons.calculate_rounded,
              label: 'TDEE Calculator',
              subtitle: 'Find your ideal calorie target',
              color: const Color(0xFFFFD700),
              onTap: () => _go(context, const TdeeScreen()),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Divider(color: Colors.white.withValues(alpha: 0.08)),
            ),
            _DrawerItem(
              icon: Icons.settings_rounded,
              label: 'Settings',
              subtitle: 'Server URL, goals & data',
              color: Colors.white54,
              onTap: () => _go(context, const SettingsScreen()),
            ),
            const Spacer(),
            _DrawerFooter(),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Drawer Header — branding + today's progress
// ---------------------------------------------------------------------------

class _DrawerHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<HistoryProvider>(
      builder: (context, history, _) {
        final calories = history.todayCalories;
        final goal = history.goals.calories;
        final progress = (calories / goal).clamp(0.0, 1.0);
        final streak = history.currentStreak;
        final color = calories > goal
            ? const Color(0xFFFF3366)
            : progress >= 0.8
                ? const Color(0xFFFFD700)
                : const Color(0xFF00FFCC);

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
          decoration: BoxDecoration(
            color: const Color(0xFF141A25),
            border: Border(
              bottom: BorderSide(color: Colors.white.withValues(alpha: 0.06)),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: const Color(0xFF00FFCC).withValues(alpha: 0.15),
                      border: Border.all(
                        color: const Color(0xFF00FFCC).withValues(alpha: 0.3),
                      ),
                    ),
                    child: const Icon(Icons.restaurant_menu_rounded,
                        color: Color(0xFF00FFCC), size: 20),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'CalCore',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 18,
                        ),
                      ),
                      if (streak > 0)
                        Row(
                          children: [
                            const Icon(Icons.local_fire_department_rounded,
                                size: 12, color: Color(0xFFFF6B35)),
                            const SizedBox(width: 3),
                            Text(
                              '$streak day streak',
                              style: const TextStyle(
                                color: Color(0xFFFF6B35),
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
              if (history.todayLogs.isNotEmpty) ...[
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Today',
                      style: TextStyle(
                        color: color,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '${calories.toStringAsFixed(0)} / ${goal.toStringAsFixed(0)} kcal',
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: Colors.white.withValues(alpha: 0.08),
                    color: color,
                    minHeight: 5,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Drawer Item
// ---------------------------------------------------------------------------

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: color.withValues(alpha: 0.12),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        title: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(color: Colors.white38, fontSize: 11),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios_rounded,
          size: 13,
          color: Colors.white.withValues(alpha: 0.2),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Drawer Footer
// ---------------------------------------------------------------------------

class _DrawerFooter extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded,
              size: 14, color: Colors.white24),
          const SizedBox(width: 8),
          Text(
            'CalCore v1.0.0 · AI Nutrition Analysis',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.2), fontSize: 11),
          ),
        ],
      ),
    );
  }
}
