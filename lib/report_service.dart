import 'meal_log.dart';
import 'meal_log_service.dart';
import 'user_profile.dart';

class ReportService {
  const ReportService();

  MacroTargets macroTargets(UserProfile profile) {
    final calories = profile.dailyCalories;
    final proteinTarget = (calories * 0.25) / 4;
    final carbTarget = (calories * 0.50) / 4;
    final fatTarget = (calories * 0.25) / 9;

    return MacroTargets(
      calories: calories,
      proteinGrams: proteinTarget,
      carbsGrams: carbTarget,
      fatGrams: fatTarget,
    );
  }

  DailyReportSummary buildSummary({
    required UserProfile profile,
    required List<MealLog> recentLogs,
  }) {
    final todayKey = formatDateKey(DateTime.now());
    final todayLogs = recentLogs
        .where((log) => log.dateKey == todayKey)
        .toList();
    final weeklyLogs = recentLogs;
    final targets = macroTargets(profile);

    final todayTotals = _totalsFromLogs(todayLogs);
    final weeklyByDate = <String, MacroTotals>{};
    for (final log in weeklyLogs) {
      final previous = weeklyByDate[log.dateKey] ?? const MacroTotals.zero();
      weeklyByDate[log.dateKey] = previous.addLog(log);
    }

    final dailyAverages = weeklyByDate.isEmpty
        ? const MacroTotals.zero()
        : weeklyByDate.values
              .reduce((a, b) => a + b)
              .divide(weeklyByDate.length);

    final gapItems = _buildGapItems(targets: targets, totals: todayTotals);
    final suggestions = _buildSuggestedFoods(profile: profile, gaps: gapItems);

    return DailyReportSummary(
      targets: targets,
      todayTotals: todayTotals,
      weeklyAverageTotals: dailyAverages,
      mealsLoggedToday: todayLogs.length,
      weeklyDaysTracked: weeklyByDate.length,
      gapItems: gapItems,
      suggestions: suggestions,
      insightMessage: _buildInsightMessage(
        todayTotals: todayTotals,
        targets: targets,
        gapItems: gapItems,
      ),
    );
  }

  List<GapItem> _buildGapItems({
    required MacroTargets targets,
    required MacroTotals totals,
  }) {
    final candidates = <GapItem?>[
      _gapForMetric(
        label: 'Calories',
        consumed: totals.calories.toDouble(),
        target: targets.calories,
        unit: 'kcal',
      ),
      _gapForMetric(
        label: 'Protein',
        consumed: totals.proteinGrams,
        target: targets.proteinGrams,
        unit: 'g',
      ),
      _gapForMetric(
        label: 'Carbohydrates',
        consumed: totals.carbsGrams,
        target: targets.carbsGrams,
        unit: 'g',
      ),
      _gapForMetric(
        label: 'Fats',
        consumed: totals.fatGrams,
        target: targets.fatGrams,
        unit: 'g',
      ),
    ].whereType<GapItem>().toList();

    candidates.sort((a, b) => b.percentShortfall.compareTo(a.percentShortfall));
    return candidates.take(2).toList();
  }

  GapItem? _gapForMetric({
    required String label,
    required double consumed,
    required double target,
    required String unit,
  }) {
    if (target <= 0) {
      return null;
    }

    final ratio = consumed / target;
    if (ratio >= 0.95) {
      return null;
    }

    final shortfall = ((1 - ratio) * 100).round();
    return GapItem(
      label: label,
      detail: '$shortfall% below target',
      percentShortfall: shortfall,
      unit: unit,
    );
  }

  List<SuggestedFood> _buildSuggestedFoods({
    required UserProfile profile,
    required List<GapItem> gaps,
  }) {
    final isVegan = profile.dietPreference == 'Vegan';
    final isVegetarian = profile.dietPreference == 'Vegetarian' || isVegan;
    final isPescatarian = profile.dietPreference == 'Pescatarian';

    final foods = <SuggestedFood>[];

    for (final gap in gaps) {
      if (gap.label == 'Protein') {
        if (isVegan) {
          foods.add(
            const SuggestedFood(
              emoji: '🫘',
              title: 'Lentils and Chickpeas',
              subtitle: 'Plant protein support for your next meal',
            ),
          );
        } else if (isVegetarian) {
          foods.add(
            const SuggestedFood(
              emoji: '🥚',
              title: 'Eggs or Low-Fat Curd',
              subtitle: 'Easy protein boost with Sri Lankan-friendly foods',
            ),
          );
        } else if (isPescatarian) {
          foods.add(
            const SuggestedFood(
              emoji: '🐟',
              title: 'Grilled Fish',
              subtitle:
                  'Protein-rich and aligned with your pescatarian preference',
            ),
          );
        } else {
          foods.add(
            const SuggestedFood(
              emoji: '🍗',
              title: 'Chicken Breast',
              subtitle: 'High protein option to close the gap quickly',
            ),
          );
        }
      } else if (gap.label == 'Carbohydrates') {
        foods.add(
          const SuggestedFood(
            emoji: '🍚',
            title: 'Red Rice or String Hoppers',
            subtitle: 'Complex carbs to improve daily energy balance',
          ),
        );
      } else if (gap.label == 'Fats') {
        foods.add(
          const SuggestedFood(
            emoji: '🥥',
            title: 'Coconut and Avocado',
            subtitle: 'Healthy fats to support calorie and fat targets',
          ),
        );
      } else if (gap.label == 'Calories') {
        foods.add(
          const SuggestedFood(
            emoji: '🍌',
            title: 'Banana with Nuts',
            subtitle: 'Quick calorie top-up with balanced energy',
          ),
        );
      }
    }

    if (foods.isEmpty) {
      foods.add(
        const SuggestedFood(
          emoji: '🥗',
          title: 'Keep Your Current Balance',
          subtitle: 'Your meal choices are close to target today',
        ),
      );
    }

    return foods.take(2).toList();
  }

