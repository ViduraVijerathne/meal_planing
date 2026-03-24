import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'health_metrics.dart';
import 'progress_service.dart';
import 'user_profile.dart';
import 'user_profile_service.dart';
import 'weight_log.dart';

class ProgressPage extends StatefulWidget {
  const ProgressPage({super.key});

  @override
  State<ProgressPage> createState() => _ProgressPageState();
}

class _ProgressPageState extends State<ProgressPage> {
  final UserProfileService _userProfileService = UserProfileService();
  final ProgressService _progressService = ProgressService();
  final TextEditingController _weightController = TextEditingController();

  bool _showUpdateForm = false;
  bool _isSaving = false;

  @override
  void dispose() {
    _weightController.dispose();
    super.dispose();
  }

  void _toggleUpdateForm() {
    setState(() {
      _showUpdateForm = !_showUpdateForm;
    });
  }

  Future<void> _saveWeight(UserProfile profile) async {
    if (_isSaving) {
      return;
    }

    final parsedWeight = double.tryParse(_weightController.text.trim());
    if (parsedWeight == null || parsedWeight < 20 || parsedWeight > 300) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Enter a valid weight between 20 kg and 300 kg.'),
          backgroundColor: const Color(0xFFE53935),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      await _progressService.addWeightEntry(
        profile: profile,
        weightKg: parsedWeight,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _isSaving = false;
        _showUpdateForm = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Weekly weight updated successfully.'),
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

      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Unable to save weight update right now.'),
          backgroundColor: const Color(0xFFE53935),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
    }
  }

