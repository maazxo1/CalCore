import 'package:flutter/material.dart';

import '../models/food_analysis.dart';

class FoodItemCard extends StatelessWidget {
  final FoodItem item;
  final Color accentColor;

  const FoodItemCard({
    super.key,
    required this.item,
    this.accentColor = const Color(0xFF00FFCC),
  });

  @override
  Widget build(BuildContext context) {
    final item = this.item;
    final nutrition = item.nutrition;
    final accent = accentColor;

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF141A25), // Surface color
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.4),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _header(context, item, accent),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _iconStat(
                    context,
                    icon: Icons.scale_outlined,
                    label: 'Weight',
                    value: '${item.weightG.toStringAsFixed(0)} g',
                  ),
                  const SizedBox(height: 18),
                  _nutritionGrid(context, nutrition, accent),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context, FoodItem item, Color accent) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [accent.withValues(alpha: 0.15), Colors.transparent],
        ),
        border: Border(
          bottom: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.displayName,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          _chip(
            item.confidenceLabel,
            _confidenceTextColor(item.confidence),
            dense: false,
            isGlowing: true,
          ),
        ],
      ),
    );
  }

  Widget _nutritionGrid(BuildContext context, Nutrition n, Color accent) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.black.withValues(alpha: 0.2), // Inset background
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              _nutritionTile(
                context,
                label: 'Calories',
                value: n.calories.toStringAsFixed(0),
                unit: 'kcal',
                color: const Color(0xFFFFD700), // Neon Gold
              ),
              const SizedBox(width: 10),
              _nutritionTile(
                context,
                label: 'Protein',
                value: n.protein.toStringAsFixed(1),
                unit: 'g',
                color: const Color(0xFF39FF14), // Neon Green
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _nutritionTile(
                context,
                label: 'Carbs',
                value: n.carbs.toStringAsFixed(1),
                unit: 'g',
                color: const Color(0xFF00F0FF), // Neon Cyan
              ),
              const SizedBox(width: 10),
              _nutritionTile(
                context,
                label: 'Fat',
                value: n.fat.toStringAsFixed(1),
                unit: 'g',
                color: const Color(0xFFFF3366), // Neon Pink
              ),
            ],
          ),
          if (n.fiber > 0) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                _nutritionTile(
                  context,
                  label: 'Fiber',
                  value: n.fiber.toStringAsFixed(1),
                  unit: 'g',
                  color: const Color(0xFFB026FF), // Neon Purple
                ),
                const SizedBox(width: 10),
                const Expanded(child: SizedBox()),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _nutritionTile(
    BuildContext context, {
    required String label,
    required String value,
    required String unit,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Colors.white.withValues(alpha: 0.03),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: color.withValues(alpha: 0.8), blurRadius: 4),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: Theme.of(
                    context,
                  ).textTheme.labelSmall?.copyWith(color: Colors.white70),
                ),
              ],
            ),
            const SizedBox(height: 6),
            RichText(
              text: TextSpan(
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
                children: [
                  TextSpan(text: value),
                  TextSpan(
                    text: ' $unit',
                    style: Theme.of(
                      context,
                    ).textTheme.labelSmall?.copyWith(color: Colors.white54),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _iconStat(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: Colors.white.withValues(alpha: 0.05),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: Colors.white70),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(
                  context,
                ).textTheme.labelSmall?.copyWith(color: Colors.white54),
              ),
              Text(
                value,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _chip(
    String text,
    Color color, {
    bool dense = true,
    bool isGlowing = false,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: dense ? 10 : 12,
        vertical: dense ? 5 : 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: color.withValues(alpha: 0.3)),
        boxShadow: isGlowing
            ? [BoxShadow(color: color.withValues(alpha: 0.2), blurRadius: 8)]
            : [],
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: dense ? 11 : 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Color _confidenceTextColor(double confidence) {
    if (confidence >= 0.75) return const Color(0xFF39FF14); // Neon Green
    if (confidence >= 0.5) return const Color(0xFFFFD700); // Neon Gold
    return const Color(0xFFFF3366); // Neon Pink
  }

}
