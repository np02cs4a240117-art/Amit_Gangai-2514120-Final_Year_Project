import 'package:flutter/material.dart';
import '../theme/joggie_theme.dart';
import '../widgets/joggie_widgets.dart';
import 'sign_in_screen.dart';

/// Frame 01 — Splash & Welcome screen.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  int _activeSlide = 0;

  static const _slides = [
    (
      title: 'YOUR FITNESS\nJOURNEY STARTS\nHERE',
      subtitle:
          'Personalised workouts, Nepali food tracking, and\nexpert trainers — all in one place.',
    ),
    (
      title: 'TRACK LOCAL\nNEPALI MEALS\nIN SECONDS',
      subtitle:
          'Type Daal, Bhat, or Momo naturally and see your\ncalories, protein, carbs, and fats instantly.',
    ),
    (
      title: 'TRAIN SMARTER\nWITH VERIFIED\nCOACHES',
      subtitle:
          'Follow your weekly plan, book live sessions, and\ncompare progress photos over time.',
    ),
  ];

  void _handleNext() {
    if (_activeSlide < _slides.length - 1) {
      setState(() => _activeSlide++);
    } else {
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const SignInScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final slide = _slides[_activeSlide];

    return Scaffold(
      backgroundColor: JoggieColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const JoggieLogo(),
                  if (_activeSlide < _slides.length - 1)
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const SignInScreen(),
                          ),
                        );
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: JoggieColors.textSecondary,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      child: const Text(
                        'Skip',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: HeroAthleteArtwork(
                  borderRadius: 22,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 24),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: Column(
                  key: ValueKey(_activeSlide),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      slide.title,
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      slide.subtitle,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: List.generate(_slides.length, (index) {
                  final active = index == _activeSlide;
                  return GestureDetector(
                    onTap: () => setState(() => _activeSlide = index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(right: 6),
                      width: active ? 22 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: active ? JoggieColors.lime : JoggieColors.border,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 20),
              PrimaryLimeButton(
                label: _activeSlide == _slides.length - 1
                    ? 'GET STARTED'
                    : 'NEXT',
                onPressed: _handleNext,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
