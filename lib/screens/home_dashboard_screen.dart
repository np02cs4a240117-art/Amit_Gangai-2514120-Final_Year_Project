import 'package:flutter/material.dart';
import '../models/store_models.dart';
import '../models/user_profile.dart';
import '../theme/joggie_theme.dart';
import '../widgets/joggie_widgets.dart';
import 'cart_screen.dart';
import 'diet_calculator_screen.dart';
import 'food_logging_screen.dart';
import 'gender_age_screen.dart';
import 'gym_store_screen.dart';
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

  void _openDietCalculator() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DietCalculatorScreen(
          onOpenFoodLogger: () => setState(() => _navIndex = 2),
        ),
      ),
    );
  }

  void _showQuickLogMealSheet(UserProfileState profile) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        final meals = [
          (
            title: '1 plate Daal Bhat Tarkari',
            kcal: 680,
            protein: 20.0,
            carbs: 112.0,
            fat: 15.0,
          ),
          (
            title: '2 boiled eggs & oats',
            kcal: 401,
            protein: 21.6,
            carbs: 43.2,
            fat: 15.1,
          ),
          (
            title: 'Whey protein shake',
            kcal: 130,
            protein: 24.0,
            carbs: 3.5,
            fat: 2.0,
          ),
        ];
        return SingleChildScrollView(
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
                'Tap a meal to update your daily calorie goal & macro progress.',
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
                    meal.title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(
                    'P ${meal.protein.round()}g • C ${meal.carbs.round()}g • F ${meal.fat.round()}g',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: JoggieColors.textSecondary,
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
                      '+${meal.kcal} kcal',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: JoggieColors.textPrimary,
                      ),
                    ),
                  ),
                  onTap: () {
                    profile.addQuickMeal(
                      title: meal.title,
                      kcal: meal.kcal,
                      protein: meal.protein,
                      carbs: meal.carbs,
                      fat: meal.fat,
                    );
                    Navigator.of(ctx).pop();
                  },
                ),
              ),
              const SizedBox(height: 10),
              PrimaryLimeButton(
                label: 'OPEN FULL FOOD LOGGER',
                height: 48,
                onPressed: () {
                  Navigator.of(ctx).pop();
                  setState(() => _navIndex = 2);
                },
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
                const FoodLoggingScreen(),
                const GymStoreScreen(),
                _ProfileSummaryTab(
                  profile: profile,
                  onOpenDietCalculator: _openDietCalculator,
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
                  cartItemCount: profile.cartItemCount,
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

          // Daily Calorie Goal Card (links to Diet Calculator & Food Logger)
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
                    GestureDetector(
                      key: const ValueKey('home-bmr-pill'),
                      onTap: _openDietCalculator,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: JoggieColors.border),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${profile.goal.title} • ${profile.workoutDays}d/wk',
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: JoggieColors.textSecondary,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.tune_rounded,
                              size: 12,
                              color: JoggieColors.textPrimary,
                            ),
                          ],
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
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _HomeInlineChip(
                        key: const ValueKey('home-open-diet-calc'),
                        icon: Icons.calculate_outlined,
                        label: 'BMR ${profile.bmr.round()} • Edit Goal',
                        onTap: _openDietCalculator,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _HomeInlineChip(
                        key: const ValueKey('home-open-food-log'),
                        icon: Icons.restaurant_rounded,
                        label: 'Log Food (${profile.loggedMeals.length})',
                        isLime: true,
                        onTap: () => setState(() => _navIndex = 2),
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
                                JoggieColors.darkCard.withValues(alpha: 0.15),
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
          const SizedBox(height: 24),

          // Quick Access Hub connecting Diet Calculator, Food Logger, and Gym Store
          const Text(
            'NUTRITION & GYM STORE',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
              color: JoggieColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _QuickFeatureCard(
                  key: const ValueKey('home-card-diet'),
                  icon: Icons.calculate_rounded,
                  title: 'Diet Calculator',
                  subtitle:
                      'BMR ${profile.bmr.round()} • TDEE ${profile.tdee.round()}',
                  badge: 'BMR / TDEE',
                  onTap: _openDietCalculator,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _QuickFeatureCard(
                  key: const ValueKey('home-card-food'),
                  icon: Icons.restaurant_menu_rounded,
                  title: 'Food Logger',
                  subtitle:
                      '${_formatNumber(profile.consumedCalories)} kcal logged today',
                  badge: 'NEPALI NLP',
                  onTap: () => setState(() => _navIndex = 2),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _StoreSpotlightCard(
            itemCount: profile.cartItemCount,
            subtotalNpr: profile.cartSubtotalNpr,
            onBrowseStore: () => setState(() => _navIndex = 3),
            onOpenCart: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const CartScreen()),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _HomeInlineChip extends StatelessWidget {
  const _HomeInlineChip({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.isLime = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isLime;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(
          color: isLime ? JoggieColors.limeSoft : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isLime ? JoggieColors.limeMuted : JoggieColors.border,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 15, color: JoggieColors.textPrimary),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: JoggieColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickFeatureCard extends StatelessWidget {
  const _QuickFeatureCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: JoggieColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: JoggieColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: JoggieColors.lime,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    icon,
                    size: 19,
                    color: JoggieColors.textPrimary,
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    badge,
                    style: const TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      color: JoggieColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w900,
                color: JoggieColors.textPrimary,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: JoggieColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StoreSpotlightCard extends StatelessWidget {
  const _StoreSpotlightCard({
    required this.itemCount,
    required this.subtotalNpr,
    required this.onBrowseStore,
    required this.onOpenCart,
  });

  final int itemCount;
  final int subtotalNpr;
  final VoidCallback onBrowseStore;
  final VoidCallback onOpenCart;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: JoggieColors.darkCard,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: const Color(0xFF232730),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.shopping_bag_rounded,
              color: JoggieColors.lime,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'JOGGIE GYM STORE',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  itemCount > 0
                      ? '$itemCount item(s) in cart • ${GymStoreCatalog.formatNpr(subtotalNpr)}'
                      : 'Whey, dumbbells, belts & activewear',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: Color(0xFFA1A7B3),
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            key: const ValueKey('home-open-store'),
            onPressed: onBrowseStore,
            style: TextButton.styleFrom(
              backgroundColor: JoggieColors.lime,
              foregroundColor: JoggieColors.textPrimary,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text(
              'SHOP',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900),
            ),
          ),
          if (itemCount > 0) ...[
            const SizedBox(width: 8),
            GestureDetector(
              onTap: onOpenCart,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF262A34),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'CART ($itemCount)',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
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
    required this.cartItemCount,
    required this.onTap,
  });

  final int selectedIndex;
  final int cartItemCount;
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
            color: Colors.black.withValues(alpha: 0.18),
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
            key: ValueKey('bottom-nav-$index'),
            behavior: HitTestBehavior.opaque,
            onTap: () => onTap(index),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(
                    items[index].icon,
                    size: 24,
                    color:
                        active ? JoggieColors.lime : const Color(0xFF7D8390),
                  ),
                  if (index == 3 && cartItemCount > 0)
                    Positioned(
                      right: -6,
                      top: -4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4.5,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: JoggieColors.lime,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '$cartItemCount',
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            color: JoggieColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _ProfileSummaryTab extends StatelessWidget {
  const _ProfileSummaryTab({
    required this.profile,
    required this.onOpenDietCalculator,
    required this.onEditOnboarding,
  });

  final UserProfileState profile;
  final VoidCallback onOpenDietCalculator;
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
                _StatRow('BMI',
                    '${profile.bmi.toStringAsFixed(1)} (${profile.bmiCategory})'),
                _StatRow(
                    'BMR (Mifflin-St Jeor)', '${profile.bmr.round()} kcal/day'),
                _StatRow('TDEE (Maintenance)',
                    '${profile.tdee.round()} kcal/day'),
                _StatRow(
                    'Daily Target', '${profile.dailyCalorieGoal} kcal/day'),
                _StatRow('Goal & Split',
                    '${profile.goal.title} • ${profile.workoutDays} Days/wk'),
                _StatRow('Store Orders', '${profile.orders.length} placed'),
                _StatRow('Focus Area', profile.focusArea.label, isLast: true),
              ],
            ),
          ),
          const SizedBox(height: 18),
          PrimaryLimeButton(
            label: 'OPEN DIET & BMR CALCULATOR',
            onPressed: onOpenDietCalculator,
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: OutlinedButton(
              onPressed: onEditOnboarding,
              style: OutlinedButton.styleFrom(
                foregroundColor: JoggieColors.textPrimary,
                side: const BorderSide(color: JoggieColors.border),
                backgroundColor: Colors.white,
                textStyle: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.7,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text('UPDATE BODY DETAILS'),
            ),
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
