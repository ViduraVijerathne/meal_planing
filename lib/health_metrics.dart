import 'package:flutter/material.dart';

double calculateBmi({required double heightCm, required double weightKg}) {
  if (heightCm <= 0 || weightKg <= 0) {
    return 0;
  }

  final heightM = heightCm / 100;
  return weightKg / (heightM * heightM);
}

String bmiCategory(double bmi) {
  if (bmi <= 0) {
    return 'Unknown';
  }
  if (bmi < 18.5) {
    return 'Underweight';
  }
  if (bmi < 25) {
    return 'Normal';
  }
  if (bmi < 30) {
    return 'Overweight';
  }
  return 'Obesity';
}

double calculateBmr({
  required double weightKg,
  required double heightCm,
  required int age,
  required String gender,
}) {
  final normalizedGender = gender.toLowerCase();

  if (normalizedGender == 'male') {
    return 10 * weightKg + 6.25 * heightCm - 5 * age + 5;
  }

  if (normalizedGender == 'female') {
    return 10 * weightKg + 6.25 * heightCm - 5 * age - 161;
  }

  return 10 * weightKg + 6.25 * heightCm - 5 * age - 78;
}

double activityMultiplier(String activityLevel) {
  switch (activityLevel) {
    case 'Sedentary':
      return 1.2;
    case 'Lightly Active':
      return 1.375;
    case 'Moderately Active':
      return 1.55;
    case 'Very Active':
      return 1.725;
    default:
      return 1.2;
  }
}

double recommendedCalories({
  required double bmr,
  required String activityLevel,
  required String goal,
}) {
  final maintenanceCalories = bmr * activityMultiplier(activityLevel);

  switch (goal) {
    case 'Weight Loss':
      return maintenanceCalories - 350;
    case 'Weight Gain':
      return maintenanceCalories + 300;
    default:
      return maintenanceCalories;
  }
}

DateTime? tryParseIsoDate(String value) {
  try {
    return DateTime.parse(value);
  } catch (_) {
    return null;
  }
}

int calculateAge(DateTime dob, {DateTime? today}) {
  final now = today ?? DateTime.now();
  var age = now.year - dob.year;
  final hadBirthdayThisYear =
      now.month > dob.month || (now.month == dob.month && now.day >= dob.day);

  if (!hadBirthdayThisYear) {
    age--;
  }

  return age < 0 ? 0 : age;
}

String formatNumber(double value, {int fractionDigits = 1}) {
  return value.toStringAsFixed(fractionDigits);
}

String formatProfileDate(String value) {
  final parsed = tryParseIsoDate(value);
  if (parsed == null) {
    return value;
  }

  const monthNames = <String>[
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  return '${monthNames[parsed.month - 1]} ${parsed.day}, ${parsed.year}';
}

Color bmiCategoryColor(String category) {
  switch (category) {
    case 'Normal':
      return const Color(0xFF14D65D);
    case 'Underweight':
      return const Color(0xFFFFC044);
    case 'Overweight':
      return const Color(0xFFFF8D41);
    case 'Obesity':
      return const Color(0xFFFF5A5F);
    default:
      return const Color(0xFFB9C2CE);
  }
}