  Future<void> _showMaintenanceDialog(UserProfile profile) async {
    final scaffoldMessenger = ScaffoldMessenger.of(context);

    await showDialog<void>(
      context: context,
      barrierColor: const Color(0xFF798196).withValues(alpha: 0.92),
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 26),
          child: Container(
            padding: const EdgeInsets.fromLTRB(28, 28, 28, 28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Change Diet Plan',
                  style: TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Congratulations! You have maintained a healthy BMI for 2 consecutive updates. Switch to a maintenance diet plan now?',
                  style: TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 17,
                    fontWeight: FontWeight.w500,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 24),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isCompact = constraints.maxWidth < 320;

                    return isCompact
                        ? Column(
                            children: [
                              _DialogButton(
                                label: 'Cancel',
                                isPrimary: false,
                                onTap: () => Navigator.of(dialogContext).pop(),
                              ),
                              const SizedBox(height: 12),
                              _DialogButton(
                                label: 'Change Plan',
                                isPrimary: true,
                                onTap: () async {
                                  await _progressService.switchToMaintenance(
                                    profile,
                                  );
                                  if (!mounted || !dialogContext.mounted) {
                                    return;
                                  }
                                  Navigator.of(dialogContext).pop();
                                  scaffoldMessenger.showSnackBar(
                                    SnackBar(
                                      content: const Text(
                                        'Diet goal switched to maintenance.',
                                      ),
                                      backgroundColor: AppColors.brandGreen,
                                      behavior: SnackBarBehavior.floating,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          )
                        : Row(
                            children: [
                              Expanded(
                                child: _DialogButton(
                                  label: 'Cancel',
                                  isPrimary: false,
                                  onTap: () =>
                                      Navigator.of(dialogContext).pop(),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _DialogButton(
                                  label: 'Change Plan',
                                  isPrimary: true,
                                  onTap: () async {
                                    await _progressService.switchToMaintenance(
                                      profile,
                                    );
                                    if (!mounted || !dialogContext.mounted) {
                                      return;
                                    }
                                    Navigator.of(dialogContext).pop();
                                    scaffoldMessenger.showSnackBar(
                                      SnackBar(
                                        content: const Text(
                                          'Diet goal switched to maintenance.',
                                        ),
                                        backgroundColor: AppColors.brandGreen,
                                        behavior: SnackBarBehavior.floating,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            14,
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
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
              return const _ProgressEmptyState();
            }

            if (!_showUpdateForm && !_isSaving) {
              _weightController.text = formatNumber(
                profile.weightKg,
                fractionDigits: 1,
              );
            }

            return StreamBuilder<List<WeightLog>>(
              stream: _progressService.watchWeightHistory(),
              builder: (context, historySnapshot) {
                final combinedHistory = _buildHistory(
                  profile: profile,
                  logs: historySnapshot.data ?? const <WeightLog>[],
                );
                final progress = _ProgressInsight.fromHistory(
                  profile: profile,
                  history: combinedHistory,
                );

                return Column(
                  children: [
                    const _ProgressHeader(),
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
                            _CurrentBmiCard(
                              bmi: profile.bmi,
                              category: profile.bmiCategory,
                              weightKg: profile.weightKg,
                            ),
                            const SizedBox(height: 22),
                            if (_showUpdateForm)
                              _UpdateWeightForm(
                                controller: _weightController,
                                isSaving: _isSaving,
                                onCancel: _toggleUpdateForm,
                                onSave: () => _saveWeight(profile),
                              )
                            else
                              _UpdateWeightButton(
                                onTap: _toggleUpdateForm,
                                subtitle: progress.lastUpdatedLabel,
                              ),
                            const SizedBox(height: 22),
                            LayoutBuilder(
                              builder: (context, constraints) {
                                final isCompact = constraints.maxWidth < 380;

                                return isCompact
                                    ? Column(
                                        children: [
                                          _ProgressInfoCard(
                                            title: 'Starting',
                                            weight:
                                                '${formatNumber(profile.initialWeightKg)} kg',
                                            bmi: formatNumber(
                                              profile.initialBmi,
                                            ),
                                            status: profile.initialBmiCategory,
                                          ),
                                          const SizedBox(height: 18),
                                          _ProgressInfoCard(
                                            title: 'Current',
                                            weight:
                                                '${formatNumber(profile.weightKg)} kg',
                                            bmi: formatNumber(profile.bmi),
                                            status: profile.bmiCategory,
                                          ),
                                        ],
                                      )
                                    : Row(
                                        children: [
                                          Expanded(
                                            child: _ProgressInfoCard(
                                              title: 'Starting',
                                              weight:
                                                  '${formatNumber(profile.initialWeightKg)} kg',
                                              bmi: formatNumber(
                                                profile.initialBmi,
                                              ),
                                              status:
                                                  profile.initialBmiCategory,
                                            ),
                                          ),
                                          const SizedBox(width: 18),
                                          Expanded(
                                            child: _ProgressInfoCard(
                                              title: 'Current',
                                              weight:
                                                  '${formatNumber(profile.weightKg)} kg',
                                              bmi: formatNumber(profile.bmi),
                                              status: profile.bmiCategory,
                                            ),
                                          ),
                                        ],
                                      );
                              },
                            ),
                            const SizedBox(height: 22),
                            _BmiTrendCard(history: combinedHistory),
                            const SizedBox(height: 22),
                            _ProgressMessageCard(insight: progress),
                            const SizedBox(height: 22),
                            _BmiStabilityCard(insight: progress),
                            const SizedBox(height: 22),
                            if (progress.isMaintenanceEligible)
                              SizedBox(
                                width: double.infinity,
                                height: 74,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(24),
                                    gradient: const LinearGradient(
                                      begin: Alignment.centerLeft,
                                      end: Alignment.centerRight,
                                      colors: [
                                        AppColors.brandGreen,
                                        AppColors.buttonColor,
                                      ],
                                    ),
                                  ),
                                  child: ElevatedButton(
                                    onPressed: () =>
                                        _showMaintenanceDialog(profile),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.transparent,
                                      foregroundColor: Colors.white,
                                      shadowColor: Colors.transparent,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(24),
                                      ),
                                    ),
                                    child: const Text(
                                      'Change to Maintenance Plan',
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            if (progress.isMaintenanceEligible)
                              const SizedBox(height: 22),
                            LayoutBuilder(
                              builder: (context, constraints) {
                                final isCompact = constraints.maxWidth < 380;

                                return isCompact
                                    ? Column(
                                        children: [
                                          _SummaryStatCard(
                                            icon: Icons.monitor_weight_outlined,
                                            iconBackground: const Color(
                                              0xFFDCE8FF,
                                            ),
                                            iconColor: const Color(0xFF245FF0),
                                            title: progress.weightChangeTitle,
                                            value:
                                                '${progress.weightChangeDisplay.abs().toStringAsFixed(1)} kg',
                                            subtitle:
                                                progress.weightChangeSubtitle,
                                          ),
                                          const SizedBox(height: 18),
                                          _SummaryStatCard(
                                            icon: Icons.balance_rounded,
                                            iconBackground: const Color(
                                              0xFFEBDCFB,
                                            ),
                                            iconColor: const Color(0xFF9B34F3),
                                            title: 'BMI Change',
                                            value: progress.bmiChangeLabel,
                                            subtitle:
                                                progress.bmiChangeSubtitle,
                                          ),
                                        ],
                                      )
                                    : Row(
                                        children: [
                                          Expanded(
                                            child: _SummaryStatCard(
                                              icon:
                                                  Icons.monitor_weight_outlined,
                                              iconBackground: const Color(
                                                0xFFDCE8FF,
                                              ),
                                              iconColor: const Color(
                                                0xFF245FF0,
                                              ),
                                              title: progress.weightChangeTitle,
                                              value:
                                                  '${progress.weightChangeDisplay.abs().toStringAsFixed(1)} kg',
                                              subtitle:
                                                  progress.weightChangeSubtitle,
                                            ),
                                          ),
                                          const SizedBox(width: 18),
                                          Expanded(
                                            child: _SummaryStatCard(
                                              icon: Icons.balance_rounded,
                                              iconBackground: const Color(
                                                0xFFEBDCFB,
                                              ),
                                              iconColor: const Color(
                                                0xFF9B34F3,
                                              ),
                                              title: 'BMI Change',
                                              value: progress.bmiChangeLabel,
                                              subtitle:
                                                  progress.bmiChangeSubtitle,
                                            ),
                                          ),
                                        ],
                                      );
                              },
                            ),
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

  List<WeightLog> _buildHistory({
    required UserProfile profile,
    required List<WeightLog> logs,
  }) {
    final sortedLogs = [...logs]
      ..sort((a, b) => a.loggedDate.compareTo(b.loggedDate));

    final baseline = WeightLog(
      id: 'baseline',
      weightKg: profile.initialWeightKg,
      bmi: profile.initialBmi,
      bmiCategory: profile.initialBmiCategory,
      loggedDate: profile.createdAt ?? DateTime.now(),
    );

    final history = <WeightLog>[baseline];

    for (final log in sortedLogs) {
      final isDuplicateOfBaseline =
          log.loggedDate.year == baseline.loggedDate.year &&
          log.loggedDate.month == baseline.loggedDate.month &&
          log.loggedDate.day == baseline.loggedDate.day &&
          (log.weightKg - baseline.weightKg).abs() < 0.01;
      if (!isDuplicateOfBaseline) {
        history.add(log);
      }
    }

    if (history.isEmpty) {
      history.add(baseline);
    }

    return history;
  }
}

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader();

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
              'Weekly Progress',
              style: TextStyle(
                color: AppColors.primaryText,
                fontSize: isCompact ? 32 : 38,
                fontWeight: FontWeight.w800,
                height: 1.08,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Track your BMI trend and adaptive progress',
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

class _CurrentBmiCard extends StatelessWidget {
  const _CurrentBmiCard({
    required this.bmi,
    required this.category,
    required this.weightKg,
  });

  final double bmi;
  final String category;
  final double weightKg;

  @override
  Widget build(BuildContext context) {
    final badgeColor = bmiCategoryColor(category);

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
                    Icons.balance_rounded,
                    color: Colors.white,
                    size: 34,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Current BMI',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isCompact ? 20 : 22,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.end,
                spacing: 10,
                runSpacing: 8,
                children: [
                  Text(
                    formatNumber(bmi),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: isCompact ? 56 : 72,
                      fontWeight: FontWeight.w800,
                      height: 0.95,
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(bottom: isCompact ? 4 : 10),
                    child: Text(
                      'kg/m2',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isCompact ? 20 : 24,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: badgeColor,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  category,
                  style: const TextStyle(
                    color: Color(0xFF083B22),
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 18,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.20),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    const Text(
                      'Current Weight',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      '${formatNumber(weightKg)} kg',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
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

class _UpdateWeightButton extends StatelessWidget {
  const _UpdateWeightButton({required this.onTap, required this.subtitle});

  final VoidCallback onTap;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(26),
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        decoration: BoxDecoration(
          color: const Color(0xFFFAFFFC),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: const Color(0xFF8DE4B8), width: 2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Update Weight',
              style: TextStyle(
                color: Color(0xFF067F59),
                fontSize: 24,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UpdateWeightForm extends StatelessWidget {
  const _UpdateWeightForm({
    required this.controller,
    required this.isSaving,
    required this.onCancel,
    required this.onSave,
  });

  final TextEditingController controller;
  final bool isSaving;
  final VoidCallback onCancel;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(26, 28, 26, 26),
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
            'Weekly Weight Update',
            style: TextStyle(
              color: AppColors.primaryText,
              fontSize: 26,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Add your latest weight to update BMI and progress evaluation.',
            style: TextStyle(
              color: AppColors.secondaryText,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF7F8FA),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFD8DEE6), width: 1.5),
            ),
            child: TextField(
              controller: controller,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              style: const TextStyle(
                color: Colors.black,
                fontSize: 20,
                fontWeight: FontWeight.w500,
              ),
              decoration: const InputDecoration(
                border: InputBorder.none,
                hintText: 'Weight in kg',
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 20,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              final isCompact = constraints.maxWidth < 340;

              return isCompact
                  ? Column(
                      children: [
                        _DialogButton(
                          label: 'Cancel',
                          isPrimary: false,
                          onTap: onCancel,
                        ),
                        const SizedBox(height: 12),
                        _DialogButton(
                          label: isSaving ? 'Saving...' : 'Save',
                          isPrimary: true,
                          onTap: isSaving ? () {} : onSave,
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        Expanded(
                          child: _DialogButton(
                            label: 'Cancel',
                            isPrimary: false,
                            onTap: onCancel,
                          ),
                        ),
                        const SizedBox(width: 18),
                        Expanded(
                          child: _DialogButton(
                            label: isSaving ? 'Saving...' : 'Save',
                            isPrimary: true,
                            onTap: isSaving ? () {} : onSave,
                          ),
                        ),
                      ],
                    );
            },
          ),
        ],
      ),
    );
  }
}

class _ProgressInfoCard extends StatelessWidget {
  const _ProgressInfoCard({
    required this.title,
    required this.weight,
    required this.bmi,
    required this.status,
  });

  final String title;
  final String weight;
  final String bmi;
  final String status;

  @override
  Widget build(BuildContext context) {
    final badgeColor = bmiCategoryColor(status);
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 22),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: const Color(0xFFF1F4F8),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              Icons.balance_rounded,
              color: AppColors.primaryText,
              size: 28,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF4C586E),
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            weight,
            style: const TextStyle(
              color: AppColors.primaryText,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'BMI: $bmi',
            style: const TextStyle(
              color: Color(0xFF667085),
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: badgeColor,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              status,
              style: const TextStyle(
                color: Color(0xFF083B22),
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BmiTrendCard extends StatelessWidget {
  const _BmiTrendCard({required this.history});

  final List<WeightLog> history;

  @override
  Widget build(BuildContext context) {
    final visibleHistory = history.length > 5
        ? history.sublist(history.length - 5)
        : history;
    final maxBmi = visibleHistory
        .map((item) => item.bmi)
        .fold<double>(
          18.5,
          (value, element) => element > value ? element : value,
        );
    final safeMax = maxBmi <= 0 ? 1.0 : maxBmi;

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
              Text(
                'BMI Trend',
                style: TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          ...visibleHistory.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            final isCurrent = index == visibleHistory.length - 1;
            final progress = (item.bmi / safeMax).clamp(0.18, 1.0);

            return Padding(
              padding: EdgeInsets.only(
                bottom: index == visibleHistory.length - 1 ? 0 : 16,
              ),
              child: _BmiTrendRow(
                weekLabel: index == 0 ? 'Start' : 'Week $index',
                bmi: formatNumber(item.bmi),
                weight: '${formatNumber(item.weightKg)} kg',
                progress: progress,
                isCurrent: isCurrent,
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _BmiTrendRow extends StatelessWidget {
  const _BmiTrendRow({
    required this.weekLabel,
    required this.bmi,
    required this.weight,
    required this.progress,
    required this.isCurrent,
  });

  final String weekLabel;
  final String bmi;
  final String weight;
  final double progress;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 340;

        return isCompact
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          weekLabel,
                          style: const TextStyle(
                            color: Color(0xFF364152),
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        weight,
                        style: const TextStyle(
                          color: Color(0xFF4C586E),
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  LayoutBuilder(
                    builder: (context, innerConstraints) {
                      return Container(
                        height: 46,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0F1F4),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            width: innerConstraints.maxWidth * progress,
                            height: 46,
                            alignment: Alignment.centerLeft,
                            padding: const EdgeInsets.symmetric(horizontal: 18),
                            decoration: BoxDecoration(
                              gradient: isCurrent
                                  ? const LinearGradient(
                                      colors: [
                                        AppColors.brandGreen,
                                        AppColors.buttonColor,
                                      ],
                                    )
                                  : const LinearGradient(
                                      colors: [
                                        Color(0xFFB6BDCA),
                                        Color(0xFFA5AEBC),
                                      ],
                                    ),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              bmi,
                              style: TextStyle(
                                color: isCurrent
                                    ? const Color(0xFF062B22)
                                    : AppColors.primaryText,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              )
            : Row(
                children: [
                  SizedBox(
                    width: 72,
                    child: Text(
                      weekLabel,
                      style: const TextStyle(
                        color: Color(0xFF364152),
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: LayoutBuilder(
                        builder: (context, innerConstraints) {
                          return Container(
                            height: 46,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF0F1F4),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Container(
                                width: innerConstraints.maxWidth * progress,
                                height: 46,
                                alignment: Alignment.centerLeft,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                ),
                                decoration: BoxDecoration(
                                  gradient: isCurrent
                                      ? const LinearGradient(
                                          colors: [
                                            AppColors.brandGreen,
                                            AppColors.buttonColor,
                                          ],
                                        )
                                      : const LinearGradient(
                                          colors: [
                                            Color(0xFFB6BDCA),
                                            Color(0xFFA5AEBC),
                                          ],
                                        ),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  bmi,
                                  style: TextStyle(
                                    color: isCurrent
                                        ? const Color(0xFF062B22)
                                        : AppColors.primaryText,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 86,
                    child: Text(
                      weight,
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        color: Color(0xFF4C586E),
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              );
      },
    );
  }
}

class _ProgressMessageCard extends StatelessWidget {
  const _ProgressMessageCard({required this.insight});

  final _ProgressInsight insight;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: insight.messageBackground,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 66,
            height: 66,
            decoration: BoxDecoration(
              color: insight.messageIconBackground,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(insight.messageIcon, color: Colors.white, size: 34),
          ),
          const SizedBox(width: 16),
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
                const SizedBox(height: 8),
                Text(
                  insight.message,
                  style: const TextStyle(
                    color: Color(0xFF364152),
                    fontSize: 16,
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

class _BmiStabilityCard extends StatelessWidget {
  const _BmiStabilityCard({required this.insight});

  final _ProgressInsight insight;

  @override
  Widget build(BuildContext context) {
    final iconColor = insight.isMaintenanceEligible
        ? const Color(0xFF12B84B)
        : const Color(0xFF9AA4B2);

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'BMI Stability Status',
            style: TextStyle(
              color: AppColors.primaryText,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                insight.isMaintenanceEligible
                    ? Icons.check_circle_outline_rounded
                    : Icons.timelapse_rounded,
                color: iconColor,
                size: 40,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      insight.stabilityTitle,
                      style: const TextStyle(
                        color: AppColors.primaryText,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      insight.stabilityMessage,
                      style: const TextStyle(
                        color: Color(0xFF4C586E),
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryStatCard extends StatelessWidget {
  const _SummaryStatCard({
    required this.icon,
    required this.iconBackground,
    required this.iconColor,
    required this.title,
    required this.value,
    required this.subtitle,
  });

  final IconData icon;
  final Color iconBackground;
  final Color iconColor;
  final String title;
  final String value;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 22),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(icon, color: iconColor, size: 30),
          ),
          const SizedBox(height: 18),
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF4C586E),
              fontSize: 17,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.primaryText,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: const TextStyle(
              color: AppColors.brandGreen,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _DialogButton extends StatelessWidget {
  const _DialogButton({
    required this.label,
    required this.isPrimary,
    required this.onTap,
  });

  final String label;
  final bool isPrimary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: isPrimary
              ? AppColors.buttonColor
              : const Color(0xFFF2F4F7),
          foregroundColor: isPrimary ? Colors.white : AppColors.primaryText,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

class _ProgressEmptyState extends StatelessWidget {
  const _ProgressEmptyState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Text(
          'Progress tracking will appear after profile setup is complete.',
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
}

class _ProgressInsight {
  const _ProgressInsight({
    required this.title,
    required this.message,
    required this.lastUpdatedLabel,
    required this.messageBackground,
    required this.messageIconBackground,
    required this.messageIcon,
    required this.isMaintenanceEligible,
    required this.stabilityTitle,
    required this.stabilityMessage,
    required this.weightChangeDisplay,
    required this.weightChangeTitle,
    required this.weightChangeSubtitle,
    required this.bmiChangeLabel,
    required this.bmiChangeSubtitle,
  });

  final String title;
  final String message;
  final String lastUpdatedLabel;
  final Color messageBackground;
  final Color messageIconBackground;
  final IconData messageIcon;
  final bool isMaintenanceEligible;
  final String stabilityTitle;
  final String stabilityMessage;
  final double weightChangeDisplay;
  final String weightChangeTitle;
  final String weightChangeSubtitle;
  final String bmiChangeLabel;
  final String bmiChangeSubtitle;

  factory _ProgressInsight.fromHistory({
    required UserProfile profile,
    required List<WeightLog> history,
  }) {
    final latest = history.last;
    final previous = history.length > 1
        ? history[history.length - 2]
        : history.last;
    final currentDistance = _distanceFromNormal(latest.bmi);
    final previousDistance = _distanceFromNormal(previous.bmi);
    final distanceChange = currentDistance - previousDistance;
    final bmiDelta = latest.bmi - profile.initialBmi;
    final weightDelta = latest.weightKg - profile.initialWeightKg;
    final consecutiveNormalWeeks = _countTrailingNormal(history);
    final transitionedFromNonNormal = profile.initialBmiCategory != 'Normal';
    final isMaintenanceEligible =
        transitionedFromNonNormal &&
        profile.goal != 'Maintenance' &&
        consecutiveNormalWeeks >= 2;

    late String title;
    late String message;
    late Color background;
    late Color iconBackground;
    late IconData icon;

    if (distanceChange < -0.05) {
      title = 'Great progress!';
      message =
          'Your BMI is moving toward a healthier range. Keep following your current plan.';
      background = const Color(0xFFE8F6F1);
      iconBackground = AppColors.brandGreen;
      icon = Icons.check_circle_outline_rounded;
    } else if (distanceChange > 0.05) {
      title = 'Needs attention';
      message =
          'Your BMI is moving away from the healthy range. Please follow your current plan more consistently.';
      background = const Color(0xFFFFF0ED);
      iconBackground = const Color(0xFFE07A5F);
      icon = Icons.warning_amber_rounded;
    } else {
      title = 'Stable progress';
      message =
          'You are maintaining your current state. Keep going and stay focused.';
      background = const Color(0xFFF5F6F8);
      iconBackground = const Color(0xFF7B8794);
      icon = Icons.track_changes_rounded;
    }

    final lastUpdatedLabel = history.length > 1
        ? 'Last update: ${_formatShortDate(history.last.loggedDate)}'
        : 'No weekly updates yet. Add your first check-in.';

    final stabilityTitle = isMaintenanceEligible
        ? 'Maintenance option unlocked'
        : 'Stability still in progress';
    final stabilityMessage = isMaintenanceEligible
        ? 'You have stayed in the normal BMI range for 2 consecutive updates. You can safely switch to a maintenance plan.'
        : 'The system waits for 2 consecutive normal BMI updates before suggesting a maintenance plan.';

    final weightChangeDirection = weightDelta <= 0
        ? 'Weight Lost'
        : 'Weight Gained';
    final weightChangeSubtitle = weightDelta.abs() < 0.05
        ? 'No major change yet'
        : '${weightDelta < 0 ? 'Down' : 'Up'} since baseline';
    final bmiChangeLabel =
        '${bmiDelta >= 0 ? '+' : ''}${bmiDelta.toStringAsFixed(1)}';
    final bmiChangeSubtitle = distanceChange < -0.05
        ? 'Improving'
        : distanceChange > 0.05
        ? 'Declining'
        : 'Stable';

    return _ProgressInsight(
      title: title,
      message: message,
      lastUpdatedLabel: lastUpdatedLabel,
      messageBackground: background,
      messageIconBackground: iconBackground,
      messageIcon: icon,
      isMaintenanceEligible: isMaintenanceEligible,
      stabilityTitle: stabilityTitle,
      stabilityMessage: stabilityMessage,
      weightChangeDisplay: weightDelta,
      weightChangeTitle: weightChangeDirection,
      weightChangeSubtitle: weightChangeSubtitle,
      bmiChangeLabel: bmiChangeLabel,
      bmiChangeSubtitle: bmiChangeSubtitle,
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

  static int _countTrailingNormal(List<WeightLog> history) {
    var count = 0;
    for (final log in history.reversed) {
      if (log.bmiCategory == 'Normal') {
        count++;
      } else {
        break;
      }
    }
    return count;
  }

  static String _formatShortDate(DateTime date) {
    const monthNames = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '${monthNames[date.month - 1]} ${date.day}, ${date.year}';
  }
}
