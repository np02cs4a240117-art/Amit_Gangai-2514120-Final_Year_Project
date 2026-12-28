import 'package:flutter/material.dart';
import '../models/nutrition_models.dart';
import '../models/user_profile.dart';
import '../theme/joggie_theme.dart';
import '../widgets/joggie_widgets.dart';
import 'diet_calculator_screen.dart';

/// Food Logging screen where users type what they ate in natural language
/// (including Nepalese meals) and see live calories, protein, carbs, and fat.
class FoodLoggingScreen extends StatefulWidget {
  const FoodLoggingScreen({
    super.key,
    this.showBackButton = false,
  });

  final bool showBackButton;

  @override
  State<FoodLoggingScreen> createState() => _FoodLoggingScreenState();
}

class _FoodLoggingScreenState extends State<FoodLoggingScreen> {
  final TextEditingController _mealController = TextEditingController();
  MealType _selectedMealType = MealType.lunch;
  List<ParsedFoodItem> _previewItems = const [];

  static const List<String> _samplePrompts = [
    '2 plates bhat and 1 bowl daal',
    '6 pcs momo and 1 cup chiya',
    '2 boiled eggs and 1 bowl oats',
    '1 scoop whey protein & 1 banana',
    '2 roti and 1 bowl masu',
  ];

  @override
  void dispose() {
    _mealController.dispose();
    super.dispose();
  }

  void _parseInput(String text) {
    setState(() {
      _previewItems = LocalFoodParser.parseSentence(text);
    });
  }

  void _applySamplePrompt(String prompt) {
    _mealController.text = prompt;
    _mealController.selection = TextSelection.fromPosition(
      TextPosition(offset: prompt.length),
    );
    _parseInput(prompt);
  }

  void _updatePreviewQuantity(int index, double delta) {
    final current = _previewItems[index];
    final nextQty = (current.quantity + delta).clamp(0.5, 20.0);
    final updated = List<ParsedFoodItem>.from(_previewItems);
    updated[index] = current.scaleToQuantity(nextQty);
    setState(() {
      _previewItems = updated;
    });
  }

