import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfile {
  const UserProfile({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.dob,
    required this.gender,
    required this.heightCm,
    required this.weightKg,
    required this.activityLevel,
    required this.dietPreference,
    required this.goal,
    required this.hasDiabetes,
    required this.hasHypertension,
    required this.allergies,
    required this.bmi,
    required this.bmr,
    required this.dailyCalories,
    required this.bmiCategory,
    required this.initialWeightKg,
    required this.initialBmi,
    required this.initialBmiCategory,
    required this.remindersEnabled,
    required this.breakfastReminderTime,
    required this.lunchReminderTime,
    required this.dinnerReminderTime,
    required this.weeklyReminderDay,
    required this.weeklyReminderTime,
    this.createdAt,
    this.updatedAt,
  });

  final String uid;
  final String fullName;
  final String email;
  final String dob;
  final String gender;
  final double heightCm;
  final double weightKg;
  final String activityLevel;
  final String dietPreference;
  final String goal;
  final bool hasDiabetes;
  final bool hasHypertension;
  final String allergies;
  final double bmi;
  final double bmr;
  final double dailyCalories;
  final String bmiCategory;
  final double initialWeightKg;
  final double initialBmi;
  final String initialBmiCategory;
  final bool remindersEnabled;
  final String breakfastReminderTime;
  final String lunchReminderTime;
  final String dinnerReminderTime;
  final String weeklyReminderDay;
  final String weeklyReminderTime;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  String get firstName {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) {
      return 'User';
    }
    return parts.first;
  }

  List<String> get healthConditions {
    final conditions = <String>[];
    if (hasDiabetes) {
      conditions.add('Diabetes');
    }
    if (hasHypertension) {
      conditions.add('Hypertension');
    }
    if (conditions.isEmpty) {
      conditions.add('No flagged conditions');
    }
    return conditions;
  }

  Map<String, dynamic> toFirestore() {
    return {
      'fullName': fullName,
      'email': email,
      'dob': dob,
      'gender': gender,
      'height': heightCm,
      'weight': weightKg,
      'activityLevel': activityLevel,
      'dietPreference': dietPreference,
      'goal': goal,
      'hasDiabetes': hasDiabetes,
      'hasHypertension': hasHypertension,
      'allergies': allergies,
      'bmi': bmi,
      'bmr': bmr,
      'dailyCalories': dailyCalories,
      'bmiCategory': bmiCategory,
      'initialWeightKg': initialWeightKg,
      'initialBmi': initialBmi,
      'initialBmiCategory': initialBmiCategory,
      'remindersEnabled': remindersEnabled,
      'breakfastReminderTime': breakfastReminderTime,
      'lunchReminderTime': lunchReminderTime,
      'dinnerReminderTime': dinnerReminderTime,
      'weeklyReminderDay': weeklyReminderDay,
      'weeklyReminderTime': weeklyReminderTime,
      'updatedAt': FieldValue.serverTimestamp(),
      'createdAt': createdAt == null
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(createdAt!),
    };
  }

  factory UserProfile.fromFirestore(String uid, Map<String, dynamic> data) {
    DateTime? parseTimestamp(dynamic value) {
      if (value is Timestamp) {
        return value.toDate();
      }
      return null;
    }

    return UserProfile(
      uid: uid,
      fullName: data['fullName'] as String? ?? '',
      email: data['email'] as String? ?? '',
      dob: data['dob'] as String? ?? '',
      gender: data['gender'] as String? ?? '',
      heightCm: (data['height'] as num?)?.toDouble() ?? 0,
      weightKg: (data['weight'] as num?)?.toDouble() ?? 0,
      activityLevel: data['activityLevel'] as String? ?? '',
      dietPreference: data['dietPreference'] as String? ?? '',
      goal: data['goal'] as String? ?? '',
      hasDiabetes: data['hasDiabetes'] as bool? ?? false,
      hasHypertension: data['hasHypertension'] as bool? ?? false,
      allergies: data['allergies'] as String? ?? '',
      bmi: (data['bmi'] as num?)?.toDouble() ?? 0,
      bmr: (data['bmr'] as num?)?.toDouble() ?? 0,
      dailyCalories: (data['dailyCalories'] as num?)?.toDouble() ?? 0,
      bmiCategory: data['bmiCategory'] as String? ?? 'Unknown',
      initialWeightKg:
          (data['initialWeightKg'] as num?)?.toDouble() ??
          (data['weight'] as num?)?.toDouble() ??
          0,
      initialBmi:
          (data['initialBmi'] as num?)?.toDouble() ??
          (data['bmi'] as num?)?.toDouble() ??
          0,
      initialBmiCategory:
          data['initialBmiCategory'] as String? ??
          data['bmiCategory'] as String? ??
          'Unknown',
      remindersEnabled: data['remindersEnabled'] as bool? ?? true,
      breakfastReminderTime:
          data['breakfastReminderTime'] as String? ?? '08:00',
      lunchReminderTime: data['lunchReminderTime'] as String? ?? '13:00',
      dinnerReminderTime: data['dinnerReminderTime'] as String? ?? '20:00',
      weeklyReminderDay: data['weeklyReminderDay'] as String? ?? 'SUN',
      weeklyReminderTime: data['weeklyReminderTime'] as String? ?? '19:00',
      createdAt: parseTimestamp(data['createdAt']),
      updatedAt: parseTimestamp(data['updatedAt']),
    );
  }

  UserProfile copyWith({
    String? uid,
    String? fullName,
    String? email,
    String? dob,
    String? gender,
    double? heightCm,
    double? weightKg,
    String? activityLevel,
    String? dietPreference,
    String? goal,
    bool? hasDiabetes,
    bool? hasHypertension,
    String? allergies,
    double? bmi,
    double? bmr,
    double? dailyCalories,
    String? bmiCategory,
    double? initialWeightKg,
    double? initialBmi,
    String? initialBmiCategory,
    bool? remindersEnabled,
    String? breakfastReminderTime,
    String? lunchReminderTime,
    String? dinnerReminderTime,
    String? weeklyReminderDay,
    String? weeklyReminderTime,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      uid: uid ?? this.uid,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      dob: dob ?? this.dob,
      gender: gender ?? this.gender,
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
      activityLevel: activityLevel ?? this.activityLevel,
      dietPreference: dietPreference ?? this.dietPreference,
      goal: goal ?? this.goal,
      hasDiabetes: hasDiabetes ?? this.hasDiabetes,
      hasHypertension: hasHypertension ?? this.hasHypertension,
      allergies: allergies ?? this.allergies,
      bmi: bmi ?? this.bmi,
      bmr: bmr ?? this.bmr,
      dailyCalories: dailyCalories ?? this.dailyCalories,
      bmiCategory: bmiCategory ?? this.bmiCategory,
      initialWeightKg: initialWeightKg ?? this.initialWeightKg,
      initialBmi: initialBmi ?? this.initialBmi,
      initialBmiCategory: initialBmiCategory ?? this.initialBmiCategory,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      breakfastReminderTime:
          breakfastReminderTime ?? this.breakfastReminderTime,
      lunchReminderTime: lunchReminderTime ?? this.lunchReminderTime,
      dinnerReminderTime: dinnerReminderTime ?? this.dinnerReminderTime,
      weeklyReminderDay: weeklyReminderDay ?? this.weeklyReminderDay,
      weeklyReminderTime: weeklyReminderTime ?? this.weeklyReminderTime,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
