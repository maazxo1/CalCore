class FoodAnalysisResponse {
  final bool success;
  final List<FoodItem> foodItems;
  final int count;
  final double totalWeightG;
  final double totalCalories;
  final String message;

  const FoodAnalysisResponse({
    required this.success,
    required this.foodItems,
    required this.count,
    required this.totalWeightG,
    required this.totalCalories,
    required this.message,
  });

  factory FoodAnalysisResponse.fromJson(Map<String, dynamic> json) {
    return FoodAnalysisResponse(
      success: json['success'] ?? false,
      foodItems: (json['food_items'] as List? ?? [])
          .map((e) => FoodItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      count: json['count'] ?? 0,
      totalWeightG: (json['total_weight_g'] ?? 0).toDouble(),
      totalCalories: (json['total_calories'] ?? 0).toDouble(),
      message: json['message'] ?? '',
    );
  }

  factory FoodAnalysisResponse.empty() => const FoodAnalysisResponse(
        success: false,
        foodItems: [],
        count: 0,
        totalWeightG: 0,
        totalCalories: 0,
        message: '',
      );
}

class FoodItem {
  final String foodName;

  /// Classification confidence (0–1): how sure the model is about the food label.
  final double confidence;

  final double weightG;

  /// Number of merged detections (e.g. 2 slices of pizza counted as one item).
  final int itemCount;

  /// Bounding box [x1, y1, x2, y2] in pixel coordinates.
  final List<int> bbox;

  final Nutrition nutrition;

  const FoodItem({
    required this.foodName,
    required this.confidence,
    required this.weightG,
    required this.itemCount,
    required this.bbox,
    required this.nutrition,
  });

  /// Title-cased display name ("chicken wings" → "Chicken Wings").
  String get displayName => foodName
      .split(' ')
      .map((w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}')
      .join(' ');

  /// Human-readable label for the classification confidence.
  String get confidenceLabel {
    if (confidence >= 0.75) return 'High';
    if (confidence >= 0.55) return 'Medium';
    return 'Low';
  }

  factory FoodItem.fromJson(Map<String, dynamic> json) {
    return FoodItem(
      foodName: json['food_name'] as String? ?? '',
      confidence: (json['confidence'] ?? 0).toDouble(),
      weightG: (json['weight_g'] ?? 0).toDouble(),
      itemCount: (json['item_count'] ?? 1) as int,
      bbox: (json['bbox'] as List? ?? [])
          .map((e) => (e as num).toInt())
          .toList(),
      nutrition: Nutrition.fromJson(
        json['nutrition'] as Map<String, dynamic>? ?? {},
      ),
    );
  }
}

class Nutrition {
  final double calories;
  final double protein;
  final double carbs;
  final double fat;
  final double fiber;

  const Nutrition({
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.fiber,
  });

  double get totalMacroCalories => protein * 4 + carbs * 4 + fat * 9;
  double get proteinPct =>
      totalMacroCalories > 0 ? (protein * 4) / totalMacroCalories : 0;
  double get carbsPct =>
      totalMacroCalories > 0 ? (carbs * 4) / totalMacroCalories : 0;
  double get fatPct =>
      totalMacroCalories > 0 ? (fat * 9) / totalMacroCalories : 0;

  Nutrition operator +(Nutrition other) => Nutrition(
        calories: calories + other.calories,
        protein: protein + other.protein,
        carbs: carbs + other.carbs,
        fat: fat + other.fat,
        fiber: fiber + other.fiber,
      );

  factory Nutrition.fromJson(Map<String, dynamic> json) {
    return Nutrition(
      calories: (json['calories'] ?? 0).toDouble(),
      protein: (json['protein_g'] ?? 0).toDouble(),
      carbs: (json['carbs_g'] ?? 0).toDouble(),
      fat: (json['fat_g'] ?? 0).toDouble(),
      fiber: (json['fiber_g'] ?? 0).toDouble(),
    );
  }
}
