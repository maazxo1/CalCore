import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/meal_log.dart';
import '../providers/history_provider.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0E14),
      appBar: AppBar(
        title: const Text('Meal History'),
        backgroundColor: const Color(0xFF141A25),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Consumer<HistoryProvider>(
        builder: (context, provider, _) {
          if (!provider.loaded) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF00FFCC)),
            );
          }

          if (provider.logs.isEmpty) {
            return _EmptyState();
          }

          final dayKeys = provider.logsByDay.keys.toList()..sort((a, b) => b.compareTo(a));

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            itemCount: dayKeys.length,
            itemBuilder: (context, index) {
              final key = dayKeys[index];
              final dayLogs = provider.logsByDay[key]!;
              final dayTotal = dayLogs.fold(0.0, (s, l) => s + l.totalCalories);
              final isToday = key ==
                  DateFormat('yyyy-MM-dd').format(DateTime.now());

              return _DaySection(
                dateKey: key,
                logs: dayLogs,
                dayTotal: dayTotal,
                goal: provider.goals.calories,
                isToday: isToday,
                onDelete: (id) => provider.deleteLog(id),
              );
            },
          );
        },
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF00FFCC).withValues(alpha: 0.1),
            ),
            child: const Icon(
              Icons.history_rounded,
              color: Color(0xFF00FFCC),
              size: 36,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'No meals logged yet',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Analyse a meal and tap "Log Meal" to save it here.',
            style: TextStyle(color: Colors.white38, fontSize: 14),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _DaySection extends StatelessWidget {
  final String dateKey;
  final List<MealLog> logs;
  final double dayTotal;
  final double goal;
  final bool isToday;
  final void Function(String id) onDelete;

  const _DaySection({
    required this.dateKey,
    required this.logs,
    required this.dayTotal,
    required this.goal,
    required this.isToday,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final date = DateTime.parse(dateKey);
    final label = isToday
        ? 'Today'
        : DateFormat('EEEE, MMM d').format(date);
    final progress = (dayTotal / goal).clamp(0.0, 1.0);
    final progressColor = progress >= 1.0
        ? const Color(0xFFFF3366)
        : progress >= 0.8
            ? const Color(0xFFFFD700)
            : const Color(0xFF00FFCC);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Day header
        Padding(
          padding: const EdgeInsets.only(bottom: 10, top: 8),
          child: Row(
            children: [
              Text(
                label,
                style: TextStyle(
                  color: isToday ? const Color(0xFF00FFCC) : Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              Text(
                '${dayTotal.toStringAsFixed(0)} / ${goal.toStringAsFixed(0)} kcal',
                style: TextStyle(
                  color: progressColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        // Progress bar for the day
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.white.withValues(alpha: 0.08),
            color: progressColor,
            minHeight: 4,
          ),
        ),
        const SizedBox(height: 10),
        // Meal cards
        ...logs.map((log) => _MealCard(log: log, onDelete: onDelete)),
        const SizedBox(height: 16),
      ],
    );
  }
}

class _MealCard extends StatefulWidget {
  final MealLog log;
  final void Function(String id) onDelete;

  const _MealCard({required this.log, required this.onDelete});

  @override
  State<_MealCard> createState() => _MealCardState();
}

class _MealCardState extends State<_MealCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final log = widget.log;
    final time = DateFormat('h:mm a').format(log.timestamp);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: const Color(0xFF141A25),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: Column(
        children: [
          // Header row
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: BorderRadius.circular(18),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: const Color(0xFF00FFCC).withValues(alpha: 0.12),
                    ),
                    child: const Icon(
                      Icons.restaurant_rounded,
                      color: Color(0xFF00FFCC),
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${log.count} item${log.count == 1 ? '' : 's'} · $time',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 4),
                        _MacroRow(log: log),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${log.totalCalories.toStringAsFixed(0)} kcal',
                    style: const TextStyle(
                      color: Color(0xFFFFD700),
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    _expanded ? Icons.expand_less : Icons.expand_more,
                    color: Colors.white38,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
          // Expanded food items
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 220),
            crossFadeState:
                _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            firstChild: const SizedBox.shrink(),
            secondChild: _ExpandedItems(log: log, onDelete: widget.onDelete),
          ),
        ],
      ),
    );
  }
}

class _MacroRow extends StatelessWidget {
  final MealLog log;
  const _MacroRow({required this.log});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: [
        _macro('P', log.totalProtein, const Color(0xFF39FF14)),
        _macro('C', log.totalCarbs, const Color(0xFF00F0FF)),
        _macro('F', log.totalFat, const Color(0xFFFF3366)),
      ],
    );
  }

  Widget _macro(String label, double value, Color color) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: label,
            style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w800),
          ),
          TextSpan(
            text: ' ${value.toStringAsFixed(0)}g',
            style: const TextStyle(color: Colors.white54, fontSize: 10),
          ),
        ],
      ),
    );
  }
}

class _ExpandedItems extends StatelessWidget {
  final MealLog log;
  final void Function(String id) onDelete;

  const _ExpandedItems({required this.log, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.06)),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...log.foodItems.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  const Icon(Icons.fiber_manual_record,
                      size: 6, color: Colors.white38),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item.displayName,
                      style: const TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ),
                  Text(
                    '${item.calories.toStringAsFixed(0)} kcal',
                    style: const TextStyle(color: Colors.white38, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => onDelete(log.id),
              icon: const Icon(Icons.delete_outline_rounded,
                  size: 16, color: Color(0xFFFF3366)),
              label: const Text(
                'Delete',
                style: TextStyle(color: Color(0xFFFF3366), fontSize: 12),
              ),
              style: TextButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
