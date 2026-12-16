import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:joggie_fitness/main.dart';
import 'package:joggie_fitness/models/user_profile.dart';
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
}
