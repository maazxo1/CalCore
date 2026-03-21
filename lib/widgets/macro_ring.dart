import 'package:flutter/material.dart';
import 'package:percent_indicator/percent_indicator.dart';

class MacroRing extends StatelessWidget {
  final double proteinG;
  final double carbsG;
  final double fatG;
  final double calories;

  const MacroRing({
    super.key,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    required this.calories,
  });

  static const _proteinColor = Color(0xFF39FF14); // Neon Green
  static const _carbsColor = Color(0xFF00F0FF); // Neon Cyan
  static const _fatColor = Color(0xFFFF3366); // Neon Pink

  @override
  Widget build(BuildContext context) {
    final total = (proteinG * 4) + (carbsG * 4) + (fatG * 9);
    final proteinPct = total > 0
        ? ((proteinG * 4) / total).clamp(0.0, 1.0)
        : 0.0;
    final carbsPct = total > 0 ? ((carbsG * 4) / total).clamp(0.0, 1.0) : 0.0;
    final fatPct = total > 0 ? ((fatG * 9) / total).clamp(0.0, 1.0) : 0.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 172,
          height: 172,
          child: Stack(
            alignment: Alignment.center,
            children: [
              _ringWithGlow(
                radius: 78,
                percent: carbsPct,
                color: _carbsColor,
                background: _carbsColor.withValues(alpha: 0.1),
              ),
              _ringWithGlow(
                radius: 62,
                percent: proteinPct,
                color: _proteinColor,
                background: _proteinColor.withValues(alpha: 0.1),
              ),
              _ringWithGlow(
                radius: 46,
                percent: fatPct,
                color: _fatColor,
                background: _fatColor.withValues(alpha: 0.1),
              ),
              Container(
                width: 74,
                height: 74,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF0B0E14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.5),
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                  ],
                  border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TweenAnimationBuilder<double>(
                      duration: const Duration(milliseconds: 900),
                      curve: Curves.easeOutCubic,
                      tween: Tween(begin: 0, end: calories),
                      builder: (context, value, _) {
                        return Text(
                          value.toStringAsFixed(0),
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                        );
                      },
                    ),
                    Text(
                      'kcal',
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
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: WrapAlignment.center,
          children: [
            _legendPill(
              _proteinColor,
              'Protein ${proteinG.toStringAsFixed(0)}g',
            ),
            _legendPill(_carbsColor, 'Carbs ${carbsG.toStringAsFixed(0)}g'),
            _legendPill(_fatColor, 'Fat ${fatG.toStringAsFixed(0)}g'),
          ],
        ),
      ],
    );
  }

  Widget _ringWithGlow({
    required double radius,
    required double percent,
    required Color color,
    required Color background,
  }) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          // Simulate a neon glow for the ring itself
          BoxShadow(
            color: color.withValues(alpha: 0.15),
            blurRadius: 12,
            spreadRadius: 1,
          ),
        ],
      ),
      child: CircularPercentIndicator(
        radius: radius,
        lineWidth: 10,
        percent: percent,
        animation: true,
        animationDuration: 900,
        animateFromLastPercent: true,
        progressColor: color,
        backgroundColor: background,
        circularStrokeCap: CircularStrokeCap.round,
      ),
    );
  }

  Widget _legendPill(Color color, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(100),
        color: color.withValues(alpha: 0.1),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.8),
                  blurRadius: 4,
                  spreadRadius: 1,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
        ],
      ),
    );
  }
}