  void _logCurrentMeal(UserProfileState profile) {
    if (_previewItems.isEmpty) return;
    final totalKcal =
        _previewItems.fold(0, (sum, item) => sum + item.calories);

    profile.logMeal(
      mealType: _selectedMealType,
      rawInput: _mealController.text.trim(),
      items: _previewItems,
    );

    _mealController.clear();
    setState(() {
      _previewItems = const [];
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Logged ${_selectedMealType.label} (+$totalKcal kcal) to today\'s diary.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showCustomFoodDialog(UserProfileState profile) {
    final nameController = TextEditingController(
      text: _mealController.text.trim().isEmpty
          ? 'Home Cooked Meal'
          : _mealController.text.trim(),
    );
    final calController = TextEditingController(text: '320');
    final proteinController = TextEditingController(text: '16');
    final carbsController = TextEditingController(text: '40');
    final fatController = TextEditingController(text: '10');

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'ADD CUSTOM FOOD ITEM',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: JoggieColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Enter manual calories and macros if your dish is not in the quick dictionary.',
                style: TextStyle(
                  fontSize: 12.5,
                  color: JoggieColors.textSecondary,
                ),
              ),
              const SizedBox(height: 14),
              _DialogInputField(
                controller: nameController,
                label: 'Food name',
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _DialogInputField(
                      controller: calController,
                      label: 'Calories',
                      isNumber: true,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _DialogInputField(
                      controller: proteinController,
                      label: 'Protein (g)',
                      isNumber: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _DialogInputField(
                      controller: carbsController,
                      label: 'Carbs (g)',
                      isNumber: true,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _DialogInputField(
                      controller: fatController,
                      label: 'Fat (g)',
                      isNumber: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              PrimaryLimeButton(
                label: 'ADD CUSTOM MEAL',
                onPressed: () {
                  final name = nameController.text.trim().isEmpty
                      ? 'Custom Meal'
                      : nameController.text.trim();
                  final kcal = int.tryParse(calController.text.trim()) ?? 300;
                  final p =
                      double.tryParse(proteinController.text.trim()) ?? 15;
                  final c = double.tryParse(carbsController.text.trim()) ?? 35;
                  final f = double.tryParse(fatController.text.trim()) ?? 9;

                  profile.logMeal(
                    mealType: _selectedMealType,
                    rawInput: name,
                    items: [
                      ParsedFoodItem(
                        name: name,
                        quantity: 1,
                        unit: 'serving',
                        calories: kcal.clamp(10, 3000),
                        protein: p.clamp(0, 300),
                        carbs: c.clamp(0, 400),
                        fat: f.clamp(0, 200),
                      ),
                    ],
                  );
                  _mealController.clear();
                  setState(() => _previewItems = const []);
                  Navigator.of(ctx).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatNumber(int value) {
    final s = value.toString();
    if (s.length <= 3) return s;
    return '${s.substring(0, s.length - 3)},${s.substring(s.length - 3)}';
  }

  @override
  Widget build(BuildContext context) {
    final profile = JoggieStateScope.of(context);
    final bottomSpace = widget.showBackButton ? 32.0 : 112.0;

    final previewCalories =
        _previewItems.fold(0, (sum, item) => sum + item.calories);
    final previewProtein =
        _previewItems.fold(0.0, (sum, item) => sum + item.protein);
    final previewCarbs =
        _previewItems.fold(0.0, (sum, item) => sum + item.carbs);
    final previewFat = _previewItems.fold(0.0, (sum, item) => sum + item.fat);

    return Scaffold(
      backgroundColor: JoggieColors.surfaceAlt,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20, 14, 20, bottomSpace),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header Row
                  Row(
                    children: [
                      if (widget.showBackButton) ...[
                        GestureDetector(
                          onTap: () => Navigator.of(context).maybePop(),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(color: JoggieColors.border),
                            ),
                            child: const Icon(
                              Icons.arrow_back_ios_new_rounded,
                              size: 16,
                              color: JoggieColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'FOOD & MACRO LOGGER',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.4,
                                color: JoggieColors.textPrimary,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Type what you ate to calculate calories & macros.',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: JoggieColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const DietCalculatorScreen(),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: JoggieColors.dark,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.tune_rounded,
                                size: 14,
                                color: JoggieColors.lime,
                              ),
                              SizedBox(width: 6),
                              Text(
                                'BMR / GOAL',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.4,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Daily Nutrition Summary Hero Card
                  _DailyNutritionHero(
                    consumedCalories: profile.consumedCalories,
                    goalCalories: profile.dailyCalorieGoal,
                    remainingCalories: profile.remainingCalories,
                    progress: profile.calorieProgress,
                    consumedProtein: profile.consumedProteinGrams,
                    targetProtein: profile.targetProteinGrams,
                    consumedCarbs: profile.consumedCarbsGrams,
                    targetCarbs: profile.targetCarbsGrams,
                    consumedFat: profile.consumedFatGrams,
                    targetFat: profile.targetFatGrams,
                    formatNumber: _formatNumber,
                  ),
                  const SizedBox(height: 18),

                  // Natural Language Input Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: JoggieColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'WHAT DID YOU EAT?',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.8,
                                color: JoggieColors.textPrimary,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: JoggieColors.limeSoft,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: const Text(
                                'NEPALI + GYM FOODS',
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w800,
                                  color: JoggieColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Meal Type Chips
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: MealType.values.map((mealType) {
                              final selected = _selectedMealType == mealType;
                              return Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: GestureDetector(
                                  onTap: () => setState(
                                    () => _selectedMealType = mealType,
                                  ),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 160),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? JoggieColors.dark
                                          : JoggieColors.surface,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          mealType.icon,
                                          size: 14,
                                          color: selected
                                              ? JoggieColors.lime
                                              : JoggieColors.textSecondary,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          mealType.label,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: selected
                                                ? Colors.white
                                                : JoggieColors.textPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Meal Sentence TextField
                        TextField(
                          key: const ValueKey('food-sentence-input'),
                          controller: _mealController,
                          maxLines: 2,
                          minLines: 2,
                          onChanged: _parseInput,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: JoggieColors.textPrimary,
                          ),
                          decoration: InputDecoration(
                            hintText:
                                'e.g. "I ate 2 plates of bhat and 1 bowl of daal"',
                            hintStyle: const TextStyle(
                              fontSize: 13,
                              color: JoggieColors.textMuted,
                              fontWeight: FontWeight.w400,
                            ),
                            filled: true,
                            fillColor: JoggieColors.surface,
                            contentPadding: const EdgeInsets.all(14),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide:
                                  const BorderSide(color: JoggieColors.border),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide:
                                  const BorderSide(color: JoggieColors.border),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: const BorderSide(
                                color: JoggieColors.limePressed,
                                width: 1.6,
                              ),
                            ),
                            suffixIcon: _mealController.text.isNotEmpty
                                ? IconButton(
                                    tooltip: 'Clear',
                                    onPressed: () {
                                      _mealController.clear();
                                      _parseInput('');
                                    },
                                    icon: const Icon(
                                      Icons.close_rounded,
                                      size: 18,
                                    ),
                                  )
                                : null,
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Quick Tap Sample Prompts
                        const Text(
                          'TRY A SAMPLE MEAL:',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.7,
                            color: JoggieColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _samplePrompts.map((prompt) {
                            return GestureDetector(
                              onTap: () => _applySamplePrompt(prompt),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 11,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: JoggieColors.surface,
                                  borderRadius: BorderRadius.circular(999),
                                  border:
                                      Border.all(color: JoggieColors.border),
                                ),
                                child: Text(
                                  prompt,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: JoggieColors.textPrimary,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),

                        // Live Parsed Nutrition Preview
                        if (_previewItems.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: JoggieColors.limeSoft,
                              borderRadius: BorderRadius.circular(18),
                              border:
                                  Border.all(color: JoggieColors.limeMuted),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'DETECTED NUTRITION',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 0.7,
                                        color: JoggieColors.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      '$previewCalories kcal',
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w900,
                                        color: JoggieColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                ..._previewItems.indexed.map((entry) {
                                  final idx = entry.$1;
                                  final item = entry.$2;
                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 8),
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(13),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Flexible(
                                                    child: Text(
                                                      item.name,
                                                      style: const TextStyle(
                                                        fontSize: 13,
                                                        fontWeight:
                                                            FontWeight.w800,
                                                        color: JoggieColors
                                                            .textPrimary,
                                                      ),
                                                    ),
                                                  ),
                                                  if (item.isLocalNepali) ...[
                                                    const SizedBox(width: 6),
                                                    Container(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                        horizontal: 6,
                                                        vertical: 2,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        color: JoggieColors
                                                            .limeSoft,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(6),
                                                      ),
                                                      child: const Text(
                                                        'LOCAL',
                                                        style: TextStyle(
                                                          fontSize: 8.5,
                                                          fontWeight:
                                                              FontWeight.w900,
                                                          color: JoggieColors
                                                              .textPrimary,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ],
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                '${item.calories} kcal • P ${item.protein}g • C ${item.carbs}g • F ${item.fat}g',
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600,
                                                  color: JoggieColors
                                                      .textSecondary,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        _QuantityPill(
                                          label: item.quantityText,
                                          onMinus: () =>
                                              _updatePreviewQuantity(idx, -0.5),
                                          onPlus: () =>
                                              _updatePreviewQuantity(idx, 0.5),
                                        ),
                                      ],
                                    ),
                                  );
                                }),
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  children: [
                                    _MacroBadge(
                                      'Protein',
                                      '${previewProtein.toStringAsFixed(1)}g',
                                      JoggieColors.dark,
                                    ),
                                    _MacroBadge(
                                      'Carbs',
                                      '${previewCarbs.toStringAsFixed(1)}g',
                                      const Color(0xFF5FB81B),
                                    ),
                                    _MacroBadge(
                                      'Fat',
                                      '${previewFat.toStringAsFixed(1)}g',
                                      const Color(0xFFD97706),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                PrimaryLimeButton(
                                  label:
                                      'LOG ${_selectedMealType.label.toUpperCase()} • +$previewCalories KCAL',
                                  height: 48,
                                  onPressed: () => _logCurrentMeal(profile),
                                ),
                              ],
                            ),
                          ),
                        ] else if (_mealController.text.trim().isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: JoggieColors.surface,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                const Expanded(
                                  child: Text(
                                    'Food not recognized yet? Add it manually with your own calories & macros.',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: JoggieColors.textSecondary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                TextButton(
                                  onPressed: () =>
                                      _showCustomFoodDialog(profile),
                                  style: TextButton.styleFrom(
                                    backgroundColor: JoggieColors.lime,
                                    foregroundColor: JoggieColors.textPrimary,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  child: const Text(
                                    'MANUAL ADD',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ] else ...[
                          const SizedBox(height: 12),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: () => _showCustomFoodDialog(profile),
                              icon: const Icon(
                                Icons.add_circle_outline_rounded,
                                size: 16,
                              ),
                              label: const Text('Or add custom food manually'),
                              style: TextButton.styleFrom(
                                foregroundColor: JoggieColors.textSecondary,
                                textStyle: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Today's Food Diary Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "TODAY'S FOOD LOG",
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.8,
                          color: JoggieColors.textPrimary,
                        ),
                      ),
                      Text(
                        '${profile.loggedMeals.length} MEALS LOGGED',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: JoggieColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  if (profile.loggedMeals.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: JoggieColors.border),
                      ),
                      child: const Column(
                        children: [
                          Icon(
                            Icons.restaurant_menu_rounded,
                            size: 32,
                            color: JoggieColors.textMuted,
                          ),
                          SizedBox(height: 8),
                          Text(
                            'No meals logged today yet',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: JoggieColors.textPrimary,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Type what you ate above or tap a sample Nepali meal to start.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: JoggieColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ...profile.loggedMeals.map(
                      (entry) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _LoggedMealCard(
                          entry: entry,
                          onDelete: () => profile.removeMeal(entry.id),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DailyNutritionHero extends StatelessWidget {
  const _DailyNutritionHero({
    required this.consumedCalories,
    required this.goalCalories,
    required this.remainingCalories,
    required this.progress,
    required this.consumedProtein,
    required this.targetProtein,
    required this.consumedCarbs,
    required this.targetCarbs,
    required this.consumedFat,
    required this.targetFat,
    required this.formatNumber,
  });

  final int consumedCalories;
  final int goalCalories;
  final int remainingCalories;
  final double progress;
  final int consumedProtein;
  final int targetProtein;
  final int consumedCarbs;
  final int targetCarbs;
  final int consumedFat;
  final int targetFat;
  final String Function(int) formatNumber;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: JoggieColors.darkCard,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'TODAY\'S NUTRITION INTAKE',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0,
                  color: JoggieColors.lime,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF232730),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${formatNumber(remainingCalories)} kcal left',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: JoggieColors.lime,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                formatNumber(consumedCalories),
                style: const TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.8,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '/ ${formatNumber(goalCalories)} kcal',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFA1A7B3),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: const Color(0xFF2A2E38),
              valueColor:
                  const AlwaysStoppedAnimation<Color>(JoggieColors.lime),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _MacroDarkBar(
                  label: 'Protein',
                  consumed: consumedProtein,
                  target: targetProtein,
                  barColor: JoggieColors.lime,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MacroDarkBar(
                  label: 'Carbs',
                  consumed: consumedCarbs,
                  target: targetCarbs,
                  barColor: Colors.white,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MacroDarkBar(
                  label: 'Fat',
                  consumed: consumedFat,
                  target: targetFat,
                  barColor: const Color(0xFFFBBF24),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MacroDarkBar extends StatelessWidget {
  const _MacroDarkBar({
    required this.label,
    required this.consumed,
    required this.target,
    required this.barColor,
  });

  final String label;
  final int consumed;
  final int target;
  final Color barColor;

  @override
  Widget build(BuildContext context) {
    final ratio = target == 0 ? 0.0 : (consumed / target).clamp(0.0, 1.0);
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF1F2229),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFFA1A7B3),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${consumed}g / ${target}g',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 7),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 4,
              backgroundColor: const Color(0xFF2E333E),
              valueColor: AlwaysStoppedAnimation<Color>(barColor),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuantityPill extends StatelessWidget {
  const _QuantityPill({
    required this.label,
    required this.onMinus,
    required this.onPlus,
  });

  final String label;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: JoggieColors.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: JoggieColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: onMinus,
            child: const Icon(Icons.remove_rounded, size: 15),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 7),
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: JoggieColors.textPrimary,
              ),
            ),
          ),
          GestureDetector(
            onTap: onPlus,
            child: const Icon(Icons.add_rounded, size: 15),
          ),
        ],
      ),
    );
  }
}

class _MacroBadge extends StatelessWidget {
  const _MacroBadge(this.label, this.value, this.dotColor);

  final String label;
  final String value;
  final Color dotColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            '$label: $value',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: JoggieColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _LoggedMealCard extends StatelessWidget {
  const _LoggedMealCard({
    required this.entry,
    required this.onDelete,
  });

  final LoggedMealEntry entry;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: JoggieColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: JoggieColors.limeSoft,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  entry.mealType.icon,
                  size: 18,
                  color: JoggieColors.textPrimary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.mealType.label.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.7,
                        color: Color(0xFF5FB81B),
                      ),
                    ),
                    Text(
                      entry.rawInput,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: JoggieColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: JoggieColors.dark,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${entry.totalCalories} kcal',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: JoggieColors.lime,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                tooltip: 'Delete meal',
                onPressed: onDelete,
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  size: 19,
                  color: JoggieColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: entry.items.map((item) {
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: JoggieColors.surface,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${item.quantityText} ${item.name}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: JoggieColors.textPrimary,
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 10),
          Text(
            'Protein ${entry.totalProtein.toStringAsFixed(1)}g  •  Carbs ${entry.totalCarbs.toStringAsFixed(1)}g  •  Fat ${entry.totalFat.toStringAsFixed(1)}g',
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: JoggieColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _DialogInputField extends StatelessWidget {
  const _DialogInputField({
    required this.controller,
    required this.label,
    this.isNumber = false,
  });

  final TextEditingController controller;
  final String label;
  final bool isNumber;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(
          fontSize: 12.5,
          color: JoggieColors.textSecondary,
        ),
        filled: true,
        fillColor: JoggieColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: JoggieColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: JoggieColors.border),
        ),
      ),
    );
  }
}
