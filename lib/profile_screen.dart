import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'health_metrics.dart';
import 'user_profile.dart';
import 'user_profile_service.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final profileService = UserProfileService();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: StreamBuilder<UserProfile?>(
          stream: profileService.watchCurrentUserProfile(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final profile = snapshot.data;
            if (profile == null) {
              return const _ProfileEmptyState();
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _ProfileHeader(),
                  const SizedBox(height: 22),
                  _ProfileTopCard(profile: profile),
                  const SizedBox(height: 22),
                  _SectionCard(
                    title: 'Personal Information',
                    child: Column(
                      children: [
                        _InfoRow(
                          icon: Icons.person_outline_rounded,
                          label: 'Full Name',
                          value: profile.fullName,
                        ),
                        const Divider(height: 28, thickness: 1.2),
                        _InfoRow(
                          icon: Icons.mail_outline_rounded,
                          label: 'Email',
                          value: profile.email,
                        ),
                        const Divider(height: 28, thickness: 1.2),
                        _InfoRow(
                          icon: Icons.calendar_today_outlined,
                          label: 'Date of Birth',
                          value: formatProfileDate(profile.dob),
                        ),
                        const Divider(height: 28, thickness: 1.2),
                        _InfoRow(
                          icon: Icons.wc_rounded,
                          label: 'Gender',
                          value: profile.gender,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  _SectionCard(
                    title: 'Health Information',
                    child: Column(
                      children: [
                        _InfoRow(
                          icon: Icons.height_rounded,
                          label: 'Height',
                          value:
                              '${formatNumber(profile.heightCm, fractionDigits: 0)} cm',
                        ),
                        const Divider(height: 28, thickness: 1.2),
                        _InfoRow(
                          icon: Icons.monitor_weight_outlined,
                          label: 'Weight',
                          value:
                              '${formatNumber(profile.weightKg, fractionDigits: 1)} kg',
                        ),
                        const Divider(height: 28, thickness: 1.2),
                        _InfoRow(
                          icon: Icons.local_fire_department_outlined,
                          label: 'BMR',
                          value:
                              '${formatNumber(profile.bmr, fractionDigits: 0)} kcal',
                        ),
                        const Divider(height: 28, thickness: 1.2),
                        _InfoRow(
                          icon: Icons.track_changes_rounded,
                          label: 'Daily Target',
                          value:
                              '${formatNumber(profile.dailyCalories, fractionDigits: 0)} kcal',
                        ),
                        const Divider(height: 28, thickness: 1.2),
                        _InfoRow(
                          icon: Icons.directions_run_rounded,
                          label: 'Activity Level',
                          value: profile.activityLevel,
                        ),
                        const Divider(height: 28, thickness: 1.2),
                        _InfoRow(
                          icon: Icons.flag_outlined,
                          label: 'Goal',
                          value: profile.goal,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  _SectionCard(
                    title: 'Diet & Conditions',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _PreferenceBanner(preference: profile.dietPreference),
                        const SizedBox(height: 20),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: profile.healthConditions
                              .map((condition) => _TagChip(label: condition))
                              .toList(),
                        ),
                        const SizedBox(height: 18),
                        _DetailBlock(
                          label: 'Allergies',
                          value: profile.allergies.trim().isEmpty
                              ? 'No allergies added'
                              : profile.allergies.trim(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  _SectionCard(
                    title: 'Account',
                    child: Column(
                      children: [
                        _ActionRow(
                          title: 'Meal reminders',
                          subtitle:
                              'Breakfast ${profile.breakfastReminderTime}, lunch ${profile.lunchReminderTime}, dinner ${profile.dinnerReminderTime}',
                          icon: Icons.notifications_active_outlined,
                          onTap: () {},
                        ),
                        const Divider(height: 28, thickness: 1.2),
                        _ActionRow(
                          title: 'Weekly reminder',
                          subtitle:
                              '${profile.weeklyReminderDay} at ${profile.weeklyReminderTime}',
                          icon: Icons.event_repeat_rounded,
                          onTap: () {},
                        ),
                        const Divider(height: 28, thickness: 1.2),
                        _ActionRow(
                          title: 'Reset Password',
                          subtitle:
                              'Send a password reset email to ${profile.email}',
                          icon: Icons.lock_reset_rounded,
                          onTap: () =>
                              _sendPasswordReset(context, profile.email),
                        ),
                        const Divider(height: 28, thickness: 1.2),
                        _ActionRow(
                          title: 'Log Out',
                          subtitle: 'Sign out from your FitViora account',
                          icon: Icons.logout_rounded,
                          isDestructive: true,
                          onTap: _signOut,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Center(
                    child: Text(
                      'FitViora v1.0.0',
                      style: TextStyle(
                        color: Color(0xFF98A2B3),
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _sendPasswordReset(BuildContext context, String email) async {
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Password reset email sent. Check your inbox.'),
          backgroundColor: AppColors.brandGreen,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
    } on FirebaseAuthException catch (_) {
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Unable to send reset email right now.'),
          backgroundColor: const Color(0xFFE53935),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
    }
  }

  Future<void> _signOut() async {
    await FirebaseAuth.instance.signOut();
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Profile',
          style: TextStyle(
            color: AppColors.primaryText,
            fontSize: 36,
            fontWeight: FontWeight.w800,
          ),
        ),
        SizedBox(height: 8),
        Text(
          'Your account, nutrition baseline, and health setup',
          style: TextStyle(
            color: AppColors.secondaryText,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _ProfileTopCard extends StatelessWidget {
  const _ProfileTopCard({required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final badgeColor = bmiCategoryColor(profile.bmiCategory);
    final isCompact = MediaQuery.sizeOf(context).width < 390;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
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
        children: [
          Row(
            children: [
              Container(
                width: 78,
                height: 78,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person_outline_rounded,
                  color: Colors.white,
                  size: 42,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.fullName,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isCompact ? 22 : 26,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      profile.email,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.92),
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                isCompact
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Current BMI',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            formatNumber(profile.bmi),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 30,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Current BMI',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          Text(
                            formatNumber(profile.bmi),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 34,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: badgeColor,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    profile.bmiCategory,
                    style: const TextStyle(
                      color: Color(0xFF083B22),
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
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

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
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
          Text(
            title,
            style: const TextStyle(
              color: AppColors.primaryText,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: const Color(0xFF98A2B3), size: 28),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Color(0xFF667085),
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                value,
                style: const TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PreferenceBanner extends StatelessWidget {
  const _PreferenceBanner({required this.preference});

  final String preference;

  String get _emoji {
    switch (preference) {
      case 'Vegetarian':
        return '🥗';
      case 'Vegan':
        return '🌱';
      case 'Pescatarian':
        return '🐟';
      default:
        return '🍗';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF6F1),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Text(_emoji, style: const TextStyle(fontSize: 28)),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              preference,
              style: const TextStyle(
                color: AppColors.primaryText,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F5F8),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.primaryText,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _DetailBlock extends StatelessWidget {
  const _DetailBlock({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF667085),
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.primaryText,
            fontSize: 17,
            fontWeight: FontWeight.w600,
            height: 1.35,
          ),
        ),
      ],
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
    this.isDestructive = false,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final color = isDestructive
        ? const Color(0xFFE53935)
        : AppColors.primaryText;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: isDestructive
                    ? const Color(0xFFFFEFEF)
                    : const Color(0xFFF3F5F8),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: color,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: color),
          ],
        ),
      ),
    );
  }
}

class _ProfileEmptyState extends StatelessWidget {
  const _ProfileEmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.person_search_rounded,
              size: 72,
              color: AppColors.secondaryText,
            ),
            const SizedBox(height: 16),
            const Text(
              'Profile data not found',
              style: TextStyle(
                color: AppColors.primaryText,
                fontSize: 24,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Sign out and create the account again if the setup was interrupted.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.secondaryText,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => FirebaseAuth.instance.signOut(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.buttonColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: const Text(
                  'Sign Out',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
