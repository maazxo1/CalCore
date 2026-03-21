import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../providers/history_provider.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0E14),
      appBar: AppBar(
        title: const Text('Weekly Stats'),
        backgroundColor: const Color(0xFF141A25),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Consumer<HistoryProvider>(
        builder: (context, history, _) {
          if (!history.loaded) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF00FFCC)),
            );
          }

          final days = history.last7Days;
          final streak = history.currentStreak;
          final goal = history.goals.calories;
          final totalLogs = history.logs.length;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
              _StatsRow(streak: streak, totalLogs: totalLogs, goal: goal),
              const SizedBox(height: 20),
              _CalorieChart(days: days, goal: goal),
              const SizedBox(height: 20),
              _WeeklyMacrosCard(days: days),
              const SizedBox(height: 20),
              _BestDayCard(days: days, goal: goal),
            ],
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Top stats row
// ---------------------------------------------------------------------------

class _StatsRow extends StatelessWidget {
  final int streak;
  final int totalLogs;
  final double goal;

  const _StatsRow(
      {required this.streak, required this.totalLogs, required this.goal});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _StatTile(
          icon: Icons.local_fire_department_rounded,
          color: const Color(0xFFFF6B35),
          label: 'Streak',
          value: '$streak',
          unit: streak == 1 ? 'day' : 'days',
        ),
        const SizedBox(width: 12),
        _StatTile(
          icon: Icons.restaurant_rounded,
          color: const Color(0xFF00FFCC),
          label: 'Total Meals',
          value: '$totalLogs',
          unit: 'logged',
        ),
        const SizedBox(width: 12),
        _StatTile(
          icon: Icons.flag_rounded,
          color: const Color(0xFFFFD700),
          label: 'Daily Goal',
          value: goal.toStringAsFixed(0),
          unit: 'kcal',
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;
  final String unit;

  const _StatTile({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: const Color(0xFF141A25),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              unit,
              style: const TextStyle(color: Colors.white38, fontSize: 10),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 10,
                  fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Calorie Bar Chart
// ---------------------------------------------------------------------------

class _CalorieChart extends StatelessWidget {
  final List<DayCalories> days;
  final double goal;

  const _CalorieChart({required this.days, required this.goal});

  @override
  Widget build(BuildContext context) {
    final maxY = [
      goal * 1.3,
      ...days.map((d) => d.calories),
    ].reduce((a, b) => a > b ? a : b);

    final barGroups = days.asMap().entries.map((entry) {
      final i = entry.key;
      final d = entry.value;
      final color = d.calories == 0
          ? Colors.white12
          : d.calories > goal
              ? const Color(0xFFFF3366)
              : d.calories >= goal * 0.8
                  ? const Color(0xFFFFD700)
                  : const Color(0xFF00FFCC);

      return BarChartGroupData(
        x: i,
        barRods: [
          BarChartRodData(
            toY: d.calories == 0 ? 0.0 : d.calories,
            gradient: LinearGradient(
              colors: [color.withValues(alpha: 0.5), color],
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
            ),
            width: 28,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(8)),
            backDrawRodData: BackgroundBarChartRodData(
              show: true,
              toY: maxY,
              color: Colors.white.withValues(alpha: 0.03),
            ),
          ),
        ],
      );
    }).toList();

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: const Color(0xFF141A25),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.bar_chart_rounded,
                  color: Color(0xFF00FFCC), size: 18),
              const SizedBox(width: 8),
              const Text(
                'Calories — Last 7 Days',
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 14),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(99),
                  color: Colors.white.withValues(alpha: 0.08),
                ),
                child: Row(
                  children: [
                    Container(
                        width: 16,
                        height: 2,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(1),
                          color: Colors.white38,
                        )),
                    const SizedBox(width: 4),
                    const Text('goal',
                        style: TextStyle(
                            color: Colors.white38,
                            fontSize: 10,
                            fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 180,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: maxY,
                minY: 0,
                barGroups: barGroups,
                extraLinesData: ExtraLinesData(
                  horizontalLines: [
                    HorizontalLine(
                      y: goal,
                      color: Colors.white38,
                      strokeWidth: 1.5,
                      dashArray: [6, 4],
                    ),
                  ],
                ),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 28,
                      getTitlesWidget: (value, meta) {
                        final i = value.toInt();
                        if (i < 0 || i >= days.length) {
                          return const SizedBox.shrink();
                        }
                        final isToday = i == 6;
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            isToday
                                ? 'Today'
                                : DateFormat('E')
                                    .format(days[i].date),
                            style: TextStyle(
                              color: isToday
                                  ? const Color(0xFF00FFCC)
                                  : Colors.white38,
                              fontSize: 10,
                              fontWeight: isToday
                                  ? FontWeight.w800
                                  : FontWeight.w500,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: goal / 2,
                  getDrawingHorizontalLine: (_) => FlLine(
                    color: Colors.white.withValues(alpha: 0.05),
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(show: false),
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => const Color(0xFF1E2535),
                    tooltipRoundedRadius: 10,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final kcal = rod.toY.toStringAsFixed(0);
                      return BarTooltipItem(
                        '$kcal kcal',
                        const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Weekly macros summary
// ---------------------------------------------------------------------------

class _WeeklyMacrosCard extends StatelessWidget {
  final List<DayCalories> days;

  const _WeeklyMacrosCard({required this.days});

  @override
  Widget build(BuildContext context) {
    final protein = days.fold(0.0, (s, d) => s + d.protein);
    final carbs = days.fold(0.0, (s, d) => s + d.carbs);
    final fat = days.fold(0.0, (s, d) => s + d.fat);
    final calories = days.fold(0.0, (s, d) => s + d.calories);

    final totalMacroKcal = protein * 4 + carbs * 4 + fat * 9;
    final proteinPct =
        totalMacroKcal > 0 ? (protein * 4) / totalMacroKcal : 0.0;
    final carbsPct =
        totalMacroKcal > 0 ? (carbs * 4) / totalMacroKcal : 0.0;
    final fatPct = totalMacroKcal > 0 ? (fat * 9) / totalMacroKcal : 0.0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: const Color(0xFF141A25),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.pie_chart_rounded,
                  color: Color(0xFF00FFCC), size: 18),
              const SizedBox(width: 8),
              const Text(
                '7-Day Macro Breakdown',
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 14),
              ),
              const Spacer(),
              Text(
                '${calories.toStringAsFixed(0)} kcal total',
                style: const TextStyle(color: Colors.white38, fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _macroBar(proteinPct, carbsPct, fatPct),
          const SizedBox(height: 16),
          Row(
            children: [
              _macroLegend('Protein', protein, proteinPct,
                  const Color(0xFF39FF14)),
              _macroLegend(
                  'Carbs', carbs, carbsPct, const Color(0xFF00F0FF)),
              _macroLegend('Fat', fat, fatPct, const Color(0xFFFF3366)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _macroBar(double p, double c, double f) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: SizedBox(
        height: 12,
        child: Row(
          children: [
            if (p > 0)
              Expanded(
                flex: (p * 100).round(),
                child: Container(color: const Color(0xFF39FF14)),
              ),
            if (c > 0)
              Expanded(
                flex: (c * 100).round(),
                child: Container(color: const Color(0xFF00F0FF)),
              ),
            if (f > 0)
              Expanded(
                flex: (f * 100).round(),
                child: Container(color: const Color(0xFFFF3366)),
              ),
            if (p == 0 && c == 0 && f == 0)
              Expanded(
                child: Container(
                    color: Colors.white.withValues(alpha: 0.08)),
              ),
          ],
        ),
      ),
    );
  }

  Widget _macroLegend(
      String label, double grams, double pct, Color color) {
    return Expanded(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color,
                  boxShadow: [
                    BoxShadow(
                        color: color.withValues(alpha: 0.6), blurRadius: 4)
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Text(label,
                  style: const TextStyle(
                      color: Colors.white54, fontSize: 11)),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${grams.toStringAsFixed(0)}g',
            style: TextStyle(
                color: color,
                fontWeight: FontWeight.w800,
                fontSize: 14),
          ),
          Text(
            '${(pct * 100).toStringAsFixed(0)}%',
            style:
                const TextStyle(color: Colors.white30, fontSize: 10),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Best day card
// ---------------------------------------------------------------------------

class _BestDayCard extends StatelessWidget {
  final List<DayCalories> days;
  final double goal;

  const _BestDayCard({required this.days, required this.goal});

  @override
  Widget build(BuildContext context) {
    final logged = days.where((d) => d.calories > 0).toList();
    if (logged.isEmpty) return const SizedBox.shrink();

    // Day closest to goal
    final bestDay = logged.reduce((a, b) =>
        (a.calories - goal).abs() < (b.calories - goal).abs() ? a : b);
    final diff = bestDay.calories - goal;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: const Color(0xFF141A25),
        border: Border.all(
            color: const Color(0xFFFFD700).withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: const Color(0xFFFFD700).withValues(alpha: 0.12),
            ),
            child: const Icon(Icons.emoji_events_rounded,
                color: Color(0xFFFFD700), size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Best Day This Week',
                    style: TextStyle(
                        color: Colors.white54,
                        fontSize: 11,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(
                  DateFormat('EEEE, MMM d').format(bestDay.date),
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 14),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${bestDay.calories.toStringAsFixed(0)} kcal',
                style: const TextStyle(
                    color: Color(0xFFFFD700),
                    fontWeight: FontWeight.w900,
                    fontSize: 16),
              ),
              Text(
                diff >= 0
                    ? '+${diff.toStringAsFixed(0)} over goal'
                    : '${diff.toStringAsFixed(0)} under goal',
                style: TextStyle(
                  color: diff.abs() < 100
                      ? const Color(0xFF39FF14)
                      : Colors.white38,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
