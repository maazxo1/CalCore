import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/meal_log.dart';

class HistoryService {
  static const _logsKey = 'meal_logs_v1';
  static const _goalsKey = 'daily_goals_v1';
  static const _apiUrlKey = 'api_url_v1';
  static const _onboardingKey = 'has_onboarded_v1';

  Future<List<MealLog>> loadLogs() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_logsKey);
    if (raw == null) return [];
    final list = json.decode(raw) as List;
    return list
        .map((e) => MealLog.fromJson(e as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  Future<void> saveLogs(List<MealLog> logs) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _logsKey,
      json.encode(logs.map((e) => e.toJson()).toList()),
    );
  }

  Future<DailyGoals> loadGoals() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_goalsKey);
    if (raw == null) return const DailyGoals();
    return DailyGoals.fromJson(json.decode(raw) as Map<String, dynamic>);
  }

  Future<void> saveGoals(DailyGoals goals) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_goalsKey, json.encode(goals.toJson()));
  }

  Future<String?> loadApiUrl() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_apiUrlKey);
  }

  Future<void> saveApiUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_apiUrlKey, url);
  }

  Future<bool> hasCompletedOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_onboardingKey) ?? false;
  }

  Future<void> setOnboardingComplete() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingKey, true);
  }
}

class DailyGoals {
  final double calories;
  final double protein;
  final double carbs;
  final double fat;

  const DailyGoals({
    this.calories = 2000,
    this.protein = 150,
    this.carbs = 250,
    this.fat = 65,
  });

  Map<String, dynamic> toJson() => {
        'calories': calories,
        'protein': protein,
        'carbs': carbs,
        'fat': fat,
      };

  factory DailyGoals.fromJson(Map<String, dynamic> json) => DailyGoals(
        calories: (json['calories'] ?? 2000).toDouble(),
        protein: (json['protein'] ?? 150).toDouble(),
        carbs: (json['carbs'] ?? 250).toDouble(),
        fat: (json['fat'] ?? 65).toDouble(),
      );

  DailyGoals copyWith({
    double? calories,
    double? protein,
    double? carbs,
    double? fat,
  }) =>
      DailyGoals(
        calories: calories ?? this.calories,
        protein: protein ?? this.protein,
        carbs: carbs ?? this.carbs,
        fat: fat ?? this.fat,
      );
}
