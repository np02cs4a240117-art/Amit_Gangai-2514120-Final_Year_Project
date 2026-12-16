import 'package:flutter/material.dart';
import '../models/user_profile.dart';
import '../theme/joggie_theme.dart';

/// Frame 08 — Personalised weekly workout plan.
class WeeklyWorkoutPlanScreen extends StatefulWidget {
  const WeeklyWorkoutPlanScreen({super.key});

  @override
  State<WeeklyWorkoutPlanScreen> createState() =>
      _WeeklyWorkoutPlanScreenState();
}

class _WeeklyWorkoutPlanScreenState extends State<WeeklyWorkoutPlanScreen> {
  static const _trainingDayOrder = [0, 2, 4, 5, 1, 3];

  int _selectedDayIndex = DateTime.now().weekday - 1;
  int _weekOffset = 0;

  DateTime _dateForDay(int dayIndex) {
    final today = DateTime.now();
    final monday = DateTime(today.year, today.month, today.day)
        .subtract(Duration(days: today.weekday - 1))
        .add(Duration(days: 7 * _weekOffset));
    return monday.add(Duration(days: dayIndex));
  }

  List<int> _trainingDays(int workoutDays) =>
      _trainingDayOrder.take(workoutDays.clamp(1, 6)).toList();

  BodyFocusArea _focusForDay(
    int dayIndex,
    BodyFocusArea primaryFocus,
    List<int> trainingDays,
  ) {
    final workoutNumber = trainingDays.indexOf(dayIndex);
    const additionalFocusAreas = [
      BodyFocusArea.legs,
      BodyFocusArea.back,
      BodyFocusArea.arms,
      BodyFocusArea.stomach,
      BodyFocusArea.chest,
    ];
    if (workoutNumber <= 0) return primaryFocus;
    return additionalFocusAreas[
        (workoutNumber - 1) % additionalFocusAreas.length];
  }

