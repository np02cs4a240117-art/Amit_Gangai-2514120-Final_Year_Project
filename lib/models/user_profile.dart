import 'package:flutter/material.dart';
import 'nutrition_models.dart';
import 'store_models.dart';

enum Gender { male, female, other }

enum FitnessGoal { weightLoss, muscleGain, generalFitness }

enum ExperienceLevel { beginner, intermediate, pro }

enum BodyFocusArea { chest, arms, back, stomach, legs }

enum ActivityLevel { sedentary, light, moderate, active, athlete }

extension GenderLabel on Gender {
  String get label {
    switch (this) {
      case Gender.male:
        return 'Male';
      case Gender.female:
        return 'Female';
      case Gender.other:
        return 'Other';
    }
  }

  IconData get icon {
    switch (this) {
      case Gender.male:
        return Icons.male_rounded;
      case Gender.female:
        return Icons.female_rounded;
      case Gender.other:
        return Icons.transgender_rounded;
    }
  }
}

extension FitnessGoalInfo on FitnessGoal {
  String get title {
    switch (this) {
      case FitnessGoal.weightLoss:
        return 'Weight Loss';
      case FitnessGoal.muscleGain:
        return 'Muscle Gain';
      case FitnessGoal.generalFitness:
        return 'General Fitness';
    }
  }

  String get subtitle {
    switch (this) {
      case FitnessGoal.weightLoss:
        return 'Burn fat & get lean';
      case FitnessGoal.muscleGain:
        return 'Build strength and size';
      case FitnessGoal.generalFitness:
        return 'Stay active and healthy';
    }
  }

  IconData get icon {
    switch (this) {
      case FitnessGoal.weightLoss:
        return Icons.local_fire_department_rounded;
      case FitnessGoal.muscleGain:
        return Icons.fitness_center_rounded;
      case FitnessGoal.generalFitness:
        return Icons.directions_run_rounded;
    }
  }

  String get calorieDeltaLabel {
    switch (this) {
      case FitnessGoal.weightLoss:
        return '-450 kcal Deficit';
      case FitnessGoal.muscleGain:
        return '+250 kcal Surplus';
      case FitnessGoal.generalFitness:
        return 'Maintenance';
    }
  }
}

extension ExperienceLevelLabel on ExperienceLevel {
  String get label {
    switch (this) {
      case ExperienceLevel.beginner:
        return 'Beginner';
      case ExperienceLevel.intermediate:
        return 'Intermediate';
      case ExperienceLevel.pro:
        return 'Pro';
    }
  }
}

extension ActivityLevelInfo on ActivityLevel {
  String get label {
    switch (this) {
      case ActivityLevel.sedentary:
        return 'Sedentary';
      case ActivityLevel.light:
        return 'Light';
      case ActivityLevel.moderate:
        return 'Moderate';
      case ActivityLevel.active:
        return 'Active';
      case ActivityLevel.athlete:
        return 'Athlete';
    }
  }

  String get description {
    switch (this) {
      case ActivityLevel.sedentary:
        return 'Little or no exercise';
      case ActivityLevel.light:
        return '1–3 workouts per week';
      case ActivityLevel.moderate:
        return '3–5 workouts per week';
      case ActivityLevel.active:
        return '5–6 hard workouts/wk';
      case ActivityLevel.athlete:
        return 'Daily intense training';
    }
  }

  double get multiplier {
    switch (this) {
      case ActivityLevel.sedentary:
        return 1.2;
      case ActivityLevel.light:
        return 1.375;
      case ActivityLevel.moderate:
        return 1.55;
      case ActivityLevel.active:
        return 1.625;
      case ActivityLevel.athlete:
        return 1.725;
    }
  }
}

extension BodyFocusAreaInfo on BodyFocusArea {
  String get label {
    switch (this) {
      case BodyFocusArea.chest:
        return 'Chest';
      case BodyFocusArea.arms:
        return 'Arms';
      case BodyFocusArea.back:
        return 'Back';
      case BodyFocusArea.stomach:
        return 'Stomach';
      case BodyFocusArea.legs:
        return 'Legs';
    }
  }

  String get featuredWorkoutTitle {
    switch (this) {
      case BodyFocusArea.chest:
        return 'UPPER BODY POWER';
      case BodyFocusArea.arms:
        return 'ARMS & BICEP BLAST';
      case BodyFocusArea.back:
        return 'BACK & POSTURE BUILDER';
      case BodyFocusArea.stomach:
        return 'CORE & ABS SCULPT';
      case BodyFocusArea.legs:
        return 'LOWER BODY STRENGTH';
    }
  }

