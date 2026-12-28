import 'package:flutter/material.dart';

/// Meal category used when logging food items during the day.
enum MealType { breakfast, lunch, snack, dinner }

extension MealTypeInfo on MealType {
  String get label {
    switch (this) {
      case MealType.breakfast:
        return 'Breakfast';
      case MealType.lunch:
        return 'Lunch';
      case MealType.snack:
        return 'Snack';
      case MealType.dinner:
        return 'Dinner';
    }
  }

  IconData get icon {
    switch (this) {
      case MealType.breakfast:
        return Icons.wb_sunny_outlined;
      case MealType.lunch:
        return Icons.lunch_dining_rounded;
      case MealType.snack:
        return Icons.local_cafe_outlined;
      case MealType.dinner:
        return Icons.nights_stay_outlined;
    }
  }
}

/// A food item in the local nutrition database (includes Nepalese & gym staples).
class FoodNutritionItem {
  const FoodNutritionItem({
    required this.id,
    required this.name,
    required this.defaultUnit,
    required this.caloriesPerUnit,
    required this.proteinPerUnit,
    required this.carbsPerUnit,
    required this.fatPerUnit,
    required this.keywords,
    this.isLocalNepali = false,
  });

  final String id;
  final String name;
  final String defaultUnit;
  final int caloriesPerUnit;
  final double proteinPerUnit;
  final double carbsPerUnit;
  final double fatPerUnit;
  final List<String> keywords;
  final bool isLocalNepali;
}

/// One parsed or manually added food portion inside a meal entry.
class ParsedFoodItem {
  const ParsedFoodItem({
    required this.name,
    required this.quantity,
    required this.unit,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    this.isLocalNepali = false,
  });

  final String name;
  final double quantity;
  final String unit;
  final int calories;
  final double protein;
  final double carbs;
  final double fat;
  final bool isLocalNepali;

  /// Returns a copy with an updated quantity, scaling calories and macros evenly.
  ParsedFoodItem scaleToQuantity(double newQuantity) {
    final safeOld = quantity <= 0 ? 1.0 : quantity;
    final ratio = newQuantity / safeOld;
    return ParsedFoodItem(
      name: name,
      quantity: newQuantity,
      unit: unit,
      calories: (calories * ratio).round(),
      protein: double.parse((protein * ratio).toStringAsFixed(1)),
      carbs: double.parse((carbs * ratio).toStringAsFixed(1)),
      fat: double.parse((fat * ratio).toStringAsFixed(1)),
      isLocalNepali: isLocalNepali,
    );
  }

  String get quantityText {
    final qty = quantity == quantity.roundToDouble()
        ? quantity.toInt().toString()
        : quantity.toStringAsFixed(1);
    return '$qty $unit';
  }
}

/// A saved meal entry shown in today's food diary.
class LoggedMealEntry {
  const LoggedMealEntry({
    required this.id,
    required this.mealType,
    required this.rawInput,
    required this.items,
    required this.loggedAt,
  });

  final String id;
  final MealType mealType;
  final String rawInput;
  final List<ParsedFoodItem> items;
  final DateTime loggedAt;

  int get totalCalories => items.fold(0, (sum, item) => sum + item.calories);
  double get totalProtein => items.fold(0.0, (sum, item) => sum + item.protein);
  double get totalCarbs => items.fold(0.0, (sum, item) => sum + item.carbs);
  double get totalFat => items.fold(0.0, (sum, item) => sum + item.fat);
}

/// Local sample nutrition table and beginner-friendly sentence food parser.
class LocalFoodParser {
  const LocalFoodParser._();

