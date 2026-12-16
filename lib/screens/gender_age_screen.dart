import 'package:flutter/material.dart';
import '../models/user_profile.dart';
import '../theme/joggie_theme.dart';
import '../widgets/joggie_widgets.dart';
import 'height_weight_screen.dart';
import 'home_dashboard_screen.dart';

/// Frame 03 — Onboarding Step 1/4: Gender & Age.
class GenderAgeScreen extends StatefulWidget {
  const GenderAgeScreen({super.key});

  @override
  State<GenderAgeScreen> createState() => _GenderAgeScreenState();
}

class _GenderAgeScreenState extends State<GenderAgeScreen> {
  final ScrollController _ageScrollController = ScrollController();

  @override
  void dispose() {
    _ageScrollController.dispose();
    super.dispose();
  }

  void _goNext(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const HeightWeightScreen()),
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
    final ages = List.generate(47, (i) => 14 + i); // 14..60

    return Scaffold(
      backgroundColor: JoggieColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              OnboardingProgressHeader(
                currentStep: 1,
                onBack: () => Navigator.of(context).maybePop(),
              ),
              const SizedBox(height: 18),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(
                        'SELECT YOUR GENDER &\nAGE',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'This helps us calculate your BMR & personalise your weekly plan.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'GENDER',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: Gender.values.map((gender) {
                          final selected = profile.gender == gender;
                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: gender == Gender.other ? 0 : 10,
                              ),
                              child: GestureDetector(
                                onTap: () => profile.setGender(gender),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 16),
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
                                  child: Column(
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
                                          gender.icon,
                                          size: 21,
                                          color: JoggieColors.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        gender.label,
                                        style: TextStyle(
                                          fontSize: 13.5,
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
                      const SizedBox(height: 24),
                      Text(
                        'AGE',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 26),
                        decoration: BoxDecoration(
                          color: JoggieColors.surface,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          children: [
                            Text(
                              '${profile.age}',
                              style: const TextStyle(
                                fontSize: 44,
                                fontWeight: FontWeight.w900,
                                height: 1.05,
                                color: JoggieColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'YEARS OLD',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.2,
                                color: JoggieColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 44,
                        child: ListView.separated(
                          controller: _ageScrollController,
                          scrollDirection: Axis.horizontal,
                          itemCount: ages.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final ageValue = ages[index];
                            final selected = ageValue == profile.age;
                            return GestureDetector(
                              onTap: () => profile.setAge(ageValue),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 160),
                                width: 44,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: selected
                                      ? JoggieColors.lime
                                      : JoggieColors.surface,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: selected
                                        ? JoggieColors.lime
                                        : JoggieColors.border,
                                  ),
                                ),
                                child: Text(
                                  '$ageValue',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: selected
                                        ? FontWeight.w900
                                        : FontWeight.w600,
                                    color: selected
                                        ? JoggieColors.textPrimary
                                        : JoggieColors.textSecondary,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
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