  String get workoutMeta {
    switch (this) {
      case BodyFocusArea.chest:
        return '45 mins • 6 exercises • 320 kcal';
      case BodyFocusArea.arms:
        return '35 mins • 5 exercises • 240 kcal';
      case BodyFocusArea.back:
        return '40 mins • 6 exercises • 290 kcal';
      case BodyFocusArea.stomach:
        return '25 mins • 5 exercises • 190 kcal';
      case BodyFocusArea.legs:
        return '50 mins • 7 exercises • 380 kcal';
    }
  }
}

/// Shared onboarding, nutrition, and store state for the Joggie User App.
class UserProfileState extends ChangeNotifier {
  String _name = 'AMIT';
  String _email = 'amit@example.com';
  Gender _gender = Gender.male;
  int _age = 23;
  int _heightCm = 171;
  int _weightKg = 82;
  FitnessGoal _goal = FitnessGoal.muscleGain;
  ExperienceLevel _experience = ExperienceLevel.intermediate;
  int _workoutDays = 4;
  ActivityLevel _activityLevel = ActivityLevel.moderate;
  BodyFocusArea _focusArea = BodyFocusArea.chest;

  final List<LoggedMealEntry> _loggedMeals = [
    LoggedMealEntry(
      id: 'sample-breakfast',
      mealType: MealType.breakfast,
      rawInput: '2 boiled eggs and 1 bowl oats',
      loggedAt: DateTime(2026, 12, 16, 8, 15),
      items: const [
        ParsedFoodItem(
          name: 'Boiled Egg',
          quantity: 2,
          unit: 'pc',
          calories: 156,
          protein: 12.6,
          carbs: 1.2,
          fat: 10.6,
        ),
        ParsedFoodItem(
          name: 'Rolled Oats Bowl',
          quantity: 1,
          unit: 'bowl',
          calories: 245,
          protein: 9.0,
          carbs: 42.0,
          fat: 4.5,
        ),
      ],
    ),
    LoggedMealEntry(
      id: 'sample-lunch',
      mealType: MealType.lunch,
      rawInput: '1 plate daal bhat tarkari',
      loggedAt: DateTime(2026, 12, 16, 13, 0),
      items: const [
        ParsedFoodItem(
          name: 'Daal Bhat Tarkari',
          quantity: 1,
          unit: 'plate',
          calories: 680,
          protein: 20.0,
          carbs: 112.0,
          fat: 15.0,
          isLocalNepali: true,
        ),
      ],
    ),
    LoggedMealEntry(
      id: 'sample-snack',
      mealType: MealType.snack,
      rawInput: '1 scoop whey protein, 1 glass milk and 1 banana',
      loggedAt: DateTime(2026, 12, 16, 16, 30),
      items: const [
        ParsedFoodItem(
          name: 'Whey Protein Shake',
          quantity: 1,
          unit: 'scoop',
          calories: 130,
          protein: 24.0,
          carbs: 3.5,
          fat: 2.0,
        ),
        ParsedFoodItem(
          name: 'Whole Milk',
          quantity: 1,
          unit: 'glass',
          calories: 150,
          protein: 8.0,
          carbs: 12.0,
          fat: 8.0,
        ),
        ParsedFoodItem(
          name: 'Banana',
          quantity: 1,
          unit: 'pc',
          calories: 105,
          protein: 1.3,
          carbs: 27.0,
          fat: 0.4,
        ),
      ],
    ),
  ];

  final List<CartItem> _cartItems = [
    CartItem(
      product: GymStoreCatalog.products[6], // Matte Black Cyclone Shaker
      selectedVariant: GymStoreCatalog.products[6].variants.first,
      quantity: 1,
    ),
  ];

  final Set<String> _favoriteProductIds = {'whey-isolate'};
  final List<StoreOrder> _orders = [];

  String get name => _name;
  String get email => _email;
  Gender get gender => _gender;
  int get age => _age;
  int get heightCm => _heightCm;
  int get weightKg => _weightKg;
  FitnessGoal get goal => _goal;
  ExperienceLevel get experience => _experience;
  int get workoutDays => _workoutDays;
  ActivityLevel get activityLevel => _activityLevel;
  BodyFocusArea get focusArea => _focusArea;

  List<LoggedMealEntry> get loggedMeals => List.unmodifiable(_loggedMeals);
  List<CartItem> get cartItems => List.unmodifiable(_cartItems);
  Set<String> get favoriteProductIds => Set.unmodifiable(_favoriteProductIds);
  List<StoreOrder> get orders => List.unmodifiable(_orders);

  int get consumedCalories =>
      _loggedMeals.fold(0, (sum, entry) => sum + entry.totalCalories);

