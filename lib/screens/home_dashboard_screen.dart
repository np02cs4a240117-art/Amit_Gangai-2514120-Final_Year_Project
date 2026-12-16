import 'package:flutter/material.dart';
import '../models/user_profile.dart';
import '../theme/joggie_theme.dart';
import '../widgets/joggie_widgets.dart';
import 'gender_age_screen.dart';
import 'weekly_workout_plan_screen.dart';

/// Frame 07 — Home Dashboard screen with floating dark bottom navigation bar.
class HomeDashboardScreen extends StatefulWidget {
  const HomeDashboardScreen({super.key});

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen> {
  int _navIndex = 0;

  String _formatNumber(int value) {
    final s = value.toString();
    if (s.length <= 3) return s;
    return '${s.substring(0, s.length - 3)},${s.substring(s.length - 3)}';
  }

  String _greetingText() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'GOOD MORNING';
    if (hour < 17) return 'GOOD AFTERNOON';
    return 'GOOD EVENING';
  }

  void _showQuickLogMealSheet(UserProfileState profile) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        final meals = [
          ('1 plate Daal Bhat Tarkari', 520),
          ('2 boiled eggs & oats', 290),
          ('Whey protein shake', 140),
        ];
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 26),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'QUICK LOG NEPALI MEAL',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: JoggieColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Tap a meal to update your daily calorie goal progress.',
                style: TextStyle(
                  fontSize: 13,
                  color: JoggieColors.textSecondary,
                ),
              ),
              const SizedBox(height: 14),
              ...meals.map(
                (meal) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: JoggieColors.limeSoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.restaurant_rounded,
                      size: 18,
                      color: JoggieColors.textPrimary,
                    ),
                  ),
                  title: Text(
                    meal.$1,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: JoggieColors.lime,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '+${meal.$2} kcal',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: JoggieColors.textPrimary,
                      ),
                    ),
                  ),
                  onTap: () {
                    profile.addQuickCalories(meal.$2);
                    Navigator.of(ctx).pop();
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = JoggieStateScope.of(context);

    return Scaffold(
      backgroundColor: JoggieColors.background,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            IndexedStack(
              index: _navIndex,
              children: [
                _buildHomeContent(profile),
                const WeeklyWorkoutPlanScreen(),
                _DashboardPlaceholderTab(
                  title: 'NEPALI FOOD & MACRO TRACKER',
                  subtitle:
                      'Logged ${profile.consumedCalories} / ${profile.dailyCalorieGoal} kcal today. Try logging Daal, Bhat, or Tarkari.',
                  icon: Icons.restaurant_rounded,
                  actionLabel: 'LOG A MEAL',
                  onAction: () => _showQuickLogMealSheet(profile),
                ),
                _DashboardPlaceholderTab(
                  title: 'JOGGIE GYM STORE',
                  subtitle:
                      'Supplements, resistance bands, lifting belts, and activewear with live order tracking.',
                  icon: Icons.shopping_bag_outlined,
                  actionLabel: 'BACK TO HOME',
                  onAction: () => setState(() => _navIndex = 0),
                ),
                _ProfileSummaryTab(
                  profile: profile,
                  onEditOnboarding: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const GenderAgeScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
            // Floating dark bottom navigation bar
            Positioned(
              left: 18,
              right: 18,
              bottom: 18,
              child: SafeArea(
                top: false,
                child: _FloatingBottomNavBar(
                  selectedIndex: _navIndex,
                  onTap: (index) => setState(() => _navIndex = index),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeContent(UserProfileState profile) {
    final dailyGoal = profile.dailyCalorieGoal;
    final leftCalories = profile.remainingCalories;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 108),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top greeting row
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _greetingText(),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.0,
                        color: JoggieColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'HI, ${profile.name}',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.3,
                        color: JoggieColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: JoggieColors.surface,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('No new trainer notifications yet.'),
                          ),
                        );
                      },
                      icon: const Icon(
                        Icons.notifications_none_rounded,
                        size: 20,
                        color: JoggieColors.textPrimary,
                      ),
                    ),
                  ),
                  Positioned(
                    right: 9,
                    top: 9,
                    child: Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: JoggieColors.lime,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: () => _showQuickLogMealSheet(profile),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: JoggieColors.lime,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.add_rounded,
                    size: 22,
                    color: JoggieColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Daily Calorie Goal Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: JoggieColors.surfaceAlt,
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
                      'DAILY CALORIE GOAL',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.9,
                        color: JoggieColors.textSecondary,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: JoggieColors.border),
                      ),
                      child: Text(
                        '${profile.goal.title} • ${profile.workoutDays}d/wk',
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: JoggieColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      _formatNumber(dailyGoal),
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.8,
                        color: JoggieColors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 5),
                    const Text(
                      'kcal',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: JoggieColors.textSecondary,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${_formatNumber(leftCalories)} left',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF5FB81B),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: profile.calorieProgress,
                    minHeight: 7,
                    backgroundColor: JoggieColors.border,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      JoggieColors.lime,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _MacroMiniBar(
                        label: 'Protein',
                        current: profile.consumedProteinGrams,
                        target: profile.targetProteinGrams,
                        barColor: JoggieColors.lime,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _MacroMiniBar(
                        label: 'Carbs',
                        current: profile.consumedCarbsGrams,
                        target: profile.targetCarbsGrams,
                        barColor: JoggieColors.dark,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _MacroMiniBar(
                        label: 'Fat',
                        current: profile.consumedFatGrams,
                        target: profile.targetFatGrams,
                        barColor: JoggieColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Featured Workout Dark Banner Card
          Container(
            height: 172,
            width: double.infinity,
            decoration: BoxDecoration(
              color: JoggieColors.darkCard,
              borderRadius: BorderRadius.circular(22),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: Row(
                children: [
                  Expanded(
                    flex: 6,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(18, 18, 8, 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "TODAY'S WORKOUT • ${profile.focusArea.label.toUpperCase()}",
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.9,
                              color: JoggieColors.lime,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            profile.focusArea.featuredWorkoutTitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              height: 1.12,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            profile.focusArea.workoutMeta,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: Color(0xFFA1A7B3),
                            ),
                          ),
                          const Spacer(),
                          SizedBox(
                            height: 36,
                            child: ElevatedButton(
                              onPressed: () {
                                setState(() => _navIndex = 1);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: JoggieColors.lime,
                                foregroundColor: JoggieColors.textPrimary,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: const Text(
                                'START',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 4,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        const HeroAthleteArtwork(
                          borderRadius: 0,
                          fit: BoxFit.cover,
                        ),
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [
                                JoggieColors.darkCard,
                                JoggieColors.darkCard.withOpacity(0.15),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),

          // Body Focus Area Quick Selector
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'BODY FOCUS AREA',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                  color: JoggieColors.textPrimary,
                ),
              ),
              GestureDetector(
                onTap: () => setState(() => _navIndex = 1),
                child: const Text(
                  'See all',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF5FB81B),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: BodyFocusArea.values.map((area) {
              final selected = profile.focusArea == area;
              return GestureDetector(
                onTap: () => profile.setFocusArea(area),
                child: Column(
                  children: [
                    BodyFocusMiniIcon(area: area, isSelected: selected),
                    const SizedBox(height: 7),
                    Text(
                      area.label,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight:
                            selected ? FontWeight.w800 : FontWeight.w600,
                        color: selected
                            ? JoggieColors.textPrimary
                            : JoggieColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _MacroMiniBar extends StatelessWidget {
  const _MacroMiniBar({
    required this.label,
    required this.current,
    required this.target,
    required this.barColor,
  });

  final String label;
  final int current;
  final int target;
  final Color barColor;

  @override
  Widget build(BuildContext context) {
    final ratio = target == 0 ? 0.0 : (current / target).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: JoggieColors.textSecondary,
              ),
            ),
            Text(
              '${current}g',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: JoggieColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 4,
            backgroundColor: JoggieColors.border,
            valueColor: AlwaysStoppedAnimation<Color>(barColor),
          ),
        ),
      ],
    );
  }
}

class _FloatingBottomNavBar extends StatelessWidget {
  const _FloatingBottomNavBar({
    required this.selectedIndex,
    required this.onTap,
  });

  final int selectedIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    const items = [
      (icon: Icons.home_rounded, label: 'Home'),
      (icon: Icons.fitness_center_rounded, label: 'Workout'),
      (icon: Icons.restaurant_rounded, label: 'Nutrition'),
      (icon: Icons.shopping_bag_outlined, label: 'Store'),
      (icon: Icons.person_outline_rounded, label: 'Profile'),
    ];

    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: JoggieColors.darkCard,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.18),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(items.length, (index) {
          final active = index == selectedIndex;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onTap(index),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Icon(
                items[index].icon,
                size: 24,
                color: active ? JoggieColors.lime : const Color(0xFF7D8390),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _DashboardPlaceholderTab extends StatelessWidget {
  const _DashboardPlaceholderTab({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 110),
      child: Center(
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: JoggieColors.surface,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: const BoxDecoration(
                  color: JoggieColors.limeSoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 28, color: JoggieColors.textPrimary),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 20),
              PrimaryLimeButton(
                label: actionLabel,
                onPressed: onAction,
                height: 48,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileSummaryTab extends StatelessWidget {
  const _ProfileSummaryTab({
    required this.profile,
    required this.onEditOnboarding,
  });

  final UserProfileState profile;
  final VoidCallback onEditOnboarding;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 108),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'YOUR FITNESS PROFILE',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 6),
          Text(
            profile.email,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: JoggieColors.surface,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                _StatRow('Gender & Age',
                    '${profile.gender.label}, ${profile.age} yrs'),
                _StatRow('Height & Weight',
                    '${profile.heightCm} cm • ${profile.weightKg} kg'),
                _StatRow('BMI', profile.bmi.toStringAsFixed(1)),
                _StatRow(
                    'BMR (Mifflin-St Jeor)', '${profile.bmr.round()} kcal/day'),
                _StatRow(
                    'Daily Target', '${profile.dailyCalorieGoal} kcal/day'),
                _StatRow('Goal & Split',
                    '${profile.goal.title} • ${profile.workoutDays} Days/wk'),
                _StatRow('Focus Area', profile.focusArea.label, isLast: true),
              ],
            ),
          ),
          const SizedBox(height: 18),
          PrimaryLimeButton(
            label: 'UPDATE BODY DETAILS',
            onPressed: onEditOnboarding,
          ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow(this.label, this.value, {this.isLast = false});

  final String label;
  final String value;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: JoggieColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13.5,
              color: JoggieColors.textPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
