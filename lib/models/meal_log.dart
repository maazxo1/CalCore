import 'food_analysis.dart';

class MealLog {
  final String id;
  final DateTime timestamp;
  final List<LoggedFoodItem> foodItems;
  final double totalCalories;
  final double totalProtein;
  final double totalCarbs;
  final double totalFat;
  final double totalFiber;
  final double totalWeightG;
  final int count;

  const MealLog({
    required this.id,
    required this.timestamp,
    required this.foodItems,
    required this.totalCalories,
    required this.totalProtein,
    required this.totalCarbs,
    required this.totalFat,
    required this.totalFiber,
    required this.totalWeightG,
    required this.count,
  });

  factory MealLog.fromResponse(FoodAnalysisResponse response) {
    final total = response.foodItems.fold(
      const Nutrition(calories: 0, protein: 0, carbs: 0, fat: 0, fiber: 0),
      (acc, item) => acc + item.nutrition,
    );
    return MealLog(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      timestamp: DateTime.now(),
      foodItems: response.foodItems.map(LoggedFoodItem.fromFoodItem).toList(),
      totalCalories: total.calories,
      totalProtein: total.protein,
      totalCarbs: total.carbs,
      totalFat: total.fat,
      totalFiber: total.fiber,
      totalWeightG: response.totalWeightG,
      count: response.count,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'timestamp': timestamp.toIso8601String(),
        'food_items': foodItems.map((e) => e.toJson()).toList(),
        'total_calories': totalCalories,
        'total_protein': totalProtein,
        'total_carbs': totalCarbs,
        'total_fat': totalFat,
        'total_fiber': totalFiber,
        'total_weight_g': totalWeightG,
        'count': count,
      };

  factory MealLog.fromJson(Map<String, dynamic> json) => MealLog(
        id: json['id'] as String? ?? '',
        timestamp: DateTime.parse(json['timestamp'] as String),
        foodItems: (json['food_items'] as List? ?? [])
            .map((e) => LoggedFoodItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        totalCalories: (json['total_calories'] ?? 0).toDouble(),
        totalProtein: (json['total_protein'] ?? 0).toDouble(),
        totalCarbs: (json['total_carbs'] ?? 0).toDouble(),
        totalFat: (json['total_fat'] ?? 0).toDouble(),
        totalFiber: (json['total_fiber'] ?? 0).toDouble(),
        totalWeightG: (json['total_weight_g'] ?? 0).toDouble(),
        count: (json['count'] ?? 0) as int,
      );
}

class LoggedFoodItem {
  final String foodName;
  final double calories;
  final double protein;
  final double carbs;
  final double fat;
  final double fiber;
  final double weightG;

  const LoggedFoodItem({
    required this.foodName,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.fiber,
    required this.weightG,
  });

  String get displayName => foodName
      .split(' ')
      .map((w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}')
      .join(' ');

  factory LoggedFoodItem.fromFoodItem(FoodItem item) => LoggedFoodItem(
        foodName: item.foodName,
        calories: item.nutrition.calories,
        protein: item.nutrition.protein,
        carbs: item.nutrition.carbs,
        fat: item.nutrition.fat,
        fiber: item.nutrition.fiber,
        weightG: item.weightG,
      );

  Map<String, dynamic> toJson() => {
        'food_name': foodName,
        'calories': calories,
        'protein': protein,
        'carbs': carbs,
        'fat': fat,
        'fiber': fiber,
        'weight_g': weightG,
      };

  factory LoggedFoodItem.fromJson(Map<String, dynamic> json) => LoggedFoodItem(
        foodName: json['food_name'] as String? ?? '',
        calories: (json['calories'] ?? 0).toDouble(),
        protein: (json['protein'] ?? 0).toDouble(),
        carbs: (json['carbs'] ?? 0).toDouble(),
        fat: (json['fat'] ?? 0).toDouble(),
        fiber: (json['fiber'] ?? 0).toDouble(),
        weightG: (json['weight_g'] ?? 0).toDouble(),
      );
}
