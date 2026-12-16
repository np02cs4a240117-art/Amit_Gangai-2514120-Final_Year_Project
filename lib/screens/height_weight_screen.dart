import 'package:flutter/material.dart';
import '../models/user_profile.dart';
import '../theme/joggie_theme.dart';
import '../widgets/joggie_widgets.dart';
import 'goal_workout_days_screen.dart';
import 'home_dashboard_screen.dart';

/// Frame 04 — Onboarding Step 2/4: Height & Weight vertical wheel pickers.
class HeightWeightScreen extends StatefulWidget {
  const HeightWeightScreen({super.key});

  @override
  State<HeightWeightScreen> createState() => _HeightWeightScreenState();
}

class _HeightWeightScreenState extends State<HeightWeightScreen> {
  static const int _minHeight = 130;
  static const int _maxHeight = 220;
  static const int _minWeight = 35;
  static const int _maxWeight = 160;

  late final FixedExtentScrollController _heightController;
  late final FixedExtentScrollController _weightController;
  bool _controllersInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_controllersInitialized) {
      final profile = JoggieStateScope.of(context);
      _heightController = FixedExtentScrollController(
        initialItem: profile.heightCm - _minHeight,
      );
      _weightController = FixedExtentScrollController(
        initialItem: profile.weightKg - _minWeight,
      );
      _controllersInitialized = true;
    }
  }

  @override
  void dispose() {
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  void _goNext() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const GoalWorkoutDaysScreen()),
    );
  }

  void _skipToDashboard() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const HomeDashboardScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = JoggieStateScope.of(context);

    return Scaffold(
      backgroundColor: JoggieColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              OnboardingProgressHeader(
                currentStep: 2,
                onBack: () => Navigator.of(context).maybePop(),
              ),
              const SizedBox(height: 22),
              Text(
                'ENTER HEIGHT & WEIGHT',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 6),
              Text(
                'We use these measurements to calculate your BMI and daily calorie target.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 22),
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: _RulerWheelColumn(
                        label: 'HEIGHT',
                        unit: 'cm',
                        min: _minHeight,
                        max: _maxHeight,
                        currentValue: profile.heightCm,
                        controller: _heightController,
                        onSelected: profile.setHeightCm,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _RulerWheelColumn(
                        label: 'WEIGHT',
                        unit: 'kg',
                        min: _minWeight,
                        max: _maxWeight,
                        currentValue: profile.weightKg,
                        controller: _weightController,
                        onSelected: profile.setWeightKg,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              OnboardingFooterButtons(
                onSkip: _skipToDashboard,
                onContinue: _goNext,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RulerWheelColumn extends StatelessWidget {
  const _RulerWheelColumn({
    required this.label,
    required this.unit,
    required this.min,
    required this.max,
    required this.currentValue,
    required this.controller,
    required this.onSelected,
  });

  final String label;
  final String unit;
  final int min;
  final int max;
  final int currentValue;
  final FixedExtentScrollController controller;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final count = max - min + 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelSmall),
        const SizedBox(height: 10),
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: JoggieColors.surface,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Center green selection pill
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Container(
                    height: 50,
                    decoration: BoxDecoration(
                      color: JoggieColors.lime,
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                ListWheelScrollView.useDelegate(
                  controller: controller,
                  itemExtent: 50,
                  perspective: 0.002,
                  diameterRatio: 2.2,
                  physics: const FixedExtentScrollPhysics(),
                  onSelectedItemChanged: (index) => onSelected(min + index),
                  childDelegate: ListWheelChildBuilderDelegate(
                    childCount: count,
                    builder: (context, index) {
                      final value = min + index;
                      final selected = value == currentValue;
                      return GestureDetector(
                        onTap: () {
                          controller.animateToItem(
                            index,
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOut,
                          );
                          onSelected(value);
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: selected ? 14 : 10,
                              height: 2,
                              color: selected
                                  ? JoggieColors.textPrimary
                                  : JoggieColors.textMuted.withOpacity(0.55),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              selected ? '$value $unit' : '$value',
                              style: TextStyle(
                                fontSize: selected ? 18 : 15,
                                fontWeight: selected
                                    ? FontWeight.w900
                                    : FontWeight.w600,
                                color: selected
                                    ? JoggieColors.textPrimary
                                    : JoggieColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
