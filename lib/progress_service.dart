import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'health_metrics.dart';
import 'meal_log_service.dart';
import 'user_profile.dart';
import 'user_profile_service.dart';
import 'weight_log.dart';

class ProgressService {
  ProgressService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    UserProfileService? userProfileService,
  }) : _auth = auth ?? FirebaseAuth.instance,
       _firestore = firestore ?? FirebaseFirestore.instance,
       _userProfileService = userProfileService ?? UserProfileService();

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final UserProfileService _userProfileService;

  CollectionReference<Map<String, dynamic>> _weightLogs(String uid) {
    return _firestore.collection('users').doc(uid).collection('weight_logs');
  }

  Stream<List<WeightLog>> watchWeightHistory({int limit = 8}) {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      return Stream.value(const <WeightLog>[]);
    }

    return _weightLogs(uid)
        .orderBy('loggedDate', descending: true)
        .limit(limit)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => WeightLog.fromFirestore(doc.id, doc.data()))
              .toList(),
        );
  }

  Future<void> addWeightEntry({
    required UserProfile profile,
    required double weightKg,
    DateTime? loggedDate,
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw StateError('No authenticated user');
    }

    final date = loggedDate ?? DateTime.now();
    final bmi = calculateBmi(heightCm: profile.heightCm, weightKg: weightKg);
    final bmiLabel = bmiCategory(bmi);
    final dateKey = formatDateKey(date);

    final log = WeightLog(
      id: dateKey,
      weightKg: weightKg,
      bmi: bmi,
      bmiCategory: bmiLabel,
      loggedDate: date,
    );

    await _weightLogs(
      uid,
    ).doc(log.id).set(log.toFirestore(), SetOptions(merge: true));

    final updatedProfile = profile.copyWith(
      weightKg: weightKg,
      bmi: bmi,
      bmiCategory: bmiLabel,
    );

    await _userProfileService.saveProfile(updatedProfile);
  }

  Future<void> switchToMaintenance(UserProfile profile) async {
    final maintenanceCalories = recommendedCalories(
      bmr: profile.bmr,
      activityLevel: profile.activityLevel,
      goal: 'Maintenance',
    );

    await _userProfileService.saveProfile(
      profile.copyWith(goal: 'Maintenance', dailyCalories: maintenanceCalories),
    );
  }
}
