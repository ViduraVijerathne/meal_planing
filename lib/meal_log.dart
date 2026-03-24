import 'package:cloud_firestore/cloud_firestore.dart';

class MealLog {
  const MealLog({
    required this.id,
    required this.mealType,
    required this.mealTitle,
    required this.calories,
    required this.proteinGrams,
    required this.carbsGrams,
    required this.fatGrams,
    required this.portionSize,
    required this.tags,
    required this.dateKey,
    required this.seasonalPick,
    this.selectedAt,
  });

  final String id;
  final String mealType;
  final String mealTitle;
  final int calories;
  final double proteinGrams;
  final double carbsGrams;
  final double fatGrams;
  final String portionSize;
  final List<String> tags;
  final String dateKey;
  final bool seasonalPick;
  final DateTime? selectedAt;

  Map<String, dynamic> toFirestore() {
    return {
      'mealType': mealType,
      'mealTitle': mealTitle,
      'calories': calories,
      'proteinGrams': proteinGrams,
      'carbsGrams': carbsGrams,
      'fatGrams': fatGrams,
      'portionSize': portionSize,
      'tags': tags,
      'dateKey': dateKey,
      'seasonalPick': seasonalPick,
      'selectedAt': FieldValue.serverTimestamp(),
    };
  }

  factory MealLog.fromFirestore(String id, Map<String, dynamic> data) {
    return MealLog(
      id: id,
      mealType: data['mealType'] as String? ?? '',
      mealTitle: data['mealTitle'] as String? ?? '',
      calories: (data['calories'] as num?)?.toInt() ?? 0,
      proteinGrams: (data['proteinGrams'] as num?)?.toDouble() ?? 0,
      carbsGrams: (data['carbsGrams'] as num?)?.toDouble() ?? 0,
      fatGrams: (data['fatGrams'] as num?)?.toDouble() ?? 0,
      portionSize: data['portionSize'] as String? ?? '',
      tags: (data['tags'] as List<dynamic>? ?? const [])
          .map((item) => item.toString())
          .toList(),
      dateKey: data['dateKey'] as String? ?? '',
      seasonalPick: data['seasonalPick'] as bool? ?? false,
      selectedAt: data['selectedAt'] is Timestamp
          ? (data['selectedAt'] as Timestamp).toDate()
          : null,
    );
  }
}