  _WorkoutRoutine _routineFor(BodyFocusArea focusArea) {
    switch (focusArea) {
      case BodyFocusArea.chest:
        return const _WorkoutRoutine(
          title: 'CHEST & TRICEPS',
          exercises: [
            _WorkoutExercise('Barbell Bench Press', '3 Sets x 12 Reps',
                Icons.fitness_center_rounded),
            _WorkoutExercise('Incline Dumbbell Press', '3 Sets x 12 Reps',
                Icons.sports_gymnastics_rounded),
            _WorkoutExercise(
                'Cable Fly', '3 Sets x 15 Reps', Icons.cable_rounded),
            _WorkoutExercise('Triceps Rope Pushdown', '4 Sets x 12 Reps',
                Icons.arrow_downward_rounded),
          ],
        );
      case BodyFocusArea.arms:
        return const _WorkoutRoutine(
          title: 'ARMS & BICEPS',
          exercises: [
            _WorkoutExercise('Dumbbell Bicep Curl', '3 Sets x 12 Reps',
                Icons.fitness_center_rounded),
            _WorkoutExercise('Hammer Curl', '3 Sets x 12 Reps',
                Icons.sports_gymnastics_rounded),
            _WorkoutExercise('Triceps Rope Pushdown', '3 Sets x 15 Reps',
                Icons.arrow_downward_rounded),
            _WorkoutExercise(
                'Cable Curl', '3 Sets x 12 Reps', Icons.cable_rounded),
          ],
        );
      case BodyFocusArea.back:
        return const _WorkoutRoutine(
          title: 'BACK & BICEPS',
          exercises: [
            _WorkoutExercise('Lat Pulldown', '3 Sets x 12 Reps',
                Icons.fitness_center_rounded),
            _WorkoutExercise(
                'Seated Cable Row', '3 Sets x 12 Reps', Icons.cable_rounded),
            _WorkoutExercise('Single-arm Dumbbell Row', '3 Sets x 10 Reps',
                Icons.sports_gymnastics_rounded),
            _WorkoutExercise(
                'Face Pull', '3 Sets x 15 Reps', Icons.arrow_downward_rounded),
          ],
        );
      case BodyFocusArea.stomach:
        return const _WorkoutRoutine(
          title: 'CORE & ABS',
          exercises: [
            _WorkoutExercise(
                'Plank', '3 Sets x 45 Seconds', Icons.fitness_center_rounded),
            _WorkoutExercise(
                'Cable Crunch', '3 Sets x 15 Reps', Icons.cable_rounded),
            _WorkoutExercise('Russian Twists', '3 Sets x 20 Reps',
                Icons.sports_gymnastics_rounded),
            _WorkoutExercise('Hanging Knee Raise', '3 Sets x 12 Reps',
                Icons.arrow_upward_rounded),
          ],
        );
      case BodyFocusArea.legs:
        return const _WorkoutRoutine(
          title: 'LEGS & GLUTES',
          exercises: [
            _WorkoutExercise('Barbell Squat', '4 Sets x 10 Reps',
                Icons.fitness_center_rounded),
            _WorkoutExercise('Leg Press', '3 Sets x 12 Reps',
                Icons.sports_gymnastics_rounded),
            _WorkoutExercise(
                'Romanian Deadlift', '3 Sets x 10 Reps', Icons.cable_rounded),
            _WorkoutExercise('Standing Calf Raise', '3 Sets x 15 Reps',
                Icons.arrow_upward_rounded),
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = JoggieStateScope.of(context);
    final trainingDays = _trainingDays(profile.workoutDays);
    final isTrainingDay = trainingDays.contains(_selectedDayIndex);
    final focusArea =
        _focusForDay(_selectedDayIndex, profile.focusArea, trainingDays);
    final routine = isTrainingDay ? _routineFor(focusArea) : null;
    final selectedDate = _dateForDay(_selectedDayIndex);

    return Scaffold(
      backgroundColor: JoggieColors.surfaceAlt,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 900;
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                isWide ? 36 : 20,
                28,
                isWide ? 36 : 20,
                120,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1180),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _PlanPageHeader(
                        weekOffset: _weekOffset,
                        onPreviousWeek: () => setState(() {
                          _weekOffset--;
                          _selectedDayIndex = 0;
                        }),
                        onNextWeek: () => setState(() {
                          _weekOffset++;
                          _selectedDayIndex = 0;
                        }),
                        onThisWeek: () => setState(() {
                          _weekOffset = 0;
                          _selectedDayIndex = DateTime.now().weekday - 1;
                        }),
                      ),
                      const SizedBox(height: 24),
                      _WeekCalendar(
                        selectedDayIndex: _selectedDayIndex,
                        trainingDays: trainingDays,
                        dateForDay: _dateForDay,
                        onSelectDay: (index) =>
                            setState(() => _selectedDayIndex = index),
                      ),
                      const SizedBox(height: 22),
                      if (isWide)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 7,
                              child: _DayWorkoutPanel(
                                weekday: _weekdayLabels[_selectedDayIndex],
                                date: selectedDate,
                                routine: routine,
                                isTrainingDay: isTrainingDay,
                                onStartWorkout: () =>
                                    _showWorkoutReady(context, routine),
                              ),
                            ),
                            const SizedBox(width: 20),
                            Expanded(
                              flex: 3,
                              child: _WeeklySummaryPanel(
                                trainingDays: trainingDays,
                                dateForDay: _dateForDay,
                                profile: profile,
                              ),
                            ),
                          ],
                        )
                      else ...[
                        _DayWorkoutPanel(
                          weekday: _weekdayLabels[_selectedDayIndex],
                          date: selectedDate,
                          routine: routine,
                          isTrainingDay: isTrainingDay,
                          onStartWorkout: () =>
                              _showWorkoutReady(context, routine),
                        ),
                        const SizedBox(height: 16),
                        _WeeklySummaryPanel(
                          trainingDays: trainingDays,
                          dateForDay: _dateForDay,
                          profile: profile,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _showWorkoutReady(BuildContext context, _WorkoutRoutine? routine) {
    if (routine == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${routine.title} workout is ready.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

class _PlanPageHeader extends StatelessWidget {
  const _PlanPageHeader({
    required this.weekOffset,
    required this.onPreviousWeek,
    required this.onNextWeek,
    required this.onThisWeek,
  });

  final int weekOffset;
  final VoidCallback onPreviousWeek;
  final VoidCallback onNextWeek;
  final VoidCallback onThisWeek;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: JoggieColors.lime,
            borderRadius: BorderRadius.circular(15),
          ),
          child: const Icon(
            Icons.calendar_month_rounded,
            color: JoggieColors.textPrimary,
          ),
        ),
        const SizedBox(width: 14),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'YOUR WEEKLY PLAN',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                  color: JoggieColors.textPrimary,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'A training schedule built around your goals.',
                style: TextStyle(
                  fontSize: 13,
                  color: JoggieColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Previous week',
          onPressed: onPreviousWeek,
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        OutlinedButton.icon(
          onPressed: onThisWeek,
          icon: const Icon(Icons.today_rounded, size: 17),
          label: Text(weekOffset == 0 ? 'THIS WEEK' : 'BACK TO THIS WEEK'),
          style: OutlinedButton.styleFrom(
            foregroundColor: JoggieColors.textPrimary,
            side: const BorderSide(color: JoggieColors.border),
            textStyle: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.2,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        IconButton(
          tooltip: 'Next week',
          onPressed: onNextWeek,
          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ],
    );
  }
}

class _WeekCalendar extends StatelessWidget {
  const _WeekCalendar({
    required this.selectedDayIndex,
    required this.trainingDays,
    required this.dateForDay,
    required this.onSelectDay,
  });

  final int selectedDayIndex;
  final List<int> trainingDays;
  final DateTime Function(int) dateForDay;
  final ValueChanged<int> onSelectDay;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: JoggieColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'YOUR SCHEDULE',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.9,
                    color: JoggieColors.textPrimary,
                  ),
                ),
              ),
              Text(
                '${trainingDays.length} TRAINING DAYS',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                  color: JoggieColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final spacing = constraints.maxWidth >= 650 ? 10.0 : 6.0;
              return Row(
                children: List.generate(7, (index) {
                  final selected = selectedDayIndex == index;
                  final date = dateForDay(index);
                  final hasWorkout = trainingDays.contains(index);
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: index == 6 ? 0 : spacing),
                      child: Semantics(
                        button: true,
                        selected: selected,
                        label:
                            '${_weekdayLabels[index]} ${date.day}${hasWorkout ? ', workout planned' : ', recovery day'}',
                        child: Material(
                          color: selected
                              ? JoggieColors.dark
                              : JoggieColors.surface,
                          borderRadius: BorderRadius.circular(15),
                          child: InkWell(
                            key: ValueKey('plan-day-$index'),
                            borderRadius: BorderRadius.circular(15),
                            onTap: () => onSelectDay(index),
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: constraints.maxWidth >= 650 ? 15 : 12,
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    _weekdayLabels[index],
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.4,
                                      color: selected
                                          ? Colors.white70
                                          : JoggieColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    '${date.day}',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w900,
                                      color: selected
                                          ? Colors.white
                                          : JoggieColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    width: 5,
                                    height: 5,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: hasWorkout
                                          ? (selected
                                              ? JoggieColors.lime
                                              : JoggieColors.limePressed)
                                          : (selected
                                              ? Colors.white24
                                              : JoggieColors.border),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _DayWorkoutPanel extends StatelessWidget {
  const _DayWorkoutPanel({
    required this.weekday,
    required this.date,
    required this.routine,
    required this.isTrainingDay,
    required this.onStartWorkout,
  });

  final String weekday;
  final DateTime date;
  final _WorkoutRoutine? routine;
  final bool isTrainingDay;
  final VoidCallback onStartWorkout;

  @override
  Widget build(BuildContext context) {
    final exercises = routine?.exercises ?? const <_WorkoutExercise>[];
    final durationMinutes = exercises.length * 12;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: JoggieColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isTrainingDay
                          ? '$weekday · ${routine!.title}'
                          : '$weekday · RECOVERY',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.25,
                        color: JoggieColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${_monthNames[date.month - 1]} ${date.day}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: JoggieColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (isTrainingDay)
                Text(
                  '${exercises.length} exercises · $durationMinutes min',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: JoggieColors.textSecondary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (isTrainingDay)
            ...exercises.indexed.map(
              (entry) => Padding(
                padding: EdgeInsets.only(
                  bottom: entry.$1 == exercises.length - 1 ? 0 : 9,
                ),
                child: _ExercisePlanTile(
                  exercise: entry.$2,
                  number: entry.$1 + 1,
                ),
              ),
            )
          else
            const _RecoveryDayCard(),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: isTrainingDay ? onStartWorkout : null,
              icon: Icon(
                isTrainingDay
                    ? Icons.play_arrow_rounded
                    : Icons.self_improvement_rounded,
                size: 19,
              ),
              label: Text(isTrainingDay ? 'START WORKOUT' : 'RECOVERY DAY'),
              style: ElevatedButton.styleFrom(
                backgroundColor: JoggieColors.lime,
                foregroundColor: JoggieColors.textPrimary,
                disabledBackgroundColor: JoggieColors.surface,
                disabledForegroundColor: JoggieColors.textMuted,
                elevation: 0,
                textStyle: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.7,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExercisePlanTile extends StatelessWidget {
  const _ExercisePlanTile({
    required this.exercise,
    required this.number,
  });

  final _WorkoutExercise exercise;
  final int number;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: JoggieColors.surface,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: JoggieColors.limeSoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              exercise.icon,
              color: JoggieColors.textPrimary,
              size: 22,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  exercise.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: JoggieColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  exercise.details,
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: JoggieColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            number.toString().padLeft(2, '0'),
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: JoggieColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _RecoveryDayCard extends StatelessWidget {
  const _RecoveryDayCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 26),
      decoration: BoxDecoration(
        color: JoggieColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.spa_rounded,
            size: 30,
            color: JoggieColors.limePressed,
          ),
          SizedBox(height: 8),
          Text(
            'Take a well-earned rest',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: JoggieColors.textPrimary,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Recovery helps your body get stronger.',
            style: TextStyle(
              fontSize: 12,
              color: JoggieColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _WeeklySummaryPanel extends StatelessWidget {
  const _WeeklySummaryPanel({
    required this.trainingDays,
    required this.dateForDay,
    required this.profile,
  });

  final List<int> trainingDays;
  final DateTime Function(int) dateForDay;
  final UserProfileState profile;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: JoggieColors.darkCard,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'YOUR WEEKLY GOAL',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
              color: JoggieColors.lime,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '${trainingDays.length} DAYS',
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            '${profile.experience.label} · ${profile.goal.title}',
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFFA1A7B3),
            ),
          ),
          const SizedBox(height: 20),
          const Divider(color: Color(0xFF353840), height: 1),
          const SizedBox(height: 18),
          const Text(
            'TRAINING DAYS',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
              color: Color(0xFFA1A7B3),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: trainingDays.map((dayIndex) {
              final date = dateForDay(dayIndex);
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF282B32),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${_weekdayLabels[dayIndex]} ${date.day}',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              const Icon(
                Icons.access_time_rounded,
                size: 17,
                color: JoggieColors.lime,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'About ${trainingDays.length * 48} min of training this week',
                  style: const TextStyle(
                    fontSize: 11,
                    height: 1.4,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WorkoutRoutine {
  const _WorkoutRoutine({required this.title, required this.exercises});

  final String title;
  final List<_WorkoutExercise> exercises;
}

class _WorkoutExercise {
  const _WorkoutExercise(this.name, this.details, this.icon);

  final String name;
  final String details;
  final IconData icon;
}

const _weekdayLabels = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
const _monthNames = [
  'JAN',
  'FEB',
  'MAR',
  'APR',
  'MAY',
  'JUN',
  'JUL',
  'AUG',
  'SEP',
  'OCT',
  'NOV',
  'DEC',
];
