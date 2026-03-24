import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'meal_log.dart';
import 'meal_log_service.dart';
import 'user_profile.dart';
import 'user_profile_service.dart';

class MealPage extends StatefulWidget {
  const MealPage({super.key});

  @override
  State<MealPage> createState() => _MealPageState();
}

class _MealPageState extends State<MealPage> {
  final UserProfileService _userProfileService = UserProfileService();
  final MealLogService _mealLogService = MealLogService();

  int _selectedMealType = 0;
  bool _isSaving = false;

  static const List<_MealTabData> _tabs = [
    _MealTabData(
      key: 'breakfast',
      label: 'Breakfast',
      icon: Icons.free_breakfast_rounded,
      distribution: 0.30,
    ),
    _MealTabData(
      key: 'lunch',
      label: 'Lunch',
      icon: Icons.wb_sunny_outlined,
      distribution: 0.40,
    ),
    _MealTabData(
      key: 'dinner',
      label: 'Dinner',
      icon: Icons.nightlight_round,
      distribution: 0.30,
    ),
  ];

  static final Map<String, List<_MealOption>> _catalog = {
    'breakfast': [
      const _MealOption(
        title: 'String Hoppers with Dhal Curry',
        emoji: '🥣',
        servingLabel: '4 hoppers + dhal',
        baseCalories: 280,
        proteinGrams: 12,
        carbsGrams: 48,
        fatGrams: 5,
        supportedDiets: ['Vegetarian', 'Non-Vegetarian', 'Pescatarian'],
        diabetesFriendly: true,
        hypertensionFriendly: true,
        seasonalMonths: [1, 2, 3, 4, 10, 11, 12],
        tags: ['Traditional', 'High Protein'],
      ),
      const _MealOption(
        title: 'Red Rice Congee with Kola Mallum',
        emoji: '🍲',
        servingLabel: '1 bowl',
        baseCalories: 250,
        proteinGrams: 9,
        carbsGrams: 39,
        fatGrams: 6,
        supportedDiets: [
          'Vegan',
          'Vegetarian',
          'Pescatarian',
          'Non-Vegetarian',
        ],
        diabetesFriendly: true,
        hypertensionFriendly: true,
        seasonalMonths: [5, 6, 7, 8],
        tags: ['Fiber Rich', 'Light'],
      ),
      const _MealOption(
        title: 'Egg Roti with Pol Sambol',
        emoji: '🥙',
        servingLabel: '2 rotis',
        baseCalories: 340,
        proteinGrams: 16,
        carbsGrams: 34,
        fatGrams: 14,
        supportedDiets: ['Non-Vegetarian'],
        diabetesFriendly: false,
        hypertensionFriendly: true,
        seasonalMonths: [1, 2, 9, 10],
        tags: ['Protein Boost'],
      ),
    ],
    'lunch': [
      const _MealOption(
        title: 'Brown Rice with Chicken Curry',
        emoji: '🍛',
        servingLabel: '1 plate',
        baseCalories: 610,
        proteinGrams: 32,
        carbsGrams: 64,
        fatGrams: 18,
        supportedDiets: ['Non-Vegetarian'],
        diabetesFriendly: true,
        hypertensionFriendly: false,
        seasonalMonths: [1, 2, 7, 8, 9],
        tags: ['High Protein'],
      ),
      const _MealOption(
        title: 'Jackfruit Curry with Red Rice',
        emoji: '🥘',
        servingLabel: '1 plate',
        baseCalories: 520,
        proteinGrams: 15,
        carbsGrams: 85,
        fatGrams: 12,
        supportedDiets: ['Vegan', 'Vegetarian', 'Pescatarian'],
        diabetesFriendly: false,
        hypertensionFriendly: true,
        seasonalMonths: [3, 4, 5, 6],
        tags: ['Seasonal', 'Sri Lankan'],
      ),
      const _MealOption(
        title: 'Grilled Fish with Gotukola Salad',
        emoji: '🐟',
        servingLabel: '1 fillet + salad',
        baseCalories: 430,
        proteinGrams: 29,
        carbsGrams: 24,
        fatGrams: 16,
        supportedDiets: ['Pescatarian', 'Non-Vegetarian'],
        diabetesFriendly: true,
        hypertensionFriendly: true,
        seasonalMonths: [2, 3, 6, 7, 8],
        tags: ['Omega-3', 'Low Carb'],
      ),
    ],
    'dinner': [
      const _MealOption(
        title: 'Vegetable Kottu',
        emoji: '🥬',
        servingLabel: '1 serving',
        baseCalories: 420,
        proteinGrams: 14,
        carbsGrams: 68,
        fatGrams: 10,
        supportedDiets: ['Vegetarian', 'Pescatarian', 'Non-Vegetarian'],
        diabetesFriendly: false,
        hypertensionFriendly: false,
        seasonalMonths: [1, 7, 8, 9, 10],
        tags: ['Comfort Food'],
      ),
      const _MealOption(
        title: 'Mango Curry with Rice',
        emoji: '🥭',
        servingLabel: '1 plate',
        baseCalories: 470,
        proteinGrams: 11,
        carbsGrams: 76,
        fatGrams: 13,
        supportedDiets: ['Vegan', 'Vegetarian', 'Pescatarian'],
        diabetesFriendly: false,
        hypertensionFriendly: true,
        seasonalMonths: [5, 6, 7],
        tags: ['Seasonal', 'Traditional'],
      ),
      const _MealOption(
        title: 'Lentil Soup with Whole Wheat Bread',
        emoji: '🍞',
        servingLabel: '1 bowl + 2 slices',
        baseCalories: 360,
        proteinGrams: 18,
        carbsGrams: 42,
        fatGrams: 9,
        supportedDiets: [
          'Vegan',
          'Vegetarian',
          'Pescatarian',
          'Non-Vegetarian',
        ],
        diabetesFriendly: true,
        hypertensionFriendly: true,
        seasonalMonths: [1, 2, 11, 12],
        tags: ['Balanced', 'Light'],
      ),
    ],
  };