  double get consumedProteinExact =>
      _loggedMeals.fold(0.0, (sum, entry) => sum + entry.totalProtein);
  double get consumedCarbsExact =>
      _loggedMeals.fold(0.0, (sum, entry) => sum + entry.totalCarbs);
  double get consumedFatExact =>
      _loggedMeals.fold(0.0, (sum, entry) => sum + entry.totalFat);

  int get cartItemCount =>
      _cartItems.fold(0, (sum, item) => sum + item.quantity);

  int get cartSubtotalNpr =>
      _cartItems.fold(0, (sum, item) => sum + item.lineTotalNpr);

  void updateAuth({required String email, String? name}) {
    final trimmedEmail = email.trim();
    if (trimmedEmail.isNotEmpty) {
      _email = trimmedEmail;
      if (name == null || name.trim().isEmpty) {
        final prefix = trimmedEmail.split('@').first;
        if (prefix.isNotEmpty) {
          _name = prefix.toUpperCase();
        }
      }
    }
    if (name != null && name.trim().isNotEmpty) {
      _name = name.trim().toUpperCase();
    }
    notifyListeners();
  }

  void setGender(Gender value) {
    if (_gender == value) return;
    _gender = value;
    notifyListeners();
  }

  void setAge(int value) {
    final clamped = value.clamp(14, 80);
    if (_age == clamped) return;
    _age = clamped;
    notifyListeners();
  }

  void setHeightCm(int value) {
    final clamped = value.clamp(130, 220);
    if (_heightCm == clamped) return;
    _heightCm = clamped;
    notifyListeners();
  }

  void setWeightKg(int value) {
    final clamped = value.clamp(35, 160);
    if (_weightKg == clamped) return;
    _weightKg = clamped;
    notifyListeners();
  }

  void setGoal(FitnessGoal value) {
    if (_goal == value) return;
    _goal = value;
    notifyListeners();
  }

  void setExperience(ExperienceLevel value) {
    if (_experience == value) return;
    _experience = value;
    notifyListeners();
  }

  void setWorkoutDays(int value) {
    if (_workoutDays == value) return;
    _workoutDays = value;
    switch (value) {
      case 3:
        _activityLevel = ActivityLevel.light;
      case 4:
        _activityLevel = ActivityLevel.moderate;
      case 5:
        _activityLevel = ActivityLevel.active;
      case 6:
      default:
        _activityLevel = ActivityLevel.athlete;
    }
    notifyListeners();
  }

  void setActivityLevel(ActivityLevel level) {
    if (_activityLevel == level) return;
    _activityLevel = level;
    switch (level) {
      case ActivityLevel.sedentary:
      case ActivityLevel.light:
        _workoutDays = 3;
      case ActivityLevel.moderate:
        _workoutDays = 4;
      case ActivityLevel.active:
        _workoutDays = 5;
      case ActivityLevel.athlete:
        _workoutDays = 6;
    }
    notifyListeners();
  }

  void setFocusArea(BodyFocusArea value) {
    if (_focusArea == value) return;
    _focusArea = value;
    notifyListeners();
  }

