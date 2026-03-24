import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'meal_log.dart';
import 'meal_log_service.dart';
import 'report_service.dart';
import 'user_profile.dart';
import 'user_profile_service.dart';

class ReportsPage extends StatelessWidget {
  const ReportsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final userProfileService = UserProfileService();
    final mealLogService = MealLogService();
    const reportService = ReportService();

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
              return const _ReportsEmptyState(
                title: 'Profile setup required',
                message: 'Create your profile to unlock personalized reports.',
              );
            }

            return StreamBuilder<List<MealLog>>(
              stream: mealLogService.watchRecentLogs(),
              builder: (context, logsSnapshot) {
                final logs = logsSnapshot.data ?? const <MealLog>[];
                final summary = reportService.buildSummary(
                  profile: profile,
                  recentLogs: logs,
                );

                return Column(
                  children: [
                    _ReportsHeader(
                      dateLabel: _formatToday(),
                      weeklyDaysTracked: summary.weeklyDaysTracked,
                    ),
                    const Divider(
                      height: 1,
                      thickness: 1.2,
                      color: Color(0xFFD8DEE6),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
                        child: Column(
                          children: [
                            _TotalCaloriesCard(summary: summary),
                            const SizedBox(height: 22),
                            _MacronutrientBreakdownCard(summary: summary),
                            const SizedBox(height: 22),
                            _NutrientGapAnalysisCard(summary: summary),
                            const SizedBox(height: 22),
                            _SuggestedFoodsCard(summary: summary),
                            const SizedBox(height: 22),
                            _DailySummaryCard(summary: summary),
                            const SizedBox(height: 22),
                            _ReportInsightCard(insight: summary.insightMessage),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  String _formatToday() {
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
}

class _ReportsHeader extends StatelessWidget {
  const _ReportsHeader({
    required this.dateLabel,
    required this.weeklyDaysTracked,
  });

  final String dateLabel;
  final int weeklyDaysTracked;

  @override
  Widget build(BuildContext context) {
    final isCompact = MediaQuery.sizeOf(context).width < 390;

    return Container(
      width: double.infinity,
      color: Colors.white.withValues(alpha: 0.45),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          isCompact ? 24 : 30,
          26,
          isCompact ? 24 : 30,
          24,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Daily Report',
              style: TextStyle(
                color: AppColors.primaryText,
                fontSize: isCompact ? 32 : 38,
                fontWeight: FontWeight.w800,
                height: 1.08,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              dateLabel,
              style: TextStyle(
                color: const Color(0xFF4C586E),
                fontSize: isCompact ? 17 : 20,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tracked days this week: $weeklyDaysTracked',
              style: const TextStyle(
                color: AppColors.brandGreen,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TotalCaloriesCard extends StatelessWidget {
  const _TotalCaloriesCard({required this.summary});

  final DailyReportSummary summary;

  @override
  Widget build(BuildContext context) {
    final consumed = summary.todayTotals.calories.toDouble();
    final target = summary.targets.calories;
    final progress = target == 0 ? 0.0 : consumed / target;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 360;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(26, 26, 26, 26),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF11B786), Color(0xFF08A08D)],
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
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Total Calories',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isCompact ? 20 : 22,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.end,
                spacing: 12,
                runSpacing: 8,
                children: [
                  Text(
                    '${summary.todayTotals.calories}',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: isCompact ? 56 : 72,
                      fontWeight: FontWeight.w800,
                      height: 0.95,
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(bottom: isCompact ? 4 : 12),
                    child: Text(
                      '/ ${target.round()} kcal',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isCompact ? 18 : 22,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'Meals logged today: ${summary.mealsLoggedToday}/3',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.92),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 22),
              _WideProgressBar(
                progress: progress,
                backgroundColor: const Color(0x55FFFFFF),
                progressColor: Colors.white,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MacronutrientBreakdownCard extends StatelessWidget {
  const _MacronutrientBreakdownCard({required this.summary});

  final DailyReportSummary summary;

  @override
  Widget build(BuildContext context) {
    return _WhiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.show_chart_rounded,
                color: AppColors.brandGreen,
                size: 34,
              ),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Macronutrient Breakdown',
                  style: TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          _MacroRow(
            label: 'Protein',
            consumed: summary.todayTotals.proteinGrams,
            target: summary.targets.proteinGrams,
            color: const Color(0xFF2463EB),
          ),
          const SizedBox(height: 24),
          _MacroRow(
            label: 'Carbs',
            consumed: summary.todayTotals.carbsGrams,
            target: summary.targets.carbsGrams,
            color: const Color(0xFFFF8A00),
          ),
          const SizedBox(height: 24),
          _MacroRow(
            label: 'Fats',
            consumed: summary.todayTotals.fatGrams,
            target: summary.targets.fatGrams,
            color: const Color(0xFFFF2F70),
          ),
        ],
      ),
    );
  }
}

class _MacroRow extends StatelessWidget {
  const _MacroRow({
    required this.label,
    required this.consumed,
    required this.target,
    required this.color,
  });

  final String label;
  final double consumed;
  final double target;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final progress = target == 0 ? 0.0 : consumed / target;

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
                        label,
                        style: const TextStyle(
                          color: Color(0xFF364152),
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${consumed.toStringAsFixed(0)}g / ${target.toStringAsFixed(0)}g',
                        style: const TextStyle(
                          color: Color(0xFF4C586E),
                          fontSize: 17,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  )
                : Row(
                    children: [
                      Expanded(
                        child: Text(
                          label,
                          style: const TextStyle(
                            color: Color(0xFF364152),
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        '${consumed.toStringAsFixed(0)}g / ${target.toStringAsFixed(0)}g',
                        style: const TextStyle(
                          color: Color(0xFF4C586E),
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
            const SizedBox(height: 14),
            _WideProgressBar(
              progress: progress,
              backgroundColor: const Color(0xFFE8E9ED),
              progressColor: color,
            ),
          ],
        );
      },
    );
  }
}

class _NutrientGapAnalysisCard extends StatelessWidget {
  const _NutrientGapAnalysisCard({required this.summary});

  final DailyReportSummary summary;

  @override
  Widget build(BuildContext context) {
    return _WhiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Nutrient Gap Analysis',
            style: TextStyle(
              color: AppColors.primaryText,
              fontSize: 27,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 24),
          if (summary.gapItems.isEmpty)
            const _NeutralInfoBox(
              title: 'No major gaps detected',
              subtitle: 'Today\'s intake is close to your calculated targets.',
            )
          else
            ...summary.gapItems.map(
              (gap) => Padding(
                padding: const EdgeInsets.only(bottom: 18),
                child: _GapAlertBox(title: gap.label, subtitle: gap.detail),
              ),
            ),
        ],
      ),
    );
  }
}

class _GapAlertBox extends StatelessWidget {
  const _GapAlertBox({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 22),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBED),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF0D15C), width: 1.8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: Color(0xFFE27000),
            size: 34,
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xFF364152),
                    fontSize: 17,
                    fontWeight: FontWeight.w500,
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

class _NeutralInfoBox extends StatelessWidget {
  const _NeutralInfoBox({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F8FF),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFAED0FF), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.primaryText,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _SuggestedFoodsCard extends StatelessWidget {
  const _SuggestedFoodsCard({required this.summary});

  final DailyReportSummary summary;

  @override
  Widget build(BuildContext context) {
    return _WhiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Suggested Foods',
            style: TextStyle(
              color: AppColors.primaryText,
              fontSize: 27,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 24),
          ...summary.suggestions.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _SuggestedFoodTile(food: item),
            ),
          ),
        ],
      ),
    );
  }
}

class _SuggestedFoodTile extends StatelessWidget {
  const _SuggestedFoodTile({required this.food});

  final SuggestedFood food;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 360;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
          decoration: BoxDecoration(
            color: const Color(0xFFF3F8FF),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFAED0FF), width: 1.5),
          ),
          child: isCompact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(food.emoji, style: const TextStyle(fontSize: 34)),
                        const SizedBox(width: 18),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                food.title,
                                style: const TextStyle(
                                  color: AppColors.primaryText,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                food.subtitle,
                                style: const TextStyle(
                                  color: Color(0xFF4C586E),
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: _AddButton(),
                    ),
                  ],
                )
              : Row(
                  children: [
                    Text(food.emoji, style: const TextStyle(fontSize: 34)),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            food.title,
                            style: const TextStyle(
                              color: AppColors.primaryText,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            food.subtitle,
                            style: const TextStyle(
                              color: Color(0xFF4C586E),
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const _AddButton(),
                  ],
                ),
        );
      },
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 76,
      height: 46,
      decoration: BoxDecoration(
        color: AppColors.brandGreen,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Center(
        child: Text(
          'Tip',
          style: TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _DailySummaryCard extends StatelessWidget {
  const _DailySummaryCard({required this.summary});

  final DailyReportSummary summary;

  @override
  Widget build(BuildContext context) {
    final weeklyProtein = _averagePercent(
      consumed: summary.weeklyAverageTotals.proteinGrams,
      target: summary.targets.proteinGrams,
    );
    final weeklyCarbs = _averagePercent(
      consumed: summary.weeklyAverageTotals.carbsGrams,
      target: summary.targets.carbsGrams,
    );
    final weeklyFats = _averagePercent(
      consumed: summary.weeklyAverageTotals.fatGrams,
      target: summary.targets.fatGrams,
    );
    final weeklyCalories = _averagePercent(
      consumed: summary.weeklyAverageTotals.calories.toDouble(),
      target: summary.targets.calories,
    );

    return _WhiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                color: AppColors.brandGreen,
                size: 34,
              ),
              SizedBox(width: 12),
              Text(
                'Weekly Summary',
                style: TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 27,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _SummaryPill(
            backgroundColor: const Color(0xFFF0F5FF),
            dotColor: const Color(0xFF3A7FF3),
            label: 'Avg. Protein',
            value: '$weeklyProtein%',
            valueColor: const Color(0xFF2463EB),
            icon: null,
          ),
          const SizedBox(height: 16),
          _SummaryPill(
            backgroundColor: const Color(0xFFFFF8E8),
            dotColor: const Color(0xFFFFA100),
            label: 'Avg. Carbohydrates',
            value: '$weeklyCarbs%',
            valueColor: const Color(0xFFE27000),
            icon: null,
          ),
          const SizedBox(height: 16),
          _SummaryPill(
            backgroundColor: const Color(0xFFFFF3F5),
            dotColor: const Color(0xFFFF333C),
            label: 'Avg. Fats',
            value: '$weeklyFats%',
            valueColor: const Color(0xFFFF0000),
            icon: null,
          ),
          const SizedBox(height: 16),
          _SummaryPill(
            backgroundColor: const Color(0xFFEAF6F1),
            dotColor: AppColors.brandGreen,
            label: 'Avg. Calorie Adherence',
            value: '$weeklyCalories%',
            valueColor: AppColors.brandGreen,
            icon: Icons.show_chart_rounded,
          ),
        ],
      ),
    );
  }

  int _averagePercent({required double consumed, required double target}) {
    if (target <= 0) {
      return 0;
    }
    return ((consumed / target) * 100).round().clamp(0, 999);
  }
}

class _SummaryPill extends StatelessWidget {
  const _SummaryPill({
    required this.backgroundColor,
    required this.dotColor,
    required this.label,
    required this.value,
    required this.valueColor,
    required this.icon,
  });

  final Color backgroundColor;
  final Color dotColor;
  final String label;
  final String value;
  final Color valueColor;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 360;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(22),
          ),
          child: isCompact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (icon != null)
                          Icon(icon, color: dotColor, size: 28)
                        else
                          Container(
                            width: 18,
                            height: 18,
                            decoration: BoxDecoration(
                              color: dotColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                        const SizedBox(width: 18),
                        Expanded(
                          child: Text(
                            label,
                            style: const TextStyle(
                              color: AppColors.primaryText,
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      value,
                      style: TextStyle(
                        color: valueColor,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                )
              : Row(
                  children: [
                    if (icon != null)
                      Icon(icon, color: dotColor, size: 28)
                    else
                      Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          color: dotColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Text(
                        label,
                        style: const TextStyle(
                          color: AppColors.primaryText,
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      value,
                      style: TextStyle(
                        color: valueColor,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }
}

class _ReportInsightCard extends StatelessWidget {
  const _ReportInsightCard({required this.insight});

  final ReportInsight insight;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 360;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 22),
          decoration: BoxDecoration(
            color: insight.positive
                ? const Color(0xFFEAF6F1)
                : const Color(0xFFFFF4F4),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: insight.positive
                  ? const Color(0xFF8DE4B8)
                  : const Color(0xFFF4B4B4),
              width: 1.4,
            ),
          ),
          child: isCompact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: insight.positive
                            ? AppColors.brandGreen
                            : const Color(0xFFE27000),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Icon(
                        insight.positive
                            ? Icons.check_circle_outline_rounded
                            : Icons.warning_amber_rounded,
                        color: Colors.white,
                        size: 38,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      insight.title,
                      style: const TextStyle(
                        color: AppColors.primaryText,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      insight.message,
                      style: const TextStyle(
                        color: Color(0xFF364152),
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        height: 1.5,
                      ),
                    ),
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: insight.positive
                            ? AppColors.brandGreen
                            : const Color(0xFFE27000),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Icon(
                        insight.positive
                            ? Icons.check_circle_outline_rounded
                            : Icons.warning_amber_rounded,
                        color: Colors.white,
                        size: 38,
                      ),
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            insight.title,
                            style: const TextStyle(
                              color: AppColors.primaryText,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            insight.message,
                            style: const TextStyle(
                              color: Color(0xFF364152),
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }
}

class _WideProgressBar extends StatelessWidget {
  const _WideProgressBar({
    required this.progress,
    required this.backgroundColor,
    required this.progressColor,
  });

  final double progress;
  final Color backgroundColor;
  final Color progressColor;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          width: double.infinity,
          height: 18,
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Container(
              width: constraints.maxWidth * progress.clamp(0.0, 1.0),
              height: 18,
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

class _WhiteCard extends StatelessWidget {
  const _WhiteCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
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

class _ReportsEmptyState extends StatelessWidget {
  const _ReportsEmptyState({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.description_outlined,
              size: 56,
              color: AppColors.secondaryText,
            ),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.primaryText,
                fontSize: 24,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 16,
                fontWeight: FontWeight.w500,
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
