import 'package:flutter/material.dart';
import '../models/user_profile.dart';
import '../theme/joggie_theme.dart';
import '../widgets/joggie_widgets.dart';
import 'body_focus_screen.dart';
import 'home_dashboard_screen.dart';

/// Frame 05 — Onboarding Step 3/4: Goal, Experience Level & Workout Days.
class GoalWorkoutDaysScreen extends StatelessWidget {
  const GoalWorkoutDaysScreen({super.key});

  void _goNext(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const BodyFocusScreen()),
    );
  }

  void _skipToDashboard(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const HomeDashboardScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = JoggieStateScope.of(context);
    const dayOptions = [3, 4, 5, 6];

    return Scaffold(
      backgroundColor: JoggieColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              OnboardingProgressHeader(
                currentStep: 3,
                onBack: () => Navigator.of(context).maybePop(),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(
                        'CHOOSE YOUR GOAL',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Select your primary objective, level, and weekly schedule.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 18),
                      ...FitnessGoal.values.map((goal) {
                        final selected = profile.goal == goal;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: GestureDetector(
                            onTap: () => profile.setGoal(goal),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 14,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? JoggieColors.limeSoft
                                    : JoggieColors.surface,
                                borderRadius: BorderRadius.circular(16),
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
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? JoggieColors.lime
                                          : Colors.white,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      goal.icon,
                                      size: 20,
                                      color: JoggieColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          goal.title,
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w800,
                                            color: JoggieColors.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          goal.subtitle,
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            color: JoggieColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    width: 22,
                                    height: 22,
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? JoggieColors.lime
                                          : Colors.white,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: selected
                                            ? JoggieColors.lime
                                            : JoggieColors.border,
                                      ),
                                    ),
                                    child: selected
                                        ? const Icon(
                                            Icons.check_rounded,
                                            size: 14,
                                            color: JoggieColors.textPrimary,
                                          )
                                        : null,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                      const SizedBox(height: 10),
                      Text(
                        'EXPERIENCE LEVEL',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: ExperienceLevel.values.map((level) {
                          final selected = profile.experience == level;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: GestureDetector(
                              onTap: () => profile.setExperience(level),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 160),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 9,
                                ),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? JoggieColors.dark
                                      : JoggieColors.surface,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: selected
                                        ? JoggieColors.dark
                                        : JoggieColors.border,
                                  ),
                                ),
                                child: Text(
                                  level.label,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: selected
                                        ? Colors.white
                                        : JoggieColors.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'WORKOUT DAYS PER WEEK',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: dayOptions.map((days) {
                          final selected = profile.workoutDays == days;
                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: days == dayOptions.last ? 0 : 10,
                              ),
                              child: GestureDetector(
                                onTap: () => profile.setWorkoutDays(days),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 160),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 12),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? JoggieColors.lime
                                        : JoggieColors.surface,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: selected
                                          ? JoggieColors.lime
                                          : JoggieColors.border,
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        '$days',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w900,
                                          color: selected
                                              ? JoggieColors.textPrimary
                                              : JoggieColors.textSecondary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Days',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: selected
                                              ? JoggieColors.textPrimary
                                              : JoggieColors.textMuted,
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
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              OnboardingFooterButtons(
                onSkip: () => _skipToDashboard(context),
                onContinue: () => _goNext(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
