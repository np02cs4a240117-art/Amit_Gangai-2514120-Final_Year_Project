import 'package:flutter/material.dart';
import '../models/user_profile.dart';
import '../theme/joggie_theme.dart';

/// Top brand header used on Splash/Welcome and fallback branding.
class JoggieLogo extends StatelessWidget {
  const JoggieLogo({super.key, this.fontSize = 16});

  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: JoggieColors.lime,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(
            Icons.fitness_center_rounded,
            size: 16,
            color: JoggieColors.textPrimary,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          'JOGGIE',
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.2,
            color: JoggieColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

/// Full-width lime CTA button matching the screenshot design.
class PrimaryLimeButton extends StatelessWidget {
  const PrimaryLimeButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.height = 54,
  });

  final String label;
  final VoidCallback? onPressed;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: JoggieColors.lime,
          foregroundColor: JoggieColors.textPrimary,
          disabledBackgroundColor: JoggieColors.limeMuted,
          elevation: 0,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.9,
            color: JoggieColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

/// 4-segment onboarding progress bar (Frames 03–06).
class OnboardingProgressHeader extends StatelessWidget {
  const OnboardingProgressHeader({
    super.key,
    required this.currentStep,
    this.totalSteps = 4,
    this.onBack,
  });

  final int currentStep;
  final int totalSteps;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (onBack != null) ...[
          GestureDetector(
            onTap: onBack,
            child: Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                color: JoggieColors.surface,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 16,
                color: JoggieColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 14),
        ],
        Row(
          children: List.generate(totalSteps, (index) {
            final isActive = index < currentStep;
            return Expanded(
              child: Container(
                height: 4,
                margin: EdgeInsets.only(right: index == totalSteps - 1 ? 0 : 8),
                decoration: BoxDecoration(
                  color: isActive ? JoggieColors.lime : JoggieColors.border,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

/// Bottom Skip + Continue dual button bar for onboarding screens (Frames 03–06).
class OnboardingFooterButtons extends StatelessWidget {
  const OnboardingFooterButtons({
    super.key,
    required this.onSkip,
    required this.onContinue,
    this.continueLabel = 'CONTINUE',
  });

  final VoidCallback onSkip;
  final VoidCallback onContinue;
  final String continueLabel;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 96,
          height: 54,
          child: TextButton(
            onPressed: onSkip,
            style: TextButton.styleFrom(
              backgroundColor: JoggieColors.surface,
              foregroundColor: JoggieColors.textSecondary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text(
              'SKIP',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.7,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: PrimaryLimeButton(
            label: continueLabel,
            onPressed: onContinue,
          ),
        ),
      ],
    );
  }
}

/// Athlete photo card with fallback rendering when running in test environments.
class HeroAthleteArtwork extends StatelessWidget {
  const HeroAthleteArtwork({
    super.key,
    this.fit = BoxFit.cover,
    this.borderRadius = 22,
  });

  final BoxFit fit;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Image.asset(
        'assets/images/athlete_hero.png',
        fit: fit,
        alignment: Alignment.topCenter,
        errorBuilder: (_, __, ___) {
          return Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF1E2229), Color(0xFF101216)],
              ),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Positioned(
                  right: -20,
                  top: -20,
                  child: Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: JoggieColors.lime.withOpacity(0.16),
                    ),
                  ),
                ),
                const Center(
                  child: Icon(
                    Icons.fitness_center_rounded,
                    size: 58,
                    color: JoggieColors.lime,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Interactive anatomical body silhouette matching Frame 06.
class BodyDiagramCanvas extends StatelessWidget {
  const BodyDiagramCanvas({
    super.key,
    required this.selectedArea,
    required this.onSelectArea,
  });

  final BodyFocusArea selectedArea;
  final ValueChanged<BodyFocusArea> onSelectArea;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: JoggieColors.surface,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: JoggieColors.dark,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '${selectedArea.label.toUpperCase()} - SELECTED',
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.7,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          Center(
            child: SizedBox(
              width: 210,
              height: 260,
              child: LayoutBuilder(
                builder: (diagramContext, constraints) {
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapUp: (details) {
                      final box =
                          diagramContext.findRenderObject() as RenderBox?;
                      if (box == null) return;
                      final local = box.globalToLocal(details.globalPosition);
                      final nx = local.dx / constraints.maxWidth;
                      final ny = local.dy / constraints.maxHeight;
                      if (ny < 0.62 && (nx < 0.30 || nx > 0.70)) {
                        onSelectArea(BodyFocusArea.arms);
                      } else if (ny < 0.41) {
                        onSelectArea(
                          selectedArea == BodyFocusArea.back
                              ? BodyFocusArea.back
                              : BodyFocusArea.chest,
                        );
                      } else if (ny < 0.62) {
                        onSelectArea(BodyFocusArea.stomach);
                      } else {
                        onSelectArea(BodyFocusArea.legs);
                      }
                    },
                    child: CustomPaint(
                      painter: _BodyFigurePainter(selectedArea: selectedArea),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BodyFigurePainter extends CustomPainter {
  const _BodyFigurePainter({required this.selectedArea});

  final BodyFocusArea selectedArea;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final basePaint = Paint()
      ..color = JoggieColors.silhouette
      ..style = PaintingStyle.fill;

    final activePaint = Paint()
      ..color = JoggieColors.lime
      ..style = PaintingStyle.fill;

    final activeStroke = Paint()
      ..color = JoggieColors.limePressed.withOpacity(0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    // Head
    canvas.drawCircle(Offset(cx, 32), 20, basePaint);

    // Neck
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, 57), width: 18, height: 14),
        const Radius.circular(6),
      ),
      basePaint,
    );

    // Main Torso shell
    final torsoRect = RRect.fromRectAndCorners(
      Rect.fromLTWH(cx - 42, 62, 84, 96),
      topLeft: const Radius.circular(22),
      topRight: const Radius.circular(22),
      bottomLeft: const Radius.circular(14),
      bottomRight: const Radius.circular(14),
    );
    canvas.drawRRect(torsoRect, basePaint);

    // Arms (left & right)
    final armsHighlight = selectedArea == BodyFocusArea.arms;
    final leftArm = RRect.fromRectAndRadius(
      Rect.fromLTWH(cx - 68, 66, 20, 86),
      const Radius.circular(10),
    );
    final rightArm = RRect.fromRectAndRadius(
      Rect.fromLTWH(cx + 48, 66, 20, 86),
      const Radius.circular(10),
    );
    canvas.drawRRect(leftArm, armsHighlight ? activePaint : basePaint);
    canvas.drawRRect(rightArm, armsHighlight ? activePaint : basePaint);
    if (armsHighlight) {
      canvas.drawRRect(leftArm, activeStroke);
      canvas.drawRRect(rightArm, activeStroke);
    }

    // Legs (left & right)
    final legsHighlight = selectedArea == BodyFocusArea.legs;
    final leftLeg = RRect.fromRectAndRadius(
      Rect.fromLTWH(cx - 34, 164, 28, 86),
      const Radius.circular(12),
    );
    final rightLeg = RRect.fromRectAndRadius(
      Rect.fromLTWH(cx + 6, 164, 28, 86),
      const Radius.circular(12),
    );
    canvas.drawRRect(leftLeg, legsHighlight ? activePaint : basePaint);
    canvas.drawRRect(rightLeg, legsHighlight ? activePaint : basePaint);
    if (legsHighlight) {
      canvas.drawRRect(leftLeg, activeStroke);
      canvas.drawRRect(rightLeg, activeStroke);
    }

    // Chest muscle pads (or Back lats highlight)
    if (selectedArea == BodyFocusArea.chest) {
      final leftPec = RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - 33, 72, 30, 32),
        const Radius.circular(8),
      );
      final rightPec = RRect.fromRectAndRadius(
        Rect.fromLTWH(cx + 3, 72, 30, 32),
        const Radius.circular(8),
      );
      canvas.drawRRect(leftPec, activePaint);
      canvas.drawRRect(rightPec, activePaint);
      canvas.drawRRect(leftPec, activeStroke);
      canvas.drawRRect(rightPec, activeStroke);
    } else if (selectedArea == BodyFocusArea.back) {
      final leftLat = Path()
        ..moveTo(cx - 36, 70)
        ..lineTo(cx - 4, 74)
        ..lineTo(cx - 8, 122)
        ..lineTo(cx - 28, 114)
        ..close();
      final rightLat = Path()
        ..moveTo(cx + 36, 70)
        ..lineTo(cx + 4, 74)
        ..lineTo(cx + 8, 122)
        ..lineTo(cx + 28, 114)
        ..close();
      canvas.drawPath(leftLat, activePaint);
      canvas.drawPath(rightLat, activePaint);
    } else if (selectedArea == BodyFocusArea.stomach) {
      // 4-pack core highlight
      for (int row = 0; row < 2; row++) {
        for (int col = 0; col < 2; col++) {
          final absRect = RRect.fromRectAndRadius(
            Rect.fromLTWH(
              cx - 22 + (col * 24),
              108 + (row * 21),
              20,
              17,
            ),
            const Radius.circular(5),
          );
          canvas.drawRRect(absRect, activePaint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BodyFigurePainter oldDelegate) {
    return oldDelegate.selectedArea != selectedArea;
  }
}

/// Mini silhouette badge for the Home Dashboard Body Focus row (Frame 07).
class BodyFocusMiniIcon extends StatelessWidget {
  const BodyFocusMiniIcon({
    super.key,
    required this.area,
    required this.isSelected,
  });

  final BodyFocusArea area;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 54,
      height: 54,
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: isSelected ? JoggieColors.limeSoft : JoggieColors.surface,
        shape: BoxShape.circle,
        border: Border.all(
          color: isSelected ? JoggieColors.lime : JoggieColors.border,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: CustomPaint(
        painter: _BodyFigurePainter(selectedArea: area),
      ),
    );
  }
}

/// Shop product image with smooth fallback icon rendering.
class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.imageAsset,
    required this.fallbackIcon,
    this.fallbackColor = JoggieColors.textPrimary,
    this.fallbackIconSize = 28,
    this.borderRadius = 15,
    this.fit = BoxFit.cover,
  });

  final String imageAsset;
  final IconData fallbackIcon;
  final Color fallbackColor;
  final double fallbackIconSize;
  final double borderRadius;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Image.asset(
        imageAsset,
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, __, ___) {
          return Center(
            child: Icon(
              fallbackIcon,
              size: fallbackIconSize,
              color: fallbackColor,
            ),
          );
        },
      ),
    );
  }
}
