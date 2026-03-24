import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'meal_log.dart';
import 'meal_log_service.dart';
import 'progress_service.dart';
import 'report_service.dart';
import 'user_profile.dart';
import 'user_profile_service.dart';
import 'weight_log.dart';

// ════════════════════════════════════════════════════════════
// Seasonal Food Data — month based (Sri Lanka)
// ════════════════════════════════════════════════════════════
class _SeasonalData {
  static const Map<int, Map<String, List<String>>> _data = {
    1: {
      // January
      'FRUITS 🍎': [
        'Papaya (Papol)',
        'Banana (Kesel)',
        'Guava (Pera)',
        'Wood Apple (Divul)',
      ],
      'VEGETABLES 🥬': [
        'Pumpkin (Wattakka)',
        'Bitter Gourd (Karawila)',
        'Okra (Bandakka)',
        'Leeks (Leeks)',
      ],
      'FISH & PROTEIN 🐟': [
        'Tuna (Kelawalla)',
        'Mackerel (Kumbalawa)',
        'Sardines (Hurulla)',
      ],
    },
    2: {
      // February
      'FRUITS 🍎': [
        'Mango (Amba)',
        'Papaya (Papol)',
        'Pineapple (Annasi)',
        'Banana (Kesel)',
      ],
      'VEGETABLES 🥬': [
        'Pumpkin (Wattakka)',
        'Snake Gourd (Pathola)',
        'Bitter Gourd (Karawila)',
        'Okra (Bandakka)',
      ],
      'FISH & PROTEIN 🐟': [
        'Tuna (Kelawalla)',
        'Mackerel (Kumbalawa)',
        'Prawns (Isso)',
      ],
    },
    3: {
      // March
      'FRUITS 🍎': [
        'Mango (Amba)',
        'Jackfruit (Kos)',
        'Pineapple (Annasi)',
        'Papaya (Papol)',
      ],
      'VEGETABLES 🥬': [
        'Drumstick (Murunga)',
        'Bitter Gourd (Karawila)',
        'Snake Gourd (Pathola)',
        'Winged Bean (Dambala)',
      ],
      'FISH & PROTEIN 🐟': [
        'Tuna (Kelawalla)',
        'Seer Fish (Thora)',
        'Crab (Kakulu)',
      ],
    },
    4: {
      // April
      'FRUITS 🍎': [
        'Mango (Amba)',
        'Jackfruit (Kos)',
        'Durian (Durian)',
        'Rambutan (Rambutan)',
      ],
      'VEGETABLES 🥬': [
        'Drumstick (Murunga)',
        'Green Banana (Kesel Ata)',
        'Pumpkin (Wattakka)',
        'Long Bean (Mae Karal)',
      ],
      'FISH & PROTEIN 🐟': [
        'Seer Fish (Thora)',
        'Tuna (Kelawalla)',
        'Lobster (Isso)',
      ],
    },
    5: {
      // May
      'FRUITS 🍎': [
        'Mango (Amba)',
        'Rambutan (Rambutan)',
        'Mangosteen (Mangosteen)',
        'Durian (Durian)',
      ],
      'VEGETABLES 🥬': [
        'Bitter Gourd (Karawila)',
        'Pumpkin (Wattakka)',
        'Cassava (Manioc)',
        'Yam (Ala)',
      ],
      'FISH & PROTEIN 🐟': [
        'Seer Fish (Thora)',
        'Mullet (Thirikala)',
        'Prawns (Isso)',
      ],
    },
    6: {
      // June
      'FRUITS 🍎': [
        'Rambutan (Rambutan)',
        'Mangosteen (Mangosteen)',
        'Banana (Kesel)',
        'Wood Apple (Divul)',
      ],
      'VEGETABLES 🥬': [
        'Cassava (Manioc)',
        'Sweet Potato (Bathala)',
        'Yam (Ala)',
        'Okra (Bandakka)',
      ],
      'FISH & PROTEIN 🐟': [
        'Squid (Dallo)',
        'Tuna (Kelawalla)',
        'Sardines (Hurulla)',
      ],
    },
    7: {
      // July
      'FRUITS 🍎': [
        'Banana (Kesel)',
        'Papaya (Papol)',
        'Avocado (Aligeta Pera)',
        'Guava (Pera)',
      ],
      'VEGETABLES 🥬': [
        'Sweet Potato (Bathala)',
        'Drumstick (Murunga)',
        'Winged Bean (Dambala)',
        'Pumpkin (Wattakka)',
      ],
      'FISH & PROTEIN 🐟': [
        'Tuna (Kelawalla)',
        'Mackerel (Kumbalawa)',
        'Cuttlefish (Dallo)',
      ],
    },
    8: {
      // August
      'FRUITS 🍎': [
        'Papaya (Papol)',
        'Banana (Kesel)',
        'Passion Fruit (Passion Phal)',
        'Guava (Pera)',
      ],
      'VEGETABLES 🥬': [
        'Bitter Gourd (Karawila)',
        'Snake Gourd (Pathola)',
        'Leeks (Leeks)',
        'Carrot (Karot)',
      ],
      'FISH & PROTEIN 🐟': [
        'Tuna (Kelawalla)',
        'Seer Fish (Thora)',
        'Prawns (Isso)',
      ],
    },
    9: {
      // September
      'FRUITS 🍎': [
        'Papaya (Papol)',
        'Banana (Kesel)',
        'Lime (Dehi)',
        'Passion Fruit (Passion Phal)',
      ],
      'VEGETABLES 🥬': [
        'Carrot (Karot)',
        'Beetroot (Beetroot)',
        'Leeks (Leeks)',
        'Cabbage (Gova)',
      ],
      'FISH & PROTEIN 🐟': [
        'Mackerel (Kumbalawa)',
        'Tuna (Kelawalla)',
        'Mullet (Thirikala)',
      ],
    },
    10: {
      // October
      'FRUITS 🍎': [
        'Papaya (Papol)',
        'Wood Apple (Divul)',
        'Banana (Kesel)',
        'Lime (Dehi)',
      ],
      'VEGETABLES 🥬': [
        'Pumpkin (Wattakka)',
        'Sweet Potato (Bathala)',
        'Drumstick (Murunga)',
        'Bitter Gourd (Karawila)',
      ],
      'FISH & PROTEIN 🐟': [
        'Tuna (Kelawalla)',
        'Seer Fish (Thora)',
        'Crab (Kakulu)',
      ],
    },
    11: {
      // November
      'FRUITS 🍎': [
        'Papaya (Papol)',
        'Banana (Kesel)',
        'Guava (Pera)',
        'Pineapple (Annasi)',
      ],
      'VEGETABLES 🥬': [
        'Bitter Gourd (Karawila)',
        'Snake Gourd (Pathola)',
        'Okra (Bandakka)',
        'Long Bean (Mae Karal)',
      ],
      'FISH & PROTEIN 🐟': [
        'Tuna (Kelawalla)',
        'Mackerel (Kumbalawa)',
        'Sardines (Hurulla)',
      ],
    },
    12: {
      // December
      'FRUITS 🍎': [
        'Papaya (Papol)',
        'Banana (Kesel)',
        'Wood Apple (Divul)',
        'Guava (Pera)',
      ],
      'VEGETABLES 🥬': [
        'Pumpkin (Wattakka)',
        'Leeks (Leeks)',
        'Carrot (Karot)',
        'Cabbage (Gova)',
      ],
      'FISH & PROTEIN 🐟': [
        'Tuna (Kelawalla)',
        'Mackerel (Kumbalawa)',
        'Prawns (Isso)',
      ],
    },
  };

