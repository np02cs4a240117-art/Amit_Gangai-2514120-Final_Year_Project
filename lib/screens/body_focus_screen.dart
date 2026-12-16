import 'package:flutter/material.dart';
import '../models/user_profile.dart';
import '../theme/joggie_theme.dart';
import '../widgets/joggie_widgets.dart';
import 'home_dashboard_screen.dart';

/// Frame 06 — Onboarding Step 4/4: Body Focus Area.
class BodyFocusScreen extends StatelessWidget {
  const BodyFocusScreen({super.key});

  void _finishOnboarding(BuildContext context) {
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
                currentStep: 4,
                onBack: () => Navigator.of(context).maybePop(),
              ),
              const SizedBox(height: 22),
              Text(
                'BODY FOCUS AREA',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 6),
              Text(
                'Pick the muscle group you want to prioritise in your plan.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: BodyFocusArea.values.map((area) {
                    final selected = profile.focusArea == area;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () => profile.setFocusArea(area),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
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
                            area.label,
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
              ),
              const SizedBox(height: 18),
              Expanded(
                child: BodyDiagramCanvas(
                  selectedArea: profile.focusArea,
                  onSelectArea: profile.setFocusArea,
                ),
              ),
              const SizedBox(height: 18),
              OnboardingFooterButtons(
                onSkip: () => _finishOnboarding(context),
                onContinue: () => _finishOnboarding(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
