import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:joggie_fitness/main.dart';
import 'package:joggie_fitness/models/nutrition_models.dart';
import 'package:joggie_fitness/models/user_profile.dart';
import 'package:joggie_fitness/screens/diet_calculator_screen.dart';
import 'package:joggie_fitness/screens/food_logging_screen.dart';
import 'package:joggie_fitness/screens/gym_store_screen.dart';
import 'package:joggie_fitness/screens/home_dashboard_screen.dart';
import 'package:joggie_fitness/screens/weekly_workout_plan_screen.dart';

void main() {
  group('UserProfileState calculations', () {
    test('calculates Mifflin-St Jeor BMR and daily calorie goal accurately',
        () {
      final state = UserProfileState();
      // Default: Male, 23 yrs, 171 cm, 82 kg, 4 workout days, Muscle Gain
      // BMR = (10*82) + (6.25*171) - (5*23) + 5 = 820 + 1068.75 - 115 + 5 = 1778.75
      expect(state.bmr, closeTo(1778.75, 0.01));
      // TDEE = 1778.75 * 1.55 = 2757.0625; Muscle Gain + 250 = 3007
      expect(state.dailyCalorieGoal, 3007);

      state.setGoal(FitnessGoal.weightLoss);
      expect(state.dailyCalorieGoal, 2307);
    });
  });

  group('LocalFoodParser sample nutrition data', () {
    test('parses Nepalese meal sentence into calories and macros', () {
      final items =
          LocalFoodParser.parseSentence('2 plates of bhat and 1 bowl of daal');
      expect(items.length, 2);
      expect(items[0].name, 'Steamed Rice (Bhat)');
      expect(items[0].calories, 560);
      expect(items[1].name, 'Lentil Soup (Daal)');
      expect(items[1].calories, 185);
      expect(items[1].protein, 11.0);
    });

    test('parses momo and chiya quantities accurately', () {
      final items =
          LocalFoodParser.parseSentence('6 pcs momo and 1 cup chiya');
      expect(items.length, 2);
      expect(items[0].calories, 312);
      expect(items[1].calories, 95);
    });
  });

  group('Joggie onboarding flow', () {
    testWidgets('navigates from Welcome through onboarding to Home Dashboard',
        (WidgetTester tester) async {
      await tester.pumpWidget(const JoggieApp());

      // Frame 01: Welcome
      expect(find.text('JOGGIE'), findsOneWidget);
      expect(find.textContaining('YOUR FITNESS'), findsOneWidget);
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      // Frame 02: Sign In
      expect(find.text('WELCOME BACK'), findsOneWidget);
      await tester.tap(find.text('SIGN IN').last);
      await tester.pumpAndSettle();

      // Frame 03: Gender & Age
      expect(find.textContaining('SELECT YOUR GENDER'), findsOneWidget);
      await tester.tap(find.text('22'));
      await tester.pump();
      expect(find.text('22'), findsWidgets);
      await tester.tap(find.text('CONTINUE'));
      await tester.pumpAndSettle();

      // Frame 04: Height & Weight
      expect(find.text('ENTER HEIGHT & WEIGHT'), findsOneWidget);
      await tester.tap(find.text('CONTINUE'));
      await tester.pumpAndSettle();

      // Frame 05: Goal & Workout Days
      expect(find.text('CHOOSE YOUR GOAL'), findsOneWidget);
      await tester.tap(find.text('CONTINUE'));
      await tester.pumpAndSettle();

      // Frame 06: Body Focus Area
      expect(find.text('BODY FOCUS AREA'), findsOneWidget);
      await tester.tap(find.text('Arms'));
      await tester.pump();
      expect(find.text('ARMS - SELECTED'), findsOneWidget);
      await tester.tap(find.text('CONTINUE'));
      await tester.pumpAndSettle();

      // Frame 07: Home Dashboard
      expect(find.text('HI, AMIT'), findsOneWidget);
      expect(find.text('DAILY CALORIE GOAL'), findsOneWidget);
      expect(find.text('ARMS & BICEP BLAST'), findsOneWidget);
    });
  });

  testWidgets('weekly workout plan shows tailored training and recovery days',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final profile = UserProfileState();
    await tester.pumpWidget(
      JoggieStateScope(
        state: profile,
        child: const MaterialApp(home: WeeklyWorkoutPlanScreen()),
      ),
    );
    expect(find.text('YOUR WEEKLY GOAL'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('plan-day-0')));
    await tester.pumpAndSettle();
    expect(find.text('MON · CHEST & TRICEPS'), findsOneWidget);
    expect(find.text('Barbell Bench Press'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('plan-day-1')));
    await tester.pumpAndSettle();
    expect(find.text('TUE · RECOVERY'), findsOneWidget);
    expect(find.text('Take a well-earned rest'), findsOneWidget);

    profile.dispose();
  });

  testWidgets('diet calculator displays live BMR, TDEE, and goal updates',
      (WidgetTester tester) async {
    final profile = UserProfileState();
    await tester.pumpWidget(
      JoggieStateScope(
        state: profile,
        child: const MaterialApp(home: DietCalculatorScreen()),
      ),
    );

    expect(find.text('DIET & BMR CALCULATOR'), findsOneWidget);
    expect(find.text('1,779 kcal'), findsOneWidget);
    expect(find.text('2,757 kcal'), findsOneWidget);
    expect(find.text('3,007'), findsOneWidget);

    // Switch goal to Weight Loss and verify calorie goal updates to 2,307
    await tester.ensureVisible(find.text('Weight Loss'));
    await tester.tap(find.text('Weight Loss'));
    await tester.pumpAndSettle();
    expect(find.text('2,307'), findsOneWidget);

    profile.dispose();
  });

  testWidgets('food logging screen parses typed meals and updates totals',
      (WidgetTester tester) async {
    final profile = UserProfileState();
    final initialCalories = profile.consumedCalories;

    await tester.pumpWidget(
      JoggieStateScope(
        state: profile,
        child: const MaterialApp(home: FoodLoggingScreen()),
      ),
    );

    expect(find.text('FOOD & MACRO LOGGER'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('food-sentence-input')),
      '2 plates bhat and 1 bowl daal',
    );
    await tester.pumpAndSettle();

    expect(find.text('DETECTED NUTRITION'), findsOneWidget);
    expect(find.text('745 kcal'), findsOneWidget);

    await tester.ensureVisible(find.text('LOG LUNCH • +745 KCAL'));
    await tester.tap(find.text('LOG LUNCH • +745 KCAL'));
    await tester.pumpAndSettle();

    expect(profile.consumedCalories, initialCalories + 745);

    profile.dispose();
  });

  testWidgets('gym store navigates from product list to details and cart',
      (WidgetTester tester) async {
    final profile = UserProfileState();
    await tester.pumpWidget(
      JoggieStateScope(
        state: profile,
        child: const MaterialApp(home: GymStoreScreen()),
      ),
    );

    expect(find.text('JOGGIE GYM STORE'), findsOneWidget);

    // Open product detail page
    await tester.ensureVisible(
      find.byKey(const ValueKey('store-product-whey-isolate')),
    );
    await tester.tap(
      find.byKey(const ValueKey('store-product-whey-isolate')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Joggie Pro Whey Isolate'), findsOneWidget);
    await tester.tap(find.textContaining('ADD TO CART'));
    await tester.pumpAndSettle();

    // Open cart screen via snackbar action
    await tester.tap(find.text('OPEN CART'));
    await tester.pumpAndSettle();

    expect(find.text('MY GYM CART'), findsOneWidget);
    expect(find.text('Joggie Pro Whey Isolate'), findsOneWidget);

    // Place order and verify delivery timeline sheet
    await tester.tap(find.textContaining('PLACE ORDER'));
    await tester.pumpAndSettle();

    expect(find.text('ORDER PLACED SUCCESSFULLY!'), findsOneWidget);
    expect(find.text('ORDER DELIVERY TIMELINE'), findsOneWidget);
    expect(profile.cartItemCount, 0);
    expect(profile.orders.length, 1);

    profile.dispose();
  });

  testWidgets('home dashboard connects diet calculator, food logger, and store',
      (WidgetTester tester) async {
    final profile = UserProfileState();
    await tester.pumpWidget(
      JoggieStateScope(
        state: profile,
        child: const MaterialApp(home: HomeDashboardScreen()),
      ),
    );

    // Switch to Nutrition tab (Food Logger)
    await tester.tap(find.byKey(const ValueKey('bottom-nav-2')));
    await tester.pumpAndSettle();
    expect(find.text('FOOD & MACRO LOGGER'), findsOneWidget);

    // Switch to Store tab (Gym Store)
    await tester.tap(find.byKey(const ValueKey('bottom-nav-3')));
    await tester.pumpAndSettle();
    expect(find.text('JOGGIE GYM STORE'), findsOneWidget);

    // Switch back to Home and open Diet Calculator
    await tester.tap(find.byKey(const ValueKey('bottom-nav-0')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('home-open-diet-calc')));
    await tester.pumpAndSettle();
    expect(find.text('DIET & BMR CALCULATOR'), findsOneWidget);

    profile.dispose();
  });
}
