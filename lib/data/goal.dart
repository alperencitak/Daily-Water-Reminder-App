import 'models.dart';

/// Millilitres per kilogram for each activity level.
enum Activity {
  calm(30),
  moving(32),
  light(34),
  hard(36);

  const Activity(this.mlPerKg);

  final int mlPerKg;
}

/// The rule of thumb overshoots for heavy people, so it stops at four litres.
int recommendedGoal(num kg, Activity activity) =>
    ((kg * activity.mlPerKg / 50).round() * 50).clamp(minGoalMl, 4000);

const lbPerKg = 2.20462;