  Future<void> _saveMealSelection({
    required UserProfile profile,
    required _MealTabData mealTab,
    required _MealOption meal,
  }) async {
    if (_isSaving) {
      return;
    }

    setState(() => _isSaving = true);

    try {
      final scaled = meal.scaledForTargetCalories(
        (profile.dailyCalories * mealTab.distribution).round(),
      );
      final dateKey = _mealLogService.todayKey();
      final mealLog = MealLog(
        id: _mealLogService.documentId(mealType: mealTab.key, dateKey: dateKey),
        mealType: mealTab.key,
        mealTitle: scaled.title,
        calories: scaled.calories,
        proteinGrams: scaled.proteinGrams,
        carbsGrams: scaled.carbsGrams,
        fatGrams: scaled.fatGrams,
        portionSize: scaled.portionSize,
        tags: scaled.tags,
        dateKey: dateKey,
        seasonalPick: scaled.seasonalPick,
      );

      await _mealLogService.saveMealLog(mealLog);

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${mealTab.label} meal saved for today'),
          backgroundColor: AppColors.brandGreen,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Unable to save meal selection right now.'),
          backgroundColor: const Color(0xFFE53935),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  List<_MealOption> _filteredMeals({
    required UserProfile profile,
    required _MealTabData mealTab,
  }) {
    final currentMonth = DateTime.now().month;
    final meals = _catalog[mealTab.key] ?? const <_MealOption>[];

    return meals.where((meal) {
      final supportsDiet = meal.supportedDiets.contains(profile.dietPreference);
      final supportsDiabetes = !profile.hasDiabetes || meal.diabetesFriendly;
      final supportsHypertension =
          !profile.hasHypertension || meal.hypertensionFriendly;
      return supportsDiet && supportsDiabetes && supportsHypertension;
    }).toList()..sort((a, b) {
      final aSeasonal = a.seasonalMonths.contains(currentMonth);
      final bSeasonal = b.seasonalMonths.contains(currentMonth);
      if (aSeasonal == bSeasonal) {
        return 0;
      }
      return aSeasonal ? -1 : 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final selectedTab = _tabs[_selectedMealType];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: StreamBuilder<UserProfile?>(
          stream: _userProfileService.watchCurrentUserProfile(),
          builder: (context, profileSnapshot) {
            if (profileSnapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final profile = profileSnapshot.data;
            if (profile == null) {
              return const _MealEmptyState(
                title: 'Profile setup required',
                message:
                    'Complete your account setup to unlock meal recommendations.',
              );
            }

            final currentMeals = _filteredMeals(
              profile: profile,
              mealTab: selectedTab,
            );

            return StreamBuilder<Map<String, MealLog>>(
              stream: _mealLogService.watchTodayLogs(),
              builder: (context, mealLogSnapshot) {
                final todayLogs =
                    mealLogSnapshot.data ?? const <String, MealLog>{};

                return Column(
                  children: [
                    _MealsHeader(profile: profile),
                    const Divider(
                      height: 1,
                      thickness: 1.2,
                      color: Color(0xFFD8DEE6),
                    ),
                    Container(
                      width: double.infinity,
                      color: Colors.white.withValues(alpha: 0.25),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 18, 24, 18),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final isCompact = constraints.maxWidth < 360;

                            return isCompact
                                ? Column(
                                    children: List.generate(_tabs.length, (
                                      index,
                                    ) {
                                      final tab = _tabs[index];
                                      final isSelected =
                                          _selectedMealType == index;
                                      final hasSelection = todayLogs
                                          .containsKey(tab.key);

                                      return Padding(
                                        padding: EdgeInsets.only(
                                          bottom: index != _tabs.length - 1
                                              ? 12
                                              : 0,
                                        ),
                                        child: _MealTypeTab(
                                          label: tab.label,
                                          icon: tab.icon,
                                          isSelected: isSelected,
                                          hasSelection: hasSelection,
                                          onTap: () {
                                            setState(() {
                                              _selectedMealType = index;
                                            });
                                          },
                                        ),
                                      );
                                    }),
                                  )
                                : Row(
                                    children: List.generate(_tabs.length, (
                                      index,
                                    ) {
                                      final tab = _tabs[index];
                                      final isSelected =
                                          _selectedMealType == index;
                                      final hasSelection = todayLogs
                                          .containsKey(tab.key);

                                      return Expanded(
                                        child: Padding(
                                          padding: EdgeInsets.only(
                                            right: index != _tabs.length - 1
                                                ? 16
                                                : 0,
                                          ),
                                          child: _MealTypeTab(
                                            label: tab.label,
                                            icon: tab.icon,
                                            isSelected: isSelected,
                                            hasSelection: hasSelection,
                                            onTap: () {
                                              setState(() {
                                                _selectedMealType = index;
                                              });
                                            },
                                          ),
                                        ),
                                      );
                                    }),
                                  );
                          },
                        ),
                      ),
                    ),
                    const Divider(
                      height: 1,
                      thickness: 1.2,
                      color: Color(0xFFD8DEE6),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(24, 24, 24, 22),
                        child: Column(
                          children: [
                            _TodayPlanCard(
                              profile: profile,
                              tabs: _tabs,
                              logs: todayLogs,
                            ),
                            const SizedBox(height: 22),
                            _SmartPortionsCard(
                              mealLabel: selectedTab.label,
                              targetCalories:
                                  (profile.dailyCalories *
                                          selectedTab.distribution)
                                      .round(),
                              preference: profile.dietPreference,
                            ),
                            const SizedBox(height: 22),
                            if (currentMeals.isEmpty)
                              const _MealEmptyState(
                                title: 'No matching meals found',
                                message:
                                    'Your current diet and health rules filtered out today\'s options. Add more meals to the catalog or relax one restriction.',
                              )
                            else
                              ...currentMeals.map((meal) {
                                final todaySelection =
                                    todayLogs[selectedTab.key];
                                final isSelectedToday =
                                    todaySelection?.mealTitle == meal.title;

                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 26),
                                  child: _MealRecommendationCard(
                                    meal: meal.scaledForTargetCalories(
                                      (profile.dailyCalories *
                                              selectedTab.distribution)
                                          .round(),
                                    ),
                                    isSelectedToday: isSelectedToday,
                                    isSaving: _isSaving,
                                    onSelect: () => _saveMealSelection(
                                      profile: profile,
                                      mealTab: selectedTab,
                                      meal: meal,
                                    ),
                                  ),
                                );
                              }),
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
}

class _MealsHeader extends StatelessWidget {
  const _MealsHeader({required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final isCompact = MediaQuery.sizeOf(context).width < 390;

    return Container(
      width: double.infinity,
      color: Colors.white.withValues(alpha: 0.45),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          isCompact ? 24 : 32,
          30,
          isCompact ? 24 : 32,
          26,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Meal Recommendations',
              style: TextStyle(
                color: AppColors.primaryText,
                fontSize: isCompact ? 32 : 40,
                fontWeight: FontWeight.w800,
                height: 1.05,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Filtered for ${profile.dietPreference.toLowerCase()} goals and health rules',
              style: TextStyle(
                color: const Color(0xFF4C586E),
                fontSize: isCompact ? 17 : 20,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TodayPlanCard extends StatelessWidget {
  const _TodayPlanCard({
    required this.profile,
    required this.tabs,
    required this.logs,
  });

  final UserProfile profile;
  final List<_MealTabData> tabs;
  final Map<String, MealLog> logs;

  @override
  Widget build(BuildContext context) {
    final totalLoggedCalories = logs.values.fold<int>(
      0,
      (sum, log) => sum + log.calories,
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Today\'s Meal Plan',
            style: TextStyle(
              color: AppColors.primaryText,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Selected ${logs.length}/3 meals • $totalLoggedCalories / ${profile.dailyCalories.round()} kcal',
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 18),
          ...tabs.map((tab) {
            final log = logs[tab.key];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _TodayMealRow(
                label: tab.label,
                targetCalories: (profile.dailyCalories * tab.distribution)
                    .round(),
                log: log,
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _TodayMealRow extends StatelessWidget {
  const _TodayMealRow({
    required this.label,
    required this.targetCalories,
    required this.log,
  });

  final String label;
  final int targetCalories;
  final MealLog? log;

  @override
  Widget build(BuildContext context) {
    final isSelected = log != null;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 340;

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            color: isSelected
                ? const Color(0xFFEAF6F1)
                : const Color(0xFFF5F6F8),
            borderRadius: BorderRadius.circular(18),
          ),
          child: isCompact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          isSelected
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked,
                          color: isSelected
                              ? AppColors.brandGreen
                              : const Color(0xFF9AA4B2),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            label,
                            style: const TextStyle(
                              color: AppColors.primaryText,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Text(
                          '${log?.calories ?? targetCalories} kcal',
                          style: TextStyle(
                            color: isSelected
                                ? AppColors.brandGreen
                                : AppColors.primaryText,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      log?.mealTitle ?? 'No meal selected yet',
                      style: const TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                )
              : Row(
                  children: [
                    Icon(
                      isSelected
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked,
                      color: isSelected
                          ? AppColors.brandGreen
                          : const Color(0xFF9AA4B2),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            label,
                            style: const TextStyle(
                              color: AppColors.primaryText,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            log?.mealTitle ?? 'No meal selected yet',
                            style: const TextStyle(
                              color: AppColors.secondaryText,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${log?.calories ?? targetCalories} kcal',
                      style: TextStyle(
                        color: isSelected
                            ? AppColors.brandGreen
                            : AppColors.primaryText,
                        fontSize: 15,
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

class _MealTypeTab extends StatelessWidget {
  const _MealTypeTab({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.hasSelection,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final bool hasSelection;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bgColor = isSelected ? AppColors.brandGreen : const Color(0xFFF0F1F4);
    final fgColor = isSelected ? Colors.white : const Color(0xFF364152);
    final isCompact = MediaQuery.sizeOf(context).width < 390;

    return InkWell(
      borderRadius: BorderRadius.circular(26),
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            height: isCompact ? 70 : 78,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(26),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 14,
                        offset: const Offset(0, 8),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: isCompact ? 18 : 20, color: fgColor),
                SizedBox(width: isCompact ? 8 : 12),
                Text(
                  label,
                  style: TextStyle(
                    color: fgColor,
                    fontSize: isCompact ? 13 : 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          if (hasSelection)
            Positioned(
              top: -4,
              right: -2,
              child: Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: const Color(0xFF14D65D),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MealRecommendationCard extends StatelessWidget {
  const _MealRecommendationCard({
    required this.meal,
    required this.onSelect,
    required this.isSelectedToday,
    required this.isSaving,
  });

  final _ScaledMealOption meal;
  final VoidCallback onSelect;
  final bool isSelectedToday;
  final bool isSaving;

  @override
  Widget build(BuildContext context) {
    final buttonLabel = isSelectedToday
        ? 'Selected for Today'
        : 'Select This Meal';

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 360;

        return Container(
          width: double.infinity,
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
          child: Column(
            children: [
              Container(
                height: isCompact ? 190 : 220,
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Color(0xFFCFF4E6),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(28),
                    topRight: Radius.circular(28),
                  ),
                ),
                child: Stack(
                  children: [
                    if (meal.seasonalPick)
                      Positioned(
                        top: 20,
                        right: 20,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: isCompact ? 12 : 16,
                            vertical: isCompact ? 8 : 10,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFA100),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.auto_awesome_outlined,
                                size: isCompact ? 16 : 18,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Seasonal Pick',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: isCompact ? 12 : 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    Center(
                      child: Text(
                        meal.emoji,
                        style: TextStyle(fontSize: isCompact ? 72 : 84),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      meal.title,
                      style: TextStyle(
                        color: AppColors.primaryText,
                        fontSize: isCompact ? 24 : 28,
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: meal.tags
                          .map(
                            (tag) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE6F5ED),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                tag,
                                style: const TextStyle(
                                  color: Color(0xFF0A7A57),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 22),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        SizedBox(
                          width: isCompact
                              ? (constraints.maxWidth - 60) / 2
                              : (constraints.maxWidth - 96) / 4,
                          child: _NutritionItem(
                            label: 'Calories',
                            value: '${meal.calories}',
                            valueColor: AppColors.primaryText,
                          ),
                        ),
                        SizedBox(
                          width: isCompact
                              ? (constraints.maxWidth - 60) / 2
                              : (constraints.maxWidth - 96) / 4,
                          child: _NutritionItem(
                            label: 'Protein',
                            value: '${meal.proteinGrams.toStringAsFixed(0)}g',
                            valueColor: const Color(0xFF245FF0),
                          ),
                        ),
                        SizedBox(
                          width: isCompact
                              ? (constraints.maxWidth - 60) / 2
                              : (constraints.maxWidth - 96) / 4,
                          child: _NutritionItem(
                            label: 'Carbs',
                            value: '${meal.carbsGrams.toStringAsFixed(0)}g',
                            valueColor: const Color(0xFFE27000),
                          ),
                        ),
                        SizedBox(
                          width: isCompact
                              ? (constraints.maxWidth - 60) / 2
                              : (constraints.maxWidth - 96) / 4,
                          child: _NutritionItem(
                            label: 'Fat',
                            value: '${meal.fatGrams.toStringAsFixed(0)}g',
                            valueColor: const Color(0xFFE53935),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    isCompact
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Adjusted Portion',
                                style: TextStyle(
                                  color: Color(0xFF4C586E),
                                  fontSize: 18,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                meal.portionSize,
                                style: const TextStyle(
                                  color: AppColors.primaryText,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          )
                        : Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Adjusted Portion',
                                  style: TextStyle(
                                    color: Color(0xFF4C586E),
                                    fontSize: 18,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              Text(
                                meal.portionSize,
                                textAlign: TextAlign.right,
                                style: const TextStyle(
                                  color: AppColors.primaryText,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      height: 64,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          gradient: isSelectedToday
                              ? const LinearGradient(
                                  colors: [
                                    Color(0xFF14B86A),
                                    Color(0xFF0CA889),
                                  ],
                                )
                              : const LinearGradient(
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                  colors: [
                                    AppColors.brandGreen,
                                    AppColors.buttonColor,
                                  ],
                                ),
                        ),
                        child: ElevatedButton(
                          onPressed: isSaving || isSelectedToday
                              ? null
                              : onSelect,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            foregroundColor: Colors.white,
                            shadowColor: Colors.transparent,
                            disabledBackgroundColor: Colors.transparent,
                            disabledForegroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                          child: isSaving
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.6,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  buttonLabel,
                                  style: const TextStyle(
                                    fontSize: 18,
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
      },
    );
  }
}

class _NutritionItem extends StatelessWidget {
  const _NutritionItem({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF667085),
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            color: valueColor,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _SmartPortionsCard extends StatelessWidget {
  const _SmartPortionsCard({
    required this.mealLabel,
    required this.targetCalories,
    required this.preference,
  });

  final String mealLabel;
  final int targetCalories;
  final String preference;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 22),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F5FF),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0xFFAED0FF), width: 1.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SmartIconBox(),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Smart Portions',
                  style: TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '$mealLabel is scaled to around $targetCalories kcal for your $preference plan.',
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
  }
}

class _SmartIconBox extends StatelessWidget {
  const _SmartIconBox();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: const Color(0xFF2F7CF6),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Icon(
        Icons.auto_awesome_outlined,
        color: Colors.white,
        size: 34,
      ),
    );
  }
}

class _MealEmptyState extends StatelessWidget {
  const _MealEmptyState({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.restaurant_menu_rounded,
            size: 48,
            color: AppColors.secondaryText,
          ),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.primaryText,
              fontSize: 22,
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
    );
  }
}

class _MealTabData {
  const _MealTabData({
    required this.key,
    required this.label,
    required this.icon,
    required this.distribution,
  });

  final String key;
  final String label;
  final IconData icon;
  final double distribution;
}

class _MealOption {
  const _MealOption({
    required this.title,
    required this.emoji,
    required this.servingLabel,
    required this.baseCalories,
    required this.proteinGrams,
    required this.carbsGrams,
    required this.fatGrams,
    required this.supportedDiets,
    required this.diabetesFriendly,
    required this.hypertensionFriendly,
    required this.seasonalMonths,
    required this.tags,
  });

  final String title;
  final String emoji;
  final String servingLabel;
  final int baseCalories;
  final double proteinGrams;
  final double carbsGrams;
  final double fatGrams;
  final List<String> supportedDiets;
  final bool diabetesFriendly;
  final bool hypertensionFriendly;
  final List<int> seasonalMonths;
  final List<String> tags;

  _ScaledMealOption scaledForTargetCalories(int targetCalories) {
    final safeTarget = targetCalories <= 0 ? baseCalories : targetCalories;
    final scaleFactor = safeTarget / baseCalories;
    final isSeasonalNow = seasonalMonths.contains(DateTime.now().month);
    final computedTags = <String>[
      ...tags,
      if (isSeasonalNow && !tags.contains('Seasonal')) 'Seasonal',
    ];

    return _ScaledMealOption(
      title: title,
      emoji: emoji,
      calories: (baseCalories * scaleFactor).round(),
      proteinGrams: proteinGrams * scaleFactor,
      carbsGrams: carbsGrams * scaleFactor,
      fatGrams: fatGrams * scaleFactor,
      portionSize: '${scaleFactor.toStringAsFixed(1)} x $servingLabel',
      tags: computedTags,
      seasonalPick: isSeasonalNow,
    );
  }
}

class _ScaledMealOption {
  const _ScaledMealOption({
    required this.title,
    required this.emoji,
    required this.calories,
    required this.proteinGrams,
    required this.carbsGrams,
    required this.fatGrams,
    required this.portionSize,
    required this.tags,
    required this.seasonalPick,
  });

  final String title;
  final String emoji;
  final int calories;
  final double proteinGrams;
  final double carbsGrams;
  final double fatGrams;
  final String portionSize;
  final List<String> tags;
  final bool seasonalPick;
}