  ReportInsight _buildInsightMessage({
    required MacroTotals todayTotals,
    required MacroTargets targets,
    required List<GapItem> gapItems,
  }) {
    final calorieRatio = targets.calories == 0
        ? 0.0
        : todayTotals.calories / targets.calories;

    if (gapItems.isEmpty && calorieRatio >= 0.9 && calorieRatio <= 1.1) {
      return const ReportInsight(
        title: 'Excellent Progress!',
        message:
            'You are consistently meeting your nutritional goals today. Keep following the current meal structure.',
        positive: true,
      );
    }

    if (gapItems.isNotEmpty) {
      return ReportInsight(
        title: 'Action Needed',
        message:
            'Your biggest gap is in ${gapItems.first.label.toLowerCase()}. Try one of the suggested foods to improve today\'s balance.',
        positive: false,
      );
    }

    return const ReportInsight(
      title: 'Good Progress',
      message:
          'You are close to your daily nutrition targets. A small balanced snack can help complete the day.',
      positive: true,
    );
  }

  MacroTotals _totalsFromLogs(List<MealLog> logs) {
    return logs.fold(
      const MacroTotals.zero(),
      (totals, log) => totals.addLog(log),
    );
  }
}

class DailyReportSummary {
  const DailyReportSummary({
    required this.targets,
    required this.todayTotals,
    required this.weeklyAverageTotals,
    required this.mealsLoggedToday,
    required this.weeklyDaysTracked,
    required this.gapItems,
    required this.suggestions,
    required this.insightMessage,
  });

  final MacroTargets targets;
  final MacroTotals todayTotals;
  final MacroTotals weeklyAverageTotals;
  final int mealsLoggedToday;
  final int weeklyDaysTracked;
  final List<GapItem> gapItems;
  final List<SuggestedFood> suggestions;
  final ReportInsight insightMessage;
}

class MacroTargets {
  const MacroTargets({
    required this.calories,
    required this.proteinGrams,
    required this.carbsGrams,
    required this.fatGrams,
  });

  final double calories;
  final double proteinGrams;
  final double carbsGrams;
  final double fatGrams;
}

class MacroTotals {
  const MacroTotals({
    required this.calories,
    required this.proteinGrams,
    required this.carbsGrams,
    required this.fatGrams,
  });

  const MacroTotals.zero()
    : calories = 0,
      proteinGrams = 0,
      carbsGrams = 0,
      fatGrams = 0;

  final int calories;
  final double proteinGrams;
  final double carbsGrams;
  final double fatGrams;

  MacroTotals addLog(MealLog log) {
    return MacroTotals(
      calories: calories + log.calories,
      proteinGrams: proteinGrams + log.proteinGrams,
      carbsGrams: carbsGrams + log.carbsGrams,
      fatGrams: fatGrams + log.fatGrams,
    );
  }

  MacroTotals operator +(MacroTotals other) {
    return MacroTotals(
      calories: calories + other.calories,
      proteinGrams: proteinGrams + other.proteinGrams,
      carbsGrams: carbsGrams + other.carbsGrams,
      fatGrams: fatGrams + other.fatGrams,
    );
  }

  MacroTotals divide(int divisor) {
    if (divisor == 0) {
      return const MacroTotals.zero();
    }

    return MacroTotals(
      calories: (calories / divisor).round(),
      proteinGrams: proteinGrams / divisor,
      carbsGrams: carbsGrams / divisor,
      fatGrams: fatGrams / divisor,
    );
  }
}

class GapItem {
  const GapItem({
    required this.label,
    required this.detail,
    required this.percentShortfall,
    required this.unit,
  });

  final String label;
  final String detail;
  final int percentShortfall;
  final String unit;
}

class SuggestedFood {
  const SuggestedFood({
    required this.emoji,
    required this.title,
    required this.subtitle,
  });

  final String emoji;
  final String title;
  final String subtitle;
}

class ReportInsight {
  const ReportInsight({
    required this.title,
    required this.message,
    required this.positive,
  });

  final String title;
  final String message;
  final bool positive;
}
