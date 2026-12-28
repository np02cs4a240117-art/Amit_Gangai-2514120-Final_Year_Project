import 'package:flutter/material.dart';
import '../models/user_profile.dart';
import '../theme/joggie_theme.dart';
import '../widgets/joggie_widgets.dart';

/// Diet Calculation screen where users adjust body details and see
/// live BMR, TDEE, BMI, daily calorie goal, and macro targets.
class DietCalculatorScreen extends StatelessWidget {
  const DietCalculatorScreen({
    super.key,
    this.onOpenFoodLogger,
  });

  final VoidCallback? onOpenFoodLogger;

  String _formatNumber(int value) {
    final s = value.toString();
    if (s.length <= 3) return s;
    return '${s.substring(0, s.length - 3)},${s.substring(s.length - 3)}';
  }

  @override
  Widget build(BuildContext context) {
    final profile = JoggieStateScope.of(context);
    final bmrValue = profile.bmr.round();
    final tdeeValue = profile.tdee.round();
    final calorieGoal = profile.dailyCalorieGoal;

    return Scaffold(
      backgroundColor: JoggieColors.surfaceAlt,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ScreenTopBar(
                    title: 'DIET & BMR CALCULATOR',
                    subtitle: 'Enter your body details to calculate daily targets.',
                    onBack: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(height: 18),

                  // Live Hero Results Card (Dark Card + Lime Accents)
                  _LiveCalorieHeroCard(
                    bmrText: '${_formatNumber(bmrValue)} kcal',
                    tdeeText: '${_formatNumber(tdeeValue)} kcal',
                    goalCaloriesText: _formatNumber(calorieGoal),
                    goalDeltaLabel: profile.goal.calorieDeltaLabel,
                    bmiText:
                        '${profile.bmi.toStringAsFixed(1)} • ${profile.bmiCategory}',
                    waterText: '${profile.waterTargetLiters} L/day',
                    proteinGrams: profile.targetProteinGrams,
                    carbsGrams: profile.targetCarbsGrams,
                    fatGrams: profile.targetFatGrams,
                  ),
                  const SizedBox(height: 18),

                  // Step 1: Gender & Body Measurements
                  _SectionCard(
                    title: '1. BODY DETAILS',
                    badge: 'MIFFLIN-ST JEOR',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Gender',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: JoggieColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: Gender.values.map((gender) {
                            final selected = profile.gender == gender;
                            return Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(
                                  right: gender == Gender.other ? 0 : 8,
                                ),
                                child: GestureDetector(
                                  onTap: () => profile.setGender(gender),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 160),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? JoggieColors.limeSoft
                                          : JoggieColors.surface,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: selected
                                            ? JoggieColors.lime
                                            : JoggieColors.border,
                                        width: selected ? 1.8 : 1,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          gender.icon,
                                          size: 18,
                                          color: JoggieColors.textPrimary,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          gender.label,
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: selected
                                                ? FontWeight.w800
                                                : FontWeight.w600,
                                            color: JoggieColors.textPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 18),
                        _MetricSliderRow(
                          keyName: 'diet-age',
                          label: 'Age',
                          value: profile.age,
                          unit: 'yrs',
                          min: 14,
                          max: 80,
                          onChanged: profile.setAge,
                        ),
                        const SizedBox(height: 14),
                        _MetricSliderRow(
                          keyName: 'diet-height',
                          label: 'Height',
                          value: profile.heightCm,
                          unit: 'cm',
                          min: 130,
                          max: 220,
                          onChanged: profile.setHeightCm,
                        ),
                        const SizedBox(height: 14),
                        _MetricSliderRow(
                          keyName: 'diet-weight',
                          label: 'Weight',
                          value: profile.weightKg,
                          unit: 'kg',
                          min: 35,
                          max: 160,
                          onChanged: profile.setWeightKg,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Step 2: Activity Level
                  _SectionCard(
                    title: '2. ACTIVITY LEVEL',
                    badge: '${profile.activityMultiplier}x TDEE',
                    child: Column(
                      children: ActivityLevel.values.map((level) {
                        final selected = profile.activityLevel == level;
                        return Padding(
                          padding: EdgeInsets.only(
                            bottom:
                                level == ActivityLevel.athlete ? 0 : 9,
                          ),
                          child: GestureDetector(
                            onTap: () => profile.setActivityLevel(level),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? JoggieColors.limeSoft
                                    : JoggieColors.surface,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: selected
                                      ? JoggieColors.lime
                                      : JoggieColors.border,
                                  width: selected ? 1.8 : 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? JoggieColors.lime
                                          : Colors.white,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      '${level.multiplier}x',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w900,
                                        color: JoggieColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          level.label,
                                          style: const TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w800,
                                            color: JoggieColors.textPrimary,
                                          ),
                                        ),
                                        Text(
                                          level.description,
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            color: JoggieColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(
                                    selected
                                        ? Icons.check_circle_rounded
                                        : Icons.radio_button_unchecked_rounded,
                                    size: 20,
                                    color: selected
                                        ? JoggieColors.limePressed
                                        : JoggieColors.textMuted,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Step 3: Fitness Goal
                  _SectionCard(
                    title: '3. DAILY CALORIE GOAL',
                    badge: profile.goal.title.toUpperCase(),
                    child: Column(
                      children: FitnessGoal.values.map((goal) {
                        final selected = profile.goal == goal;
                        return Padding(
                          padding: EdgeInsets.only(
                            bottom: goal == FitnessGoal.generalFitness ? 0 : 9,
                          ),
                          child: GestureDetector(
                            onTap: () => profile.setGoal(goal),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              padding: const EdgeInsets.all(13),
                              decoration: BoxDecoration(
                                color: selected
                                    ? JoggieColors.limeSoft
                                    : JoggieColors.surface,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: selected
                                      ? JoggieColors.lime
                                      : JoggieColors.border,
                                  width: selected ? 1.8 : 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 38,
                                    height: 38,
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? JoggieColors.lime
                                          : Colors.white,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      goal.icon,
                                      size: 19,
                                      color: JoggieColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          goal.title,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w800,
                                            color: JoggieColors.textPrimary,
                                          ),
                                        ),
                                        Text(
                                          goal.subtitle,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: JoggieColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? JoggieColors.dark
                                          : Colors.white,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      goal.calorieDeltaLabel,
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w800,
                                        color: selected
                                            ? JoggieColors.lime
                                            : JoggieColors.textSecondary,
                                      ),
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
                  const SizedBox(height: 16),

                  // Formula Breakdown Card (Transparent & Beginner-friendly)
                  _FormulaBreakdownCard(profile: profile),
                  const SizedBox(height: 20),

                  // CTA Buttons
                  PrimaryLimeButton(
                    label: 'SAVE TARGET & RETURN TO DASHBOARD',
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Daily target updated to ${_formatNumber(calorieGoal)} kcal/day.',
                          ),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                      Navigator.of(context).maybePop();
                    },
                  ),
                  if (onOpenFoodLogger != null) ...[
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(context).pop();
                          onOpenFoodLogger!();
                        },
                        icon: const Icon(Icons.restaurant_rounded, size: 18),
                        label: const Text('GO TO FOOD LOGGER'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: JoggieColors.textPrimary,
                          side: const BorderSide(color: JoggieColors.border),
                          backgroundColor: Colors.white,
                          textStyle: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.7,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ScreenTopBar extends StatelessWidget {
  const _ScreenTopBar({
    required this.title,
    required this.subtitle,
    required this.onBack,
  });

  final String title;
  final String subtitle;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: onBack,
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
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.4,
                  color: JoggieColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: JoggieColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LiveCalorieHeroCard extends StatelessWidget {
  const _LiveCalorieHeroCard({
    required this.bmrText,
    required this.tdeeText,
    required this.goalCaloriesText,
    required this.goalDeltaLabel,
    required this.bmiText,
    required this.waterText,
    required this.proteinGrams,
    required this.carbsGrams,
    required this.fatGrams,
  });

  final String bmrText;
  final String tdeeText;
  final String goalCaloriesText;
  final String goalDeltaLabel;
  final String bmiText;
  final String waterText;
  final int proteinGrams;
  final int carbsGrams;
  final int fatGrams;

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
                'DAILY CALORIE GOAL',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0,
                  color: JoggieColors.lime,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: JoggieColors.lime,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  goalDeltaLabel.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.4,
                    color: JoggieColors.textPrimary,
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
                goalCaloriesText,
                style: const TextStyle(
                  fontSize: 38,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1.0,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 6),
              const Text(
                'kcal / day',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFA1A7B3),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // BMR & TDEE Stat Boxes
          Row(
            children: [
              Expanded(
                child: _DarkMetricTile(
                  label: 'BMR (RESTING)',
                  value: bmrText,
                  highlight: true,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _DarkMetricTile(
                  label: 'TDEE (MAINTENANCE)',
                  value: tdeeText,
                  highlight: false,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _DarkMetricTile(
                  label: 'BODY MASS INDEX',
                  value: bmiText,
                  highlight: false,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _DarkMetricTile(
                  label: 'HYDRATION TARGET',
                  value: waterText,
                  highlight: false,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: Color(0xFF2B2E36), height: 1),
          const SizedBox(height: 14),

          // Recommended Macro Targets Row
          const Text(
            'RECOMMENDED DAILY MACROS',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
              color: Color(0xFFA1A7B3),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _MacroChip(
                  label: 'Protein',
                  grams: proteinGrams,
                  accent: JoggieColors.lime,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MacroChip(
                  label: 'Carbs',
                  grams: carbsGrams,
                  accent: Colors.white,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MacroChip(
                  label: 'Fat',
                  grams: fatGrams,
                  accent: const Color(0xFFFBBF24),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DarkMetricTile extends StatelessWidget {
  const _DarkMetricTile({
    required this.label,
    required this.value,
    required this.highlight,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: const Color(0xFF1F2229),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: highlight
              ? JoggieColors.lime.withValues(alpha: 0.45)
              : const Color(0xFF2C303A),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.7,
              color: Color(0xFF9CA3AF),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: highlight ? JoggieColors.lime : Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _MacroChip extends StatelessWidget {
  const _MacroChip({
    required this.label,
    required this.grams,
    required this.accent,
  });

  final String label;
  final int grams;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: const Color(0xFF1F2229),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: accent,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFA1A7B3),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${grams}g',
            style: const TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.badge,
    required this.child,
  });

  final String title;
  final String badge;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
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
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.8,
                  color: JoggieColors.textPrimary,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: JoggieColors.surface,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  badge,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: JoggieColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

class _MetricSliderRow extends StatelessWidget {
  const _MetricSliderRow({
    required this.keyName,
    required this.label,
    required this.value,
    required this.unit,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String keyName;
  final String label;
  final int value;
  final String unit;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
      decoration: BoxDecoration(
        color: JoggieColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: JoggieColors.textPrimary,
                ),
              ),
              const Spacer(),
              _StepCircleButton(
                key: ValueKey('$keyName-minus'),
                icon: Icons.remove_rounded,
                onTap: () => onChanged(value - 1),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  '$value $unit',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: JoggieColors.textPrimary,
                  ),
                ),
              ),
              _StepCircleButton(
                key: ValueKey('$keyName-plus'),
                icon: Icons.add_rounded,
                onTap: () => onChanged(value + 1),
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: JoggieColors.lime,
              inactiveTrackColor: JoggieColors.border,
              thumbColor: JoggieColors.dark,
              overlayColor: JoggieColors.lime.withValues(alpha: 0.2),
              trackHeight: 4,
            ),
            child: Slider(
              value: value.toDouble(),
              min: min.toDouble(),
              max: max.toDouble(),
              onChanged: (next) => onChanged(next.round()),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepCircleButton extends StatelessWidget {
  const _StepCircleButton({
    super.key,
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: JoggieColors.border),
        ),
        child: Icon(icon, size: 16, color: JoggieColors.textPrimary),
      ),
    );
  }
}

class _FormulaBreakdownCard extends StatelessWidget {
  const _FormulaBreakdownCard({required this.profile});

  final UserProfileState profile;

  @override
  Widget build(BuildContext context) {
    final genderOffset = switch (profile.gender) {
      Gender.male => '+ 5',
      Gender.female => '- 161',
      Gender.other => '- 78',
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: JoggieColors.limeSoft,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: JoggieColors.limeMuted),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.calculate_rounded,
                size: 18,
                color: JoggieColors.textPrimary,
              ),
              SizedBox(width: 8),
              Text(
                'HOW YOUR NUMBERS ARE CALCULATED',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.6,
                  color: JoggieColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'BMR = (10 × ${profile.weightKg}kg) + (6.25 × ${profile.heightCm}cm) - (5 × ${profile.age}yrs) $genderOffset = ${profile.bmr.round()} kcal',
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: JoggieColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'TDEE = ${profile.bmr.round()} × ${profile.activityMultiplier} (${profile.activityLevel.label}) = ${profile.tdee.round()} kcal',
            style: const TextStyle(
              fontSize: 12,
              color: JoggieColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
