import 'package:flutter/material.dart';

enum Gender { male, female, other }

enum FitnessGoal { weightLoss, muscleGain, generalFitness }

enum ExperienceLevel { beginner, intermediate, pro }

enum BodyFocusArea { chest, arms, back, stomach, legs }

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

/// Shared onboarding and dashboard state for the Joggie User App.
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
  BodyFocusArea _focusArea = BodyFocusArea.chest;
  int _consumedCalories = 1480;

  String get name => _name;
  String get email => _email;
  Gender get gender => _gender;
  int get age => _age;
  int get heightCm => _heightCm;
  int get weightKg => _weightKg;
  FitnessGoal get goal => _goal;
  ExperienceLevel get experience => _experience;
  int get workoutDays => _workoutDays;
  BodyFocusArea get focusArea => _focusArea;
  int get consumedCalories => _consumedCalories;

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
    notifyListeners();
  }

  void setFocusArea(BodyFocusArea value) {
    if (_focusArea == value) return;
    _focusArea = value;
    notifyListeners();
  }

  void addQuickCalories(int kcal) {
    _consumedCalories = (_consumedCalories + kcal).clamp(0, 6000);
    notifyListeners();
  }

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

  double get activityMultiplier {
    switch (_workoutDays) {
      case 3:
        return 1.375;
      case 4:
        return 1.55;
      case 5:
        return 1.625;
      case 6:
      default:
        return 1.725;
    }
  }

  /// Daily TDEE adjusted for selected fitness goal.
  int get dailyCalorieGoal {
    final tdee = bmr * activityMultiplier;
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
      (dailyCalorieGoal - _consumedCalories).clamp(0, dailyCalorieGoal);

  double get calorieProgress =>
      dailyCalorieGoal == 0 ? 0 : (_consumedCalories / dailyCalorieGoal).clamp(0.0, 1.0);

  double get bmi {
    final heightM = _heightCm / 100.0;
    return _weightKg / (heightM * heightM);
  }

  int get targetProteinGrams => (_weightKg * 1.8).round();
  int get targetFatGrams => ((dailyCalorieGoal * 0.25) / 9).round();
  int get targetCarbsGrams =>
      ((dailyCalorieGoal - (targetProteinGrams * 4) - (targetFatGrams * 9)) / 4)
          .round()
          .clamp(60, 500);

  int get consumedProteinGrams =>
      (targetProteinGrams * calorieProgress).round();
  int get consumedCarbsGrams =>
      (targetCarbsGrams * calorieProgress).round();
  int get consumedFatGrams =>
      (targetFatGrams * calorieProgress).round();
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
