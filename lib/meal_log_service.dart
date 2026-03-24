import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'meal_log.dart';

class MealLogService {
  MealLogService({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  String todayKey() => formatDateKey(DateTime.now());

  String documentId({required String mealType, required String dateKey}) {
    return '${dateKey}_$mealType';
  }

  Future<void> saveMealLog(MealLog mealLog) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw StateError('No authenticated user');
    }

    await _firestore
        .collection('users')
        .doc(uid)
        .collection('meal_logs')
        .doc(mealLog.id)
        .set(mealLog.toFirestore(), SetOptions(merge: true));
  }

  Stream<Map<String, MealLog>> watchTodayLogs() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      return Stream.value(const <String, MealLog>{});
    }

    final today = todayKey();

    return _firestore
        .collection('users')
        .doc(uid)
        .collection('meal_logs')
        .where('dateKey', isEqualTo: today)
        .snapshots()
        .map((snapshot) {
          final result = <String, MealLog>{};
          for (final doc in snapshot.docs) {
            final mealLog = MealLog.fromFirestore(doc.id, doc.data());
            result[mealLog.mealType] = mealLog;
          }
          return result;
        });
  }

  Stream<List<MealLog>> watchRecentLogs({int days = 7}) {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      return Stream.value(const <MealLog>[]);
    }

    final now = DateTime.now();
    final start = now.subtract(Duration(days: days - 1));
    final startKey = formatDateKey(start);
    final endKey = formatDateKey(now);

    return _firestore
        .collection('users')
        .doc(uid)
        .collection('meal_logs')
        .where('dateKey', isGreaterThanOrEqualTo: startKey)
        .where('dateKey', isLessThanOrEqualTo: endKey)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs
                  .map((doc) => MealLog.fromFirestore(doc.id, doc.data()))
                  .toList()
                ..sort((a, b) {
                  final dateCompare = a.dateKey.compareTo(b.dateKey);
                  if (dateCompare != 0) {
                    return dateCompare;
                  }
                  return a.mealType.compareTo(b.mealType);
                }),
        );
  }
}

String formatDateKey(DateTime date) {
  final year = date.year.toString();
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}