  static const List<FoodNutritionItem> foodDatabase = [
    FoodNutritionItem(
      id: 'daal_bhat_tarkari',
      name: 'Daal Bhat Tarkari',
      defaultUnit: 'plate',
      caloriesPerUnit: 680,
      proteinPerUnit: 20,
      carbsPerUnit: 112,
      fatPerUnit: 15,
      keywords: ['daal bhat tarkari', 'dal bhat tarkari', 'daal bhat', 'dal bhat'],
      isLocalNepali: true,
    ),
    FoodNutritionItem(
      id: 'bhat',
      name: 'Steamed Rice (Bhat)',
      defaultUnit: 'plate',
      caloriesPerUnit: 280,
      proteinPerUnit: 5.5,
      carbsPerUnit: 61,
      fatPerUnit: 0.8,
      keywords: ['bhat', 'rice', 'chamal'],
      isLocalNepali: true,
    ),
    FoodNutritionItem(
      id: 'daal',
      name: 'Lentil Soup (Daal)',
      defaultUnit: 'bowl',
      caloriesPerUnit: 185,
      proteinPerUnit: 11,
      carbsPerUnit: 26,
      fatPerUnit: 4,
      keywords: ['daal', 'dal', 'lentil', 'lentils'],
      isLocalNepali: true,
    ),
    FoodNutritionItem(
      id: 'tarkari',
      name: 'Mixed Veg Tarkari',
      defaultUnit: 'bowl',
      caloriesPerUnit: 165,
      proteinPerUnit: 4.5,
      carbsPerUnit: 19,
      fatPerUnit: 8,
      keywords: ['tarkari', 'curry', 'sabji', 'veg curry'],
      isLocalNepali: true,
    ),
    FoodNutritionItem(
      id: 'momo',
      name: 'Chicken Momo (Steamed)',
      defaultUnit: 'pc',
      caloriesPerUnit: 52,
      proteinPerUnit: 3.1,
      carbsPerUnit: 5.4,
      fatPerUnit: 1.9,
      keywords: ['momo', 'momos', 'dumpling', 'dumplings'],
      isLocalNepali: true,
    ),
    FoodNutritionItem(
      id: 'chiya',
      name: 'Nepali Milk Tea (Chiya)',
      defaultUnit: 'cup',
      caloriesPerUnit: 95,
      proteinPerUnit: 2.5,
      carbsPerUnit: 14,
      fatPerUnit: 3.2,
      keywords: ['chiya', 'chai', 'milk tea', 'tea'],
      isLocalNepali: true,
    ),
    FoodNutritionItem(
      id: 'roti',
      name: 'Whole Wheat Roti',
      defaultUnit: 'pc',
      caloriesPerUnit: 110,
      proteinPerUnit: 3.5,
      carbsPerUnit: 20,
      fatPerUnit: 1.8,
      keywords: ['roti', 'chapati', 'chapatti', 'flatbread'],
      isLocalNepali: true,
    ),
    FoodNutritionItem(
      id: 'sel_roti',
      name: 'Sel Roti',
      defaultUnit: 'pc',
      caloriesPerUnit: 210,
      proteinPerUnit: 3,
      carbsPerUnit: 31,
      fatPerUnit: 8.5,
      keywords: ['sel roti', 'selroti'],
      isLocalNepali: true,
    ),
    FoodNutritionItem(
      id: 'chowmein',
      name: 'Veg/Chicken Chowmein',
      defaultUnit: 'plate',
      caloriesPerUnit: 460,
      proteinPerUnit: 17,
      carbsPerUnit: 62,
      fatPerUnit: 16,
      keywords: ['chowmein', 'noodles', 'chow mein'],
      isLocalNepali: true,
    ),
    FoodNutritionItem(
      id: 'samosa',
      name: 'Aloo Samosa',
      defaultUnit: 'pc',
      caloriesPerUnit: 220,
      proteinPerUnit: 4,
      carbsPerUnit: 26,
      fatPerUnit: 11,
      keywords: ['samosa', 'samosas'],
      isLocalNepali: true,
    ),
    FoodNutritionItem(
      id: 'masu',
      name: 'Chicken Curry (Masu)',
      defaultUnit: 'bowl',
      caloriesPerUnit: 290,
      proteinPerUnit: 26,
      carbsPerUnit: 7,
      fatPerUnit: 17,
      keywords: ['masu', 'chicken curry', 'kukhura'],
      isLocalNepali: true,
    ),
    FoodNutritionItem(
      id: 'egg',
      name: 'Boiled Egg',
      defaultUnit: 'pc',
      caloriesPerUnit: 78,
      proteinPerUnit: 6.3,
      carbsPerUnit: 0.6,
      fatPerUnit: 5.3,
      keywords: ['boiled egg', 'boiled eggs', 'egg', 'eggs', 'anda'],
    ),
    FoodNutritionItem(
      id: 'oats',
      name: 'Rolled Oats Bowl',
      defaultUnit: 'bowl',
      caloriesPerUnit: 245,
      proteinPerUnit: 9,
      carbsPerUnit: 42,
      fatPerUnit: 4.5,
      keywords: ['oats', 'oatmeal', 'porridge'],
    ),
    FoodNutritionItem(
      id: 'chicken_breast',
      name: 'Grilled Chicken Breast',
      defaultUnit: 'serving',
      caloriesPerUnit: 220,
      proteinPerUnit: 40,
      carbsPerUnit: 0,
      fatPerUnit: 5,
      keywords: ['chicken breast', 'grilled chicken', 'chicken'],
    ),
    FoodNutritionItem(
      id: 'whey',
      name: 'Whey Protein Shake',
      defaultUnit: 'scoop',
      caloriesPerUnit: 130,
      proteinPerUnit: 24,
      carbsPerUnit: 3.5,
      fatPerUnit: 2,
      keywords: ['whey protein', 'protein shake', 'whey', 'protein'],
    ),
    FoodNutritionItem(
      id: 'banana',
      name: 'Banana',
      defaultUnit: 'pc',
      caloriesPerUnit: 105,
      proteinPerUnit: 1.3,
      carbsPerUnit: 27,
      fatPerUnit: 0.4,
      keywords: ['banana', 'bananas', 'kera'],
    ),
    FoodNutritionItem(
      id: 'milk',
      name: 'Whole Milk',
      defaultUnit: 'glass',
      caloriesPerUnit: 150,
      proteinPerUnit: 8,
      carbsPerUnit: 12,
      fatPerUnit: 8,
      keywords: ['milk', 'dudh'],
    ),
    FoodNutritionItem(
      id: 'paneer',
      name: 'Paneer Bhurji / Curry',
      defaultUnit: 'bowl',
      caloriesPerUnit: 310,
      proteinPerUnit: 18,
      carbsPerUnit: 9,
      fatPerUnit: 22,
      keywords: ['paneer', 'cottage cheese'],
    ),
    FoodNutritionItem(
      id: 'bread',
      name: 'Whole Wheat Bread',
      defaultUnit: 'slice',
      caloriesPerUnit: 82,
      proteinPerUnit: 3.6,
      carbsPerUnit: 14,
      fatPerUnit: 1.1,
      keywords: ['bread', 'toast', 'pauroti'],
    ),
    FoodNutritionItem(
      id: 'peanut_butter',
      name: 'Peanut Butter',
      defaultUnit: 'tbsp',
      caloriesPerUnit: 95,
      proteinPerUnit: 4,
      carbsPerUnit: 3.2,
      fatPerUnit: 8,
      keywords: ['peanut butter', 'pb'],
    ),
  ];