  static Map<String, List<String>> forMonth(int month) =>
      _data[month] ?? _data[1]!;

  static String monthName(int month) {
    const names = [
      '',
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
    return names[month];
  }

  // Category colors
  static const Map<String, _CategoryStyle> styles = {
    'FRUITS 🍎': _CategoryStyle(
      titleColor: Color(0xFFE57B00),
      chipColor: Color(0xFFF6E7AF),
      textColor: Color(0xFFAA4A12),
    ),
    'VEGETABLES 🥬': _CategoryStyle(
      titleColor: Color(0xFF00A844),
      chipColor: Color(0xFFCBEFD6),
      textColor: Color(0xFF0A6A33),
    ),
    'FISH & PROTEIN 🐟': _CategoryStyle(
      titleColor: Color(0xFF245FF0),
      chipColor: Color(0xFFD9E7FB),
      textColor: Color(0xFF2147B7),
    ),
  };
}

class _CategoryStyle {
  const _CategoryStyle({
    required this.titleColor,
    required this.chipColor,
    required this.textColor,
  });
  final Color titleColor;
  final Color chipColor;
  final Color textColor;
}

// ════════════════════════════════════════════════════════════
// HomePage
// ════════════════════════════════════════════════════════════
class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.onLogMealTap,
    required this.onViewProgressTap,
  });

  final VoidCallback onLogMealTap;
  final VoidCallback onViewProgressTap;

  // ── Helpers ───────────────────────────────────────────────
  String _todayLabel() {
    final now = DateTime.now();
    const weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    const months = [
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
    return '${weekdays[now.weekday - 1]}, ${months[now.month - 1]} ${now.day}';
  }

  @override
  Widget build(BuildContext context) {
    final userProfileService = UserProfileService();
    final mealLogService = MealLogService();
    final progressService = ProgressService();
    const reportService = ReportService();
    final now = DateTime.now();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: StreamBuilder<UserProfile?>(
          stream: userProfileService.watchCurrentUserProfile(),
          builder: (context, profileSnapshot) {
            if (profileSnapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final profile = profileSnapshot.data;
            if (profile == null) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Complete your profile to view the personalized dashboard.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              );
            }

            return StreamBuilder<List<MealLog>>(
              stream: mealLogService.watchRecentLogs(),
              builder: (context, mealSnapshot) {
                final recentLogs = mealSnapshot.data ?? const <MealLog>[];
                final reportSummary = reportService.buildSummary(
                  profile: profile,
                  recentLogs: recentLogs,
                );

                return StreamBuilder<List<WeightLog>>(
                  stream: progressService.watchWeightHistory(),
                  builder: (context, weightSnapshot) {
                    final weightHistory =
                        weightSnapshot.data ?? const <WeightLog>[];
                    final dashboardData = _HomeDashboardData.fromSources(
                      profile: profile,
                      reportSummary: reportSummary,
                      recentLogs: recentLogs,
                      weightHistory: weightHistory,
                    );

                    return SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(0, 0, 0, 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _HomeHeader(
                            firstName: profile.firstName,
                            dateLabel: _todayLabel(),
                            notificationCount: dashboardData.reminders.length,
                            onNotificationTap: () {
                              _showRemindersSheet(
                                context: context,
                                reminders: dashboardData.reminders,
                              );
                            },
                          ),
                          const Divider(
                            height: 1,
                            thickness: 1.2,
                            color: Color(0xFFD8DEE6),
                          ),
                          const SizedBox(height: 22),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 28),
                            child: Column(
                              children: [
                                _CalorieTargetCard(data: dashboardData),
                                const SizedBox(height: 24),
                                _MealDistributionCard(data: dashboardData),
                                const SizedBox(height: 24),
                                _NutrientProgressCard(data: dashboardData),
                                const SizedBox(height: 24),
                                _SeasonalFoodsCard(month: now.month),
                                const SizedBox(height: 24),
                                _HealthStatusCard(
                                  status: dashboardData.healthStatus,
                                ),
                                const SizedBox(height: 24),
                                _QuickActionsRow(
                                  onLogMeal: onLogMealTap,
                                  onViewProgress: onViewProgressTap,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }

  void _showRemindersSheet({
    required BuildContext context,
    required List<_HomeReminder> reminders,
  }) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Today\'s Reminders',
                  style: TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 18),
                if (reminders.isEmpty)
                  const Text(
                    'You are all caught up for now.',
                    style: TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  )
                else
                  ...reminders.map(
                    (reminder) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _ReminderTile(reminder: reminder),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ════════════════════════════════════════════════════════════
// Header — real name + date + notification bell
// ════════════════════════════════════════════════════════════
class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    required this.firstName,
    required this.dateLabel,
    required this.notificationCount,
    required this.onNotificationTap,
  });

  final String firstName;
  final String dateLabel;
  final int notificationCount;
  final VoidCallback onNotificationTap;

  @override
  Widget build(BuildContext context) {
    final isCompact = MediaQuery.sizeOf(context).width < 390;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        isCompact ? 24 : 30,
        26,
        isCompact ? 24 : 30,
        22,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hello, $firstName! 👋',
                  style: TextStyle(
                    color: AppColors.primaryText,
                    fontSize: isCompact ? 28 : 34,
                    fontWeight: FontWeight.w800,
                    height: 1.08,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  dateLabel,
                  style: TextStyle(
                    color: Color(0xFF4C586E),
                    fontSize: isCompact ? 18 : 23,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          // Notification Bell
          GestureDetector(
            onTap: onNotificationTap,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: Icon(
                    Icons.notifications_none_rounded,
                    size: 38,
                    color: Color(0xFF4C586E),
                  ),
                ),
                if (notificationCount > 0)
                  Positioned(
                    right: 1,
                    top: 1,
                    child: Container(
                      width: 18,
                      height: 18,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFF3B3B),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          notificationCount > 9 ? '9+' : '$notificationCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════
// Calorie Target Card — hardcoded for now (connect later)
// ════════════════════════════════════════════════════════════
class _CalorieTargetCard extends StatelessWidget {
  const _CalorieTargetCard({required this.data});

  final _HomeDashboardData data;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 360;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF12B986), Color(0xFF0AA38D)],
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.10),
                blurRadius: 22,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.local_fire_department_outlined,
                    color: Colors.white,
                    size: 34,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Daily Calorie Target',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isCompact ? 20 : 23,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.end,
                spacing: 12,
                runSpacing: 8,
                children: [
                  Text(
                    '${data.caloriesLeft}',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: isCompact ? 58 : 82,
                      fontWeight: FontWeight.w800,
                      height: 0.95,
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(bottom: isCompact ? 4 : 12),
                    child: Text(
                      'kcal left',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isCompact ? 20 : 26,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              _ProgressBar(
                progress: data.calorieProgress,
                backgroundColor: const Color(0x66FFFFFF),
                progressColor: Colors.white,
                height: 22,
              ),
              const SizedBox(height: 24),
              Wrap(
                spacing: 16,
                runSpacing: 10,
                children: [
                  Text(
                    'Consumed: ${data.summary.todayTotals.calories} kcal',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: isCompact ? 18 : 21,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    'Goal: ${data.summary.targets.calories.round()} kcal',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: isCompact ? 18 : 21,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

// ════════════════════════════════════════════════════════════
// Meal Distribution Card
// ════════════════════════════════════════════════════════════
class _MealDistributionCard extends StatelessWidget {
  const _MealDistributionCard({required this.data});

  final _HomeDashboardData data;

  @override
  Widget build(BuildContext context) {
    return _WhiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.monitor_heart_outlined,
                color: AppColors.brandGreen,
                size: 34,
              ),
              SizedBox(width: 12),
              Text(
                'Meal Distribution',
                style: TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          ...data.mealRows.asMap().entries.map((entry) {
            final row = entry.value;
            return Padding(
              padding: EdgeInsets.only(
                bottom: entry.key == data.mealRows.length - 1 ? 0 : 24,
              ),
              child: _MealRow(
                title: row.title,
                kcal: '${row.consumedKcal} / ${row.targetKcal} kcal',
                percent: '${(row.progress * 100).round()}%',
                progress: row.progress,
                barColor: row.barColor,
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _MealRow extends StatelessWidget {
  const _MealRow({
    required this.title,
    required this.kcal,
    required this.percent,
    required this.progress,
    required this.barColor,
  });

  final String title, kcal, percent;
  final double progress;
  final Color barColor;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 340;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            isCompact
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: Color(0xFF364152),
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        percent,
                        style: const TextStyle(
                          color: AppColors.brandGreen,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  )
                : Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            color: Color(0xFF364152),
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        percent,
                        style: const TextStyle(
                          color: AppColors.brandGreen,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
            const SizedBox(height: 14),
            _ProgressBar(
              progress: progress,
              backgroundColor: const Color(0xFFE7E8EC),
              progressColor: barColor,
              height: 18,
            ),
            const SizedBox(height: 10),
            Text(
              kcal,
              style: TextStyle(
                color: const Color(0xFF667085),
                fontSize: isCompact ? 18 : 22,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        );
      },
    );
  }
}

// ════════════════════════════════════════════════════════════
// Nutrient Progress Card
// ════════════════════════════════════════════════════════════
class _NutrientProgressCard extends StatelessWidget {
  const _NutrientProgressCard({required this.data});

  final _HomeDashboardData data;

  @override
  Widget build(BuildContext context) {
    return _WhiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Nutrient Progress',
            style: TextStyle(
              color: AppColors.primaryText,
              fontSize: 28,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 28),
          _NutrientRow(
            title: 'Protein',
            value:
                '${data.summary.todayTotals.proteinGrams.toStringAsFixed(0)}g / ${data.summary.targets.proteinGrams.toStringAsFixed(0)}g',
            progress: data.proteinProgress,
            color: const Color(0xFF2463EB),
          ),
          const SizedBox(height: 26),
          _NutrientRow(
            title: 'Carbs',
            value:
                '${data.summary.todayTotals.carbsGrams.toStringAsFixed(0)}g / ${data.summary.targets.carbsGrams.toStringAsFixed(0)}g',
            progress: data.carbsProgress,
            color: const Color(0xFFFF7A00),
          ),
          const SizedBox(height: 26),
          _NutrientRow(
            title: 'Fats',
            value:
                '${data.summary.todayTotals.fatGrams.toStringAsFixed(0)}g / ${data.summary.targets.fatGrams.toStringAsFixed(0)}g',
            progress: data.fatProgress,
            color: const Color(0xFFFF2F70),
          ),
        ],
      ),
    );
  }
}

class _NutrientRow extends StatelessWidget {
  const _NutrientRow({
    required this.title,
    required this.value,
    required this.progress,
    required this.color,
  });

  final String title, value;
  final double progress;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 360;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            isCompact
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: Color(0xFF364152),
                          fontSize: 21,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        value,
                        style: const TextStyle(
                          color: Color(0xFF4C586E),
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  )
                : Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            color: Color(0xFF364152),
                            fontSize: 23,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        value,
                        style: const TextStyle(
                          color: Color(0xFF4C586E),
                          fontSize: 23,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
            const SizedBox(height: 16),
            _ProgressBar(
              progress: progress,
              backgroundColor: const Color(0xFFE7E8EC),
              progressColor: color,
              height: 20,
            ),
          ],
        );
      },
    );
  }
}

// ════════════════════════════════════════════════════════════
// Seasonal Foods Card — dynamic by month
// ════════════════════════════════════════════════════════════
class _SeasonalFoodsCard extends StatelessWidget {
  const _SeasonalFoodsCard({required this.month});
  final int month;

  @override
  Widget build(BuildContext context) {
    final data = _SeasonalData.forMonth(month);
    final monthName = _SeasonalData.monthName(month);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(28, 28, 28, 28),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F4E8),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFE5C85B), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Row(
            children: [
              const Icon(
                Icons.eco_outlined,
                color: Color(0xFFE07A00),
                size: 34,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Seasonal Foods - $monthName',
                  style: const TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 26),
          const Text(
            'Fresh and nutritious foods available this month in Sri Lanka',
            style: TextStyle(
              color: Color(0xFF4C586E),
              fontSize: 22,
              fontWeight: FontWeight.w500,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 24),

          // Dynamic categories
          ...data.entries.map((entry) {
            final style =
                _SeasonalData.styles[entry.key] ??
                const _CategoryStyle(
                  titleColor: Color(0xFF333333),
                  chipColor: Color(0xFFEEEEEE),
                  textColor: Color(0xFF555555),
                );
            return Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: _CategoryCard(
                title: entry.key,
                titleColor: style.titleColor,
                chipColor: style.chipColor,
                textColor: style.textColor,
                items: entry.value,
              ),
            );
          }),

          const _TipCard(),
        ],
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.title,
    required this.titleColor,
    required this.chipColor,
    required this.textColor,
    required this.items,
  });

  final String title;
  final Color titleColor, chipColor, textColor;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: titleColor,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 14,
            runSpacing: 14,
            children: items
                .map(
                  (item) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: chipColor,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      item,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  const _TipCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      decoration: BoxDecoration(
        color: const Color(0xFFF3E7B7),
        borderRadius: BorderRadius.circular(22),
      ),
      child: const Text(
        '💡 Tip: Seasonal foods are fresher, more affordable, and packed with nutrients!',
        style: TextStyle(
          color: Color(0xFF8A3E12),
          fontSize: 18,
          fontWeight: FontWeight.w500,
          height: 1.45,
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════
// Health Status Card
// ════════════════════════════════════════════════════════════
class _HealthStatusCard extends StatelessWidget {
  const _HealthStatusCard({required this.status});

  final _HomeHealthStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
      decoration: BoxDecoration(
        color: status.backgroundColor,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: status.borderColor, width: 1.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SquareIconBox(
            icon: status.icon,
            iconColor: Colors.white,
            backgroundColor: status.iconBackgroundColor,
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Health Status',
                  style: TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  status.message,
                  style: const TextStyle(
                    color: Color(0xFF364152),
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════
// Quick Actions Row — with navigation callbacks
// ════════════════════════════════════════════════════════════
class _QuickActionsRow extends StatelessWidget {
  const _QuickActionsRow({
    required this.onLogMeal,
    required this.onViewProgress,
  });

  final VoidCallback onLogMeal;
  final VoidCallback onViewProgress;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 380;

        return isCompact
            ? Column(
                children: [
                  _QuickActionCard(
                    icon: Icons.restaurant_menu_outlined,
                    iconBackground: const Color(0xFFD4F1E1),
                    iconColor: AppColors.brandGreen,
                    title: 'Log Meal',
                    subtitle: 'Track your food',
                    onTap: onLogMeal,
                  ),
                  const SizedBox(height: 20),
                  _QuickActionCard(
                    icon: Icons.show_chart_rounded,
                    iconBackground: const Color(0xFFDCE8FF),
                    iconColor: const Color(0xFF245FF0),
                    title: 'View Progress',
                    subtitle: 'Check your stats',
                    onTap: onViewProgress,
                  ),
                ],
              )
            : Row(
                children: [
                  Expanded(
                    child: _QuickActionCard(
                      icon: Icons.restaurant_menu_outlined,
                      iconBackground: const Color(0xFFD4F1E1),
                      iconColor: AppColors.brandGreen,
                      title: 'Log Meal',
                      subtitle: 'Track your food',
                      onTap: onLogMeal,
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: _QuickActionCard(
                      icon: Icons.show_chart_rounded,
                      iconBackground: const Color(0xFFDCE8FF),
                      iconColor: const Color(0xFF245FF0),
                      title: 'View Progress',
                      subtitle: 'Check your stats',
                      onTap: onViewProgress,
                    ),
                  ),
                ],
              );
      },
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.iconBackground,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconBackground, iconColor;
  final String title, subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 230,
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SquareIconBox(
              icon: icon,
              iconColor: iconColor,
              backgroundColor: iconBackground,
            ),
            const Spacer(),
            Text(
              title,
              style: const TextStyle(
                color: AppColors.primaryText,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              subtitle,
              style: const TextStyle(
                color: Color(0xFF667085),
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════
// Shared Widgets
// ════════════════════════════════════════════════════════════
class _SquareIconBox extends StatelessWidget {
  const _SquareIconBox({
    required this.icon,
    required this.iconColor,
    required this.backgroundColor,
  });

  final IconData icon;
  final Color iconColor, backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 76,
      height: 76,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Icon(icon, size: 38, color: iconColor),
    );
  }
}

class _WhiteCard extends StatelessWidget {
  const _WhiteCard({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 26, 24, 24),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({
    required this.progress,
    required this.backgroundColor,
    required this.progressColor,
    required this.height,
  });

  final double progress;
  final Color backgroundColor, progressColor;
  final double height;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          width: double.infinity,
          height: height,
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Container(
              width: constraints.maxWidth * progress.clamp(0.0, 1.0),
              height: height,
              decoration: BoxDecoration(
                color: progressColor,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _HomeDashboardData {
  const _HomeDashboardData({
    required this.summary,
    required this.caloriesLeft,
    required this.calorieProgress,
    required this.proteinProgress,
    required this.carbsProgress,
    required this.fatProgress,
    required this.mealRows,
    required this.reminders,
    required this.healthStatus,
  });

  final DailyReportSummary summary;
  final int caloriesLeft;
  final double calorieProgress;
  final double proteinProgress;
  final double carbsProgress;
  final double fatProgress;
  final List<_MealDistributionRowData> mealRows;
  final List<_HomeReminder> reminders;
  final _HomeHealthStatus healthStatus;

  factory _HomeDashboardData.fromSources({
    required UserProfile profile,
    required DailyReportSummary reportSummary,
    required List<MealLog> recentLogs,
    required List<WeightLog> weightHistory,
  }) {
    final calorieTarget = reportSummary.targets.calories;
    final caloriesLeft = (calorieTarget - reportSummary.todayTotals.calories)
        .round()
        .clamp(0, 99999);

    double ratio(double consumed, double target) {
      if (target <= 0) {
        return 0;
      }
      return (consumed / target).clamp(0.0, 1.0);
    }

    final mealRows = _buildMealRows(
      targetCalories: calorieTarget,
      recentLogs: recentLogs,
    );

    final reminders = _buildReminders(
      profile: profile,
      reportSummary: reportSummary,
      mealRows: mealRows,
      weightHistory: weightHistory,
    );

    return _HomeDashboardData(
      summary: reportSummary,
      caloriesLeft: caloriesLeft,
      calorieProgress: ratio(
        reportSummary.todayTotals.calories.toDouble(),
        calorieTarget,
      ),
      proteinProgress: ratio(
        reportSummary.todayTotals.proteinGrams,
        reportSummary.targets.proteinGrams,
      ),
      carbsProgress: ratio(
        reportSummary.todayTotals.carbsGrams,
        reportSummary.targets.carbsGrams,
      ),
      fatProgress: ratio(
        reportSummary.todayTotals.fatGrams,
        reportSummary.targets.fatGrams,
      ),
      mealRows: mealRows,
      reminders: reminders,
      healthStatus: _buildHealthStatus(
        profile: profile,
        weightHistory: weightHistory,
      ),
    );
  }

  static List<_MealDistributionRowData> _buildMealRows({
    required double targetCalories,
    required List<MealLog> recentLogs,
  }) {
    final todayKey = formatDateKey(DateTime.now());
    final todayLogs = {
      for (final log in recentLogs.where((log) => log.dateKey == todayKey))
        log.mealType: log,
    };

    const distributions = [
      ('Breakfast', 'breakfast', 0.30, Color(0xFFFF8A00)),
      ('Lunch', 'lunch', 0.40, Color(0xFF11C6A0)),
      ('Dinner', 'dinner', 0.30, Color(0xFF5570F6)),
    ];

    return distributions.map((item) {
      final consumed = todayLogs[item.$2]?.calories ?? 0;
      final target = (targetCalories * item.$3).round();
      final progress = target == 0 ? 0.0 : (consumed / target).clamp(0.0, 1.0);
      return _MealDistributionRowData(
        title: item.$1,
        consumedKcal: consumed,
        targetKcal: target,
        progress: progress,
        barColor: item.$4,
      );
    }).toList();
  }

  static List<_HomeReminder> _buildReminders({
    required UserProfile profile,
    required DailyReportSummary reportSummary,
    required List<_MealDistributionRowData> mealRows,
    required List<WeightLog> weightHistory,
  }) {
    final reminders = <_HomeReminder>[];

    final pendingMeals = mealRows
        .where((meal) => meal.consumedKcal == 0)
        .length;
    if (pendingMeals > 0) {
      reminders.add(
        _HomeReminder(
          title: 'Meal plan reminder',
          message:
              'You still have $pendingMeals meal slot${pendingMeals == 1 ? '' : 's'} to complete today.',
          icon: Icons.restaurant_menu_rounded,
        ),
      );
    }

    if (reportSummary.gapItems.isNotEmpty) {
      reminders.add(
        _HomeReminder(
          title: 'Nutrition gap',
          message:
              '${reportSummary.gapItems.first.label} is below target today. Check the Reports tab for suggestions.',
          icon: Icons.warning_amber_rounded,
        ),
      );
    }

    final lastLogged = weightHistory.isNotEmpty
        ? weightHistory.first.loggedDate
        : profile.createdAt;
    final daysSinceUpdate = lastLogged == null
        ? 999
        : DateTime.now().difference(lastLogged).inDays;
    if (daysSinceUpdate >= 7) {
      reminders.add(
        _HomeReminder(
          title: 'Weekly check-in',
          message:
              'It has been $daysSinceUpdate days since your last weight update. Log a new check-in this week.',
          icon: Icons.monitor_weight_outlined,
        ),
      );
    }

    return reminders;
  }

  static _HomeHealthStatus _buildHealthStatus({
    required UserProfile profile,
    required List<WeightLog> weightHistory,
  }) {
    final currentDistance = _distanceFromNormal(profile.bmi);
    final previousBmi = weightHistory.length > 1
        ? weightHistory[1].bmi
        : profile.initialBmi;
    final previousDistance = _distanceFromNormal(previousBmi);
    final distanceChange = currentDistance - previousDistance;

    if (distanceChange < -0.05) {
      return const _HomeHealthStatus(
        message: 'Your health progress is improving. Keep following your plan.',
        backgroundColor: Color(0xFFE8F6F1),
        borderColor: Color(0xFF86E3B8),
        iconBackgroundColor: AppColors.brandGreen,
        icon: Icons.trending_up_rounded,
      );
    }

    if (distanceChange > 0.05) {
      return const _HomeHealthStatus(
        message:
            'Your health progress needs attention. Stay consistent with your meals and weekly updates.',
        backgroundColor: Color(0xFFFFF4F4),
        borderColor: Color(0xFFF4B4B4),
        iconBackgroundColor: Color(0xFFE27000),
        icon: Icons.warning_amber_rounded,
      );
    }

    return const _HomeHealthStatus(
      message:
          'Your health status is stable. Stay consistent to keep moving forward.',
      backgroundColor: Color(0xFFF5F6F8),
      borderColor: Color(0xFFD8DEE6),
      iconBackgroundColor: Color(0xFF7B8794),
      icon: Icons.track_changes_rounded,
    );
  }

  static double _distanceFromNormal(double bmi) {
    if (bmi < 18.5) {
      return 18.5 - bmi;
    }
    if (bmi > 24.9) {
      return bmi - 24.9;
    }
    return 0;
  }
}

class _MealDistributionRowData {
  const _MealDistributionRowData({
    required this.title,
    required this.consumedKcal,
    required this.targetKcal,
    required this.progress,
    required this.barColor,
  });

  final String title;
  final int consumedKcal;
  final int targetKcal;
  final double progress;
  final Color barColor;
}

class _HomeReminder {
  const _HomeReminder({
    required this.title,
    required this.message,
    required this.icon,
  });

  final String title;
  final String message;
  final IconData icon;
}

class _HomeHealthStatus {
  const _HomeHealthStatus({
    required this.message,
    required this.backgroundColor,
    required this.borderColor,
    required this.iconBackgroundColor,
    required this.icon,
  });

  final String message;
  final Color backgroundColor;
  final Color borderColor;
  final Color iconBackgroundColor;
  final IconData icon;
}

class _ReminderTile extends StatelessWidget {
  const _ReminderTile({required this.reminder});

  final _HomeReminder reminder;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F6F8),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(reminder.icon, color: AppColors.brandGreen),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  reminder.title,
                  style: const TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  reminder.message,
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
