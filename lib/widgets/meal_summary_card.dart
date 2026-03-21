import 'package:flutter/material.dart';

import '../models/food_analysis.dart';
import 'macro_ring.dart';

class MealSummaryCard extends StatelessWidget {
  final FoodAnalysisResponse response;

  const MealSummaryCard({super.key, required this.response});

  @override
  Widget build(BuildContext context) {
    final total = response.foodItems.fold(
      const Nutrition(calories: 0, protein: 0, carbs: 0, fat: 0, fiber: 0),
      (acc, item) => acc + item.nutrition,
    );

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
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
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFF00FFCC).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFF00FFCC).withValues(alpha: 0.3),
                    ),
                  ),
                  child: const Icon(
                    Icons.insights_rounded,
                    color: Color(0xFF00FFCC),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Meal Summary',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(color: Colors.white),
                ),
                const Spacer(),
                _pill(
                  context,
                  '${response.count} item${response.count == 1 ? '' : 's'}',
                ),
              ],
            ),
            const SizedBox(height: 24),
            Center(
              child: MacroRing(
                proteinG: total.protein,
                carbsG: total.carbs,
                fatG: total.fat,
                calories: total.calories,
              ),
            ),
            const SizedBox(height: 20),
            Divider(color: Colors.white.withValues(alpha: 0.1), height: 1),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _statTile(
                    context,
                    title: 'Total Weight',
                    value: response.totalWeightG,
                    unit: 'g',
                    icon: Icons.scale_rounded,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _statTile(
                    context,
                    title: 'Fiber',
                    value: total.fiber,
                    unit: 'g',
                    icon: Icons.grass_rounded,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _pill(BuildContext context, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white.withValues(alpha: 0.1),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _statTile(
    BuildContext context, {
    required String title,
    required double value,
    required String unit,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.black.withValues(alpha: 0.2), // Darker inset background
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: Colors.white.withValues(alpha: 0.05),
            ),
            child: Icon(icon, size: 18, color: Colors.white70),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(
                    context,
                  ).textTheme.labelSmall?.copyWith(color: Colors.white54),
                ),
                const SizedBox(height: 4),
                _AnimatedValue(value: value, unit: unit),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AnimatedValue extends StatelessWidget {
  final double value;
  final String unit;

  const _AnimatedValue({required this.value, required this.unit});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 750),
      curve: Curves.easeOutCubic,
      tween: Tween(begin: 0, end: value),
      builder: (context, animated, _) {
        return RichText(
          text: TextSpan(
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
            children: [
              TextSpan(text: animated.toStringAsFixed(1)),
              TextSpan(
                text: ' $unit',
                style: Theme.of(
                  context,
                ).textTheme.labelSmall?.copyWith(color: Colors.white54),
              ),
            ],
          ),
        );
      },
    );
  }
}