  static const Map<String, double> _numberWords = {
    'half': 0.5,
    'a': 1,
    'an': 1,
    'one': 1,
    'two': 2,
    'three': 3,
    'four': 4,
    'five': 5,
    'six': 6,
    'seven': 7,
    'eight': 8,
    'nine': 9,
    'ten': 10,
  };

  static const List<String> _unitWords = [
    'plates',
    'plate',
    'bowls',
    'bowl',
    'pieces',
    'piece',
    'pcs',
    'pc',
    'cups',
    'cup',
    'glasses',
    'glass',
    'scoops',
    'scoop',
    'slices',
    'slice',
    'tbsp',
    'servings',
    'serving',
  ];

  /// Parses a natural-language sentence such as
  /// "I ate 2 plates of bhat and 1 bowl of daal" into nutrition items.
  static List<ParsedFoodItem> parseSentence(String sentence) {
    final cleaned = sentence.trim().toLowerCase();
    if (cleaned.isEmpty) return const [];

    // Split on common conjunctions and punctuation.
    final clauses = cleaned
        .replaceAll('&', ',')
        .replaceAll('+', ',')
        .replaceAll(' and ', ',')
        .replaceAll(' with ', ',')
        .split(',');

    final results = <ParsedFoodItem>[];

    for (final rawClause in clauses) {
      final clause = rawClause.trim();
      if (clause.isEmpty) continue;

      final matchedFood = _findMatchingFood(clause);
      if (matchedFood == null) continue;

      final quantity = _extractQuantity(clause);
      final unit = _extractUnit(clause) ?? matchedFood.defaultUnit;

      results.add(
        ParsedFoodItem(
          name: matchedFood.name,
          quantity: quantity,
          unit: unit,
          calories: (matchedFood.caloriesPerUnit * quantity).round(),
          protein: double.parse(
            (matchedFood.proteinPerUnit * quantity).toStringAsFixed(1),
          ),
          carbs: double.parse(
            (matchedFood.carbsPerUnit * quantity).toStringAsFixed(1),
          ),
          fat: double.parse(
            (matchedFood.fatPerUnit * quantity).toStringAsFixed(1),
          ),
          isLocalNepali: matchedFood.isLocalNepali,
        ),
      );
    }

    return results;
  }

  static FoodNutritionItem? _findMatchingFood(String clause) {
    for (final item in foodDatabase) {
      for (final keyword in item.keywords) {
        final pattern = RegExp(r'\b' + RegExp.escape(keyword) + r'\b');
        if (pattern.hasMatch(clause)) {
          return item;
        }
      }
    }
    return null;
  }

  static double _extractQuantity(String clause) {
    final numberMatch = RegExp(r'(\d+(?:\.\d+)?)').firstMatch(clause);
    if (numberMatch != null) {
      final parsed = double.tryParse(numberMatch.group(1) ?? '');
      if (parsed != null && parsed > 0) {
        return parsed.clamp(0.5, 25.0);
      }
    }

    final words = clause.split(RegExp(r'\s+'));
    for (final word in words) {
      final mapped = _numberWords[word];
      if (mapped != null) return mapped;
    }

    return 1.0;
  }

  static String? _extractUnit(String clause) {
    for (final unit in _unitWords) {
      final pattern = RegExp(r'\b' + RegExp.escape(unit) + r'\b');
      if (pattern.hasMatch(clause)) {
        // Normalize plural units to singular for clean UI display.
        if (unit.endsWith('s') && unit != 'pcs') {
          return unit.substring(0, unit.length - 1);
        }
        return unit == 'pcs' ? 'pc' : unit;
      }
    }
    return null;
  }
}