  /// Adds a full parsed meal entry to today's food log.
  void logMeal({
    required MealType mealType,
    required String rawInput,
    required List<ParsedFoodItem> items,
  }) {
    if (items.isEmpty) return;
    _loggedMeals.insert(
      0,
      LoggedMealEntry(
        id: 'meal-${DateTime.now().microsecondsSinceEpoch}',
        mealType: mealType,
        rawInput: rawInput,
        items: List<ParsedFoodItem>.from(items),
        loggedAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void removeMeal(String mealId) {
    _loggedMeals.removeWhere((entry) => entry.id == mealId);
    notifyListeners();
  }

  /// Quick log helper used by the Home Dashboard "+" sheet.
  void addQuickMeal({
    required String title,
    required int kcal,
    double protein = 18,
    double carbs = 45,
    double fat = 12,
    bool isLocalNepali = true,
  }) {
    logMeal(
      mealType: MealType.snack,
      rawInput: title,
      items: [
        ParsedFoodItem(
          name: title,
          quantity: 1,
          unit: 'serving',
          calories: kcal,
          protein: protein,
          carbs: carbs,
          fat: fat,
          isLocalNepali: isLocalNepali,
        ),
      ],
    );
  }

  void addQuickCalories(int kcal) {
    addQuickMeal(title: 'Quick Meal Entry', kcal: kcal);
  }

  // --- Gym Store Cart & Favorites ---

  void toggleFavorite(String productId) {
    if (_favoriteProductIds.contains(productId)) {
      _favoriteProductIds.remove(productId);
    } else {
      _favoriteProductIds.add(productId);
    }
    notifyListeners();
  }

  bool isFavorite(String productId) => _favoriteProductIds.contains(productId);

  void addToCart(
    GymProduct product, {
    String? variant,
    int quantity = 1,
  }) {
    final chosenVariant = variant ?? product.variants.first;
    final index = _cartItems.indexWhere(
      (item) =>
          item.product.id == product.id &&
          item.selectedVariant == chosenVariant,
    );

    if (index >= 0) {
      final existing = _cartItems[index];
      _cartItems[index] = existing.copyWith(
        quantity: (existing.quantity + quantity).clamp(1, product.stock),
      );
    } else {
      _cartItems.add(
        CartItem(
          product: product,
          selectedVariant: chosenVariant,
          quantity: quantity.clamp(1, product.stock),
        ),
      );
    }
    notifyListeners();
  }

  void updateCartQuantity(String productId, String variant, int newQuantity) {
    final index = _cartItems.indexWhere(
      (item) => item.product.id == productId && item.selectedVariant == variant,
    );
    if (index < 0) return;

    if (newQuantity <= 0) {
      _cartItems.removeAt(index);
    } else {
      final maxStock = _cartItems[index].product.stock;
      _cartItems[index] = _cartItems[index].copyWith(
        quantity: newQuantity.clamp(1, maxStock),
      );
    }
    notifyListeners();
  }

  void removeFromCart(String productId, String variant) {
    _cartItems.removeWhere(
      (item) => item.product.id == productId && item.selectedVariant == variant,
    );
    notifyListeners();
  }

  StoreOrder placeOrder({int discountNpr = 0, int deliveryFeeNpr = 0}) {
    final total =
        (cartSubtotalNpr - discountNpr + deliveryFeeNpr).clamp(0, 999999);
    final order = StoreOrder(
      id: 'JOG-${1042 + _orders.length}',
      itemCount: cartItemCount,
      totalNpr: total,
      statusStep: 0,
      placedAt: DateTime.now(),
    );
    _orders.insert(0, order);
    _cartItems.clear();
    notifyListeners();
    return order;
  }

  // --- Diet Calculations (Mifflin-St Jeor BMR & TDEE) ---

  /// Mifflin-St Jeor BMR calculation.
  double get bmr {
    final base = (10 * _weightKg) + (6.25 * _heightCm) - (5 * _age);
    switch (_gender) {
      case Gender.male:
        return base + 5;
      case Gender.female:
        return base - 161;
      case Gender.other:
        return base - 78;
    }
  }

  double get activityMultiplier => _activityLevel.multiplier;

  /// Total Daily Energy Expenditure before goal adjustment.
  double get tdee => bmr * activityMultiplier;

  /// Daily TDEE adjusted for selected fitness goal.
  int get dailyCalorieGoal {
    switch (_goal) {
      case FitnessGoal.weightLoss:
        return (tdee - 450).round();
      case FitnessGoal.muscleGain:
        return (tdee + 250).round();
      case FitnessGoal.generalFitness:
        return tdee.round();
    }
  }

  int get remainingCalories =>
      (dailyCalorieGoal - consumedCalories).clamp(0, dailyCalorieGoal);

  double get calorieProgress => dailyCalorieGoal == 0
      ? 0
      : (consumedCalories / dailyCalorieGoal).clamp(0.0, 1.0);

  double get bmi {
    final heightM = _heightCm / 100.0;
    return _weightKg / (heightM * heightM);
  }

  String get bmiCategory {
    final value = bmi;
    if (value < 18.5) return 'Underweight';
    if (value < 25.0) return 'Healthy';
    if (value < 30.0) return 'Overweight';
    return 'Obese';
  }

  double get waterTargetLiters =>
      double.parse((_weightKg * 0.035).toStringAsFixed(1));

  int get targetProteinGrams => (_weightKg * 1.8).round();
  int get targetFatGrams => ((dailyCalorieGoal * 0.25) / 9).round();
  int get targetCarbsGrams =>
      ((dailyCalorieGoal - (targetProteinGrams * 4) - (targetFatGrams * 9)) / 4)
          .round()
          .clamp(60, 500);

  int get consumedProteinGrams => consumedProteinExact.round();
  int get consumedCarbsGrams => consumedCarbsExact.round();
  int get consumedFatGrams => consumedFatExact.round();
}

/// Provides [UserProfileState] across the widget tree without external packages.
class JoggieStateScope extends InheritedNotifier<UserProfileState> {
  const JoggieStateScope({
    super.key,
    required UserProfileState state,
    required super.child,
  }) : super(notifier: state);

  static UserProfileState of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<JoggieStateScope>();
    assert(scope != null, 'No JoggieStateScope found in widget tree');
    return scope!.notifier!;
  }
}
