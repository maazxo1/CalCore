import 'package:flutter/foundation.dart';
import '../models/meal_log.dart';
import '../services/history_service.dart';

class HistoryProvider extends ChangeNotifier {
  final HistoryService _service;

  HistoryProvider({HistoryService? service})
      : _service = service ?? HistoryService() {
    _load();
  }

  List<MealLog> _logs = [];
  List<MealLog> get logs => List.unmodifiable(_logs);

  DailyGoals _goals = const DailyGoals();
  DailyGoals get goals => _goals;

  bool _loaded = false;
  bool get loaded => _loaded;

  // ---------------------------------------------------------------------------
  // Streak
  // ---------------------------------------------------------------------------

  int get currentStreak {
    if (_logs.isEmpty) return 0;
    final byDay = logsByDay;
    final now = DateTime.now();
    int streak = 0;
    var check = DateTime(now.year, now.month, now.day);
    while (true) {
      final key =
          '${check.year}-${check.month.toString().padLeft(2, '0')}-${check.day.toString().padLeft(2, '0')}';
      if (byDay.containsKey(key)) {
        streak++;
        check = check.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    return streak;
  }

  // ---------------------------------------------------------------------------
  // Last 7 days (for charts)
  // ---------------------------------------------------------------------------

  /// Returns a list of 7 entries [oldest → today], each with date + total calories.
  List<DayCalories> get last7Days {
    final byDay = logsByDay;
    final now = DateTime.now();
    return List.generate(7, (i) {
      final date = now.subtract(Duration(days: 6 - i));
      final key =
          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      final logs = byDay[key] ?? [];
      return DayCalories(
        date: date,
        calories: logs.fold(0.0, (s, l) => s + l.totalCalories),
        protein: logs.fold(0.0, (s, l) => s + l.totalProtein),
        carbs: logs.fold(0.0, (s, l) => s + l.totalCarbs),
        fat: logs.fold(0.0, (s, l) => s + l.totalFat),
      );
    });
  }

  // ---------------------------------------------------------------------------
  // Today's totals
  // ---------------------------------------------------------------------------

  List<MealLog> get todayLogs {
    final now = DateTime.now();
    return _logs.where((log) {
      final t = log.timestamp;
      return t.year == now.year && t.month == now.month && t.day == now.day;
    }).toList();
  }

  double get todayCalories =>
      todayLogs.fold(0, (sum, l) => sum + l.totalCalories);
  double get todayProtein =>
      todayLogs.fold(0, (sum, l) => sum + l.totalProtein);
  double get todayCarbs => todayLogs.fold(0, (sum, l) => sum + l.totalCarbs);
  double get todayFat => todayLogs.fold(0, (sum, l) => sum + l.totalFat);

  // ---------------------------------------------------------------------------
  // Logs grouped by date key "yyyy-MM-dd"
  // ---------------------------------------------------------------------------

  Map<String, List<MealLog>> get logsByDay {
    final map = <String, List<MealLog>>{};
    for (final log in _logs) {
      final key =
          '${log.timestamp.year}-${log.timestamp.month.toString().padLeft(2, '0')}-${log.timestamp.day.toString().padLeft(2, '0')}';
      map.putIfAbsent(key, () => []).add(log);
    }
    return map;
  }

  // ---------------------------------------------------------------------------
  // Mutations
  // ---------------------------------------------------------------------------

  Future<void> addLog(MealLog log) async {
    _logs.insert(0, log);
    notifyListeners();
    await _service.saveLogs(_logs);
  }

  Future<void> deleteLog(String id) async {
    _logs.removeWhere((l) => l.id == id);
    notifyListeners();
    await _service.saveLogs(_logs);
  }

  Future<void> clearAll() async {
    _logs.clear();
    notifyListeners();
    await _service.saveLogs(_logs);
  }

  Future<void> updateGoals(DailyGoals goals) async {
    _goals = goals;
    notifyListeners();
    await _service.saveGoals(goals);
  }

  // ---------------------------------------------------------------------------
  // Internal
  // ---------------------------------------------------------------------------

  Future<void> _load() async {
    _logs = await _service.loadLogs();
    _goals = await _service.loadGoals();
    _loaded = true;
    notifyListeners();
  }
}

class DayCalories {
  final DateTime date;
  final double calories;
  final double protein;
  final double carbs;
  final double fat;

  const DayCalories({
    required this.date,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
  });
}
