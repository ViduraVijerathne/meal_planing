import 'package:cloud_firestore/cloud_firestore.dart';

class WeightLog {
  const WeightLog({
    required this.id,
    required this.weightKg,
    required this.bmi,
    required this.bmiCategory,
    required this.loggedDate,
    this.createdAt,
  });

  final String id;
  final double weightKg;
  final double bmi;
  final String bmiCategory;
  final DateTime loggedDate;
  final DateTime? createdAt;

  Map<String, dynamic> toFirestore() {
    return {
      'weightKg': weightKg,
      'bmi': bmi,
      'bmiCategory': bmiCategory,
      'loggedDate': Timestamp.fromDate(loggedDate),
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  factory WeightLog.fromFirestore(String id, Map<String, dynamic> data) {
    final loggedDateValue = data['loggedDate'];
    final createdAtValue = data['createdAt'];

    return WeightLog(
      id: id,
      weightKg: (data['weightKg'] as num?)?.toDouble() ?? 0,
      bmi: (data['bmi'] as num?)?.toDouble() ?? 0,
      bmiCategory: data['bmiCategory'] as String? ?? 'Unknown',
      loggedDate: loggedDateValue is Timestamp
          ? loggedDateValue.toDate()
          : DateTime.now(),
      createdAt: createdAtValue is Timestamp ? createdAtValue.toDate() : null,
    );
  }
}
