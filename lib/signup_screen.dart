import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:meal_planing/app_wrapper.dart';

import 'app_colors.dart';
import 'health_metrics.dart';
import 'user_profile.dart';
import 'user_profile_service.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final PageController _pageController = PageController();

  // Form keys — per step validation සඳහා
  final _step0FormKey = GlobalKey<FormState>();
  final _step3FormKey = GlobalKey<FormState>();

  int _currentStep = 0;
  bool _isLoading = false;

  // ── Controllers ──────────────────────────────────────────
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  final TextEditingController _heightController = TextEditingController(
    text: '170',
  );
  final TextEditingController _weightController = TextEditingController(
    text: '70',
  );
  final TextEditingController _allergiesController = TextEditingController();

  // Step 3 — Auth credentials
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  final UserProfileService _userProfileService = UserProfileService();

  // ── Dropdown / Selection state ────────────────────────────
  String? _gender;
  String? _activityLevel;
  String? _dietPreference;
  String? _goal;

  bool _hasDiabetes = false;
  bool _hasHypertension = false;

  // ── Options ───────────────────────────────────────────────
  final List<String> _genderOptions = const ['Male', 'Female', 'Other'];

  final List<String> _activityOptions = const [
    'Sedentary',
    'Lightly Active',
    'Moderately Active',
    'Very Active',
  ];

  final List<_ChoiceItem> _foodOptions = const [
    _ChoiceItem(emoji: '🥗', label: 'Vegetarian'),
    _ChoiceItem(emoji: '🍗', label: 'Non-Vegetarian'),
    _ChoiceItem(emoji: '🌱', label: 'Vegan'),
    _ChoiceItem(emoji: '🐟', label: 'Pescatarian'),
  ];

  final List<_ChoiceItem> _goalOptions = const [
    _ChoiceItem(emoji: '📉', label: 'Weight Loss'),
    _ChoiceItem(emoji: '💪', label: 'Weight Gain'),
    _ChoiceItem(emoji: '⚖️', label: 'Maintenance'),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    _fullNameController.dispose();
    _dobController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _allergiesController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // ── Date Picker ───────────────────────────────────────────
  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000, 1, 1),
      firstDate: DateTime(1940),
      lastDate: DateTime(now.year, now.month, now.day),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.brandGreen,
              onPrimary: Colors.white,
              onSurface: AppColors.primaryText,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      final month = picked.month.toString().padLeft(2, '0');
      final day = picked.day.toString().padLeft(2, '0');
      _dobController.text = '${picked.year}-$month-$day';
      setState(() {});
    }
  }

  // ── Step Validation ───────────────────────────────────────
  bool _validateCurrentStep() {
    switch (_currentStep) {
      case 0:
        // Personal Details form validation
        if (!(_step0FormKey.currentState?.validate() ?? false)) return false;
        if (_gender == null) {
          _showError('Please select your gender.');
          return false;
        }
        if (_activityLevel == null) {
          _showError('Please select your activity level.');
          return false;
        }
        return true;

      case 1:
        // Food Preference — selection required
        if (_dietPreference == null) {
          _showError('Please select your dietary preference.');
          return false;
        }
        return true;

      case 2:
        // Health Conditions — allergies field optional, no required validation
        return true;

      case 3:
        // Goals + Auth credentials
        if (_goal == null) {
          _showError('Please select your health goal.');
          return false;
        }
        if (!(_step3FormKey.currentState?.validate() ?? false)) return false;
        return true;

      default:
        return true;
    }
  }

  // ── Navigation ────────────────────────────────────────────
  void _nextStep() {
    if (!_validateCurrentStep()) return;

    if (_currentStep == 3) {
      _submit();
      return;
    }

    _pageController.nextPage(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  void _goBack() {
    if (_currentStep == 0) {
      Navigator.of(context).maybePop();
      return;
    }
    _pageController.previousPage(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  // ── Firebase Submit ───────────────────────────────────────
  Future<void> _submit() async {
    if (_isLoading) return;
    FocusScope.of(context).unfocus();
    setState(() => _isLoading = true);

    try {
      final credential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
            email: _emailController.text.trim(),
            password: _passwordController.text.trim(),
          );

      final uid = credential.user!.uid;
      await credential.user!.updateDisplayName(_fullNameController.text.trim());

      final heightCm = double.tryParse(_heightController.text.trim()) ?? 0;
      final weightKg = double.tryParse(_weightController.text.trim()) ?? 0;
      final parsedDob = tryParseIsoDate(_dobController.text.trim());
      final age = parsedDob == null ? 18 : calculateAge(parsedDob);
      final bmi = calculateBmi(heightCm: heightCm, weightKg: weightKg);
      final bmiLabel = bmiCategory(bmi);
      final bmr = calculateBmr(
        weightKg: weightKg,
        heightCm: heightCm,
        age: age,
        gender: _gender ?? 'Other',
      );
      final calories = recommendedCalories(
        bmr: bmr,
        activityLevel: _activityLevel ?? 'Sedentary',
        goal: _goal ?? 'Maintenance',
      );

      final profile = UserProfile(
        uid: uid,
        fullName: _fullNameController.text.trim(),
        email: _emailController.text.trim(),
        dob: _dobController.text.trim(),
        gender: _gender ?? '',
        heightCm: heightCm,
        weightKg: weightKg,
        activityLevel: _activityLevel ?? '',
        dietPreference: _dietPreference ?? '',
        goal: _goal ?? '',
        hasDiabetes: _hasDiabetes,
        hasHypertension: _hasHypertension,
        allergies: _allergiesController.text.trim(),
        bmi: bmi,
        bmr: bmr,
        dailyCalories: calories,
        bmiCategory: bmiLabel,
        initialWeightKg: weightKg,
        initialBmi: bmi,
        initialBmiCategory: bmiLabel,
        remindersEnabled: true,
        breakfastReminderTime: '08:00',
        lunchReminderTime: '13:00',
        dinnerReminderTime: '20:00',
        weeklyReminderDay: 'SUN',
        weeklyReminderTime: '19:00',
      );

      await _userProfileService.saveProfile(profile);
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const AppWrapper()),
          (route) => false,
        );
      }
    } on FirebaseAuthException catch (e) {
      String msg;
      switch (e.code) {
        case 'email-already-in-use':
          msg = 'This email is already registered. Please sign in.';
          break;
        case 'weak-password':
          msg = 'Password must be at least 6 characters.';
          break;
        case 'invalid-email':
          msg = 'Please enter a valid email address.';
          break;
        default:
          msg = 'Registration failed. Please try again.';
      }
      _showError(msg);
    } catch (e) {
      _showError('Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ── Snackbars ─────────────────────────────────────────────
  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFFE53935),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        margin: const EdgeInsets.all(18),
      ),
    );
  }

  // ── Build ─────────────────────────────────────────────────
  Widget _buildScrollableStep(Widget child) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 8),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SignupBackButton(onTap: _goBack),
                  const SizedBox(height: 22),
                  _SignupStepHeader(currentStep: _currentStep),
                  const SizedBox(height: 28),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  onPageChanged: (index) {
                    setState(() => _currentStep = index);
                  },
                  children: [
                    _buildScrollableStep(_buildPersonalDetailsStep()),
                    _buildScrollableStep(_buildFoodPreferenceStep()),
                    _buildScrollableStep(_buildHealthConditionsStep()),
                    _buildScrollableStep(_buildGoalsStep()),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
              child: _BottomActionButton(
                label: _currentStep == 3 ? 'Complete Setup' : 'Next',
                isLoading: _isLoading,
                onPressed: _isLoading ? () {} : _nextStep,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Step 0: Personal Details ──────────────────────────────
  Widget _buildPersonalDetailsStep() {
    return Form(
      key: _step0FormKey,
      child: _SignupCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _CardTitle('Personal Details'),
            const SizedBox(height: 34),

            // Full Name
            const _FieldLabel('Full Name'),
            const SizedBox(height: 14),
            _ValidatedInputField(
              controller: _fullNameController,
              hintText: 'Enter your full name',
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Full name is required';
                }
                if (v.trim().length < 2) {
                  return 'Name must be at least 2 characters';
                }
                return null;
              },
            ),
            const SizedBox(height: 26),

            // Date of Birth
            const _FieldLabel('Date of Birth'),
            const SizedBox(height: 14),
            _ValidatedInputField(
              controller: _dobController,
              hintText: 'yyyy-mm-dd',
              readOnly: true,
              onTap: _pickDate,
              hintColor: Colors.black,
              suffix: IconButton(
                onPressed: _pickDate,
                splashRadius: 20,
                icon: const Icon(
                  Icons.calendar_today_outlined,
                  size: 21,
                  color: Color(0xFFBFC5CF),
                ),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Date of birth is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 26),

            // Gender
            const _FieldLabel('Gender'),
            const SizedBox(height: 14),
            _DropdownInputField<String>(
              value: _gender,
              hintText: 'Select gender',
              items: _genderOptions
                  .map(
                    (item) => DropdownMenuItem<String>(
                      value: item,
                      child: Text(item),
                    ),
                  )
                  .toList(),
              onChanged: (value) => setState(() => _gender = value),
            ),
            const SizedBox(height: 26),

            // Height & Weight
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _FieldLabel('Height (cm)'),
                      const SizedBox(height: 14),
                      _ValidatedInputField(
                        controller: _heightController,
                        hintText: '170',
                        keyboardType: TextInputType.number,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return 'Required';
                          final n = double.tryParse(v);
                          if (n == null || n < 50 || n > 300) {
                            return 'Enter valid height';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _FieldLabel('Weight (kg)'),
                      const SizedBox(height: 14),
                      _ValidatedInputField(
                        controller: _weightController,
                        hintText: '70',
                        keyboardType: TextInputType.number,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return 'Required';
                          final n = double.tryParse(v);
                          if (n == null || n < 10 || n > 500) {
                            return 'Enter valid weight';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 26),

            // Activity Level
            const _FieldLabel('Activity Level'),
            const SizedBox(height: 14),
            _DropdownInputField<String>(
              value: _activityLevel,
              hintText: 'Select activity level',
              items: _activityOptions
                  .map(
                    (item) => DropdownMenuItem<String>(
                      value: item,
                      child: Text(item),
                    ),
                  )
                  .toList(),
              onChanged: (value) => setState(() => _activityLevel = value),
            ),
          ],
        ),
      ),
    );
  }

  // ── Step 1: Food Preferences ──────────────────────────────
  Widget _buildFoodPreferenceStep() {
    return _SignupCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _CardTitle('Food Preferences'),
          const SizedBox(height: 34),
          const _SectionDescription('Select your dietary preference'),
          const SizedBox(height: 28),
          ..._foodOptions.map(
            (option) => Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: _SelectionTile(
                emoji: option.emoji,
                title: option.label,
                selected: _dietPreference == option.label,
                onTap: () => setState(() => _dietPreference = option.label),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Step 2: Health Conditions ─────────────────────────────
  Widget _buildHealthConditionsStep() {
    return _SignupCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _CardTitle('Health Conditions'),
          const SizedBox(height: 34),
          const _SectionDescription('Select all that apply'),
          const SizedBox(height: 28),
          _ConditionTile(
            title: 'Diabetes',
            selected: _hasDiabetes,
            onTap: () => setState(() => _hasDiabetes = !_hasDiabetes),
          ),
          const SizedBox(height: 18),
          _ConditionTile(
            title: 'Hypertension',
            selected: _hasHypertension,
            onTap: () => setState(() => _hasHypertension = !_hasHypertension),
          ),
          const SizedBox(height: 28),
          const _FieldLabel('Allergies (Optional)'),
          const SizedBox(height: 14),
          _PlainInputField(
            controller: _allergiesController,
            hintText: 'E.g., Peanuts, Shellfish...',
            maxLines: 4,
            minLines: 4,
            alignTop: true,
          ),
        ],
      ),
    );
  }

  // ── Step 3: Goals + Auth Credentials ─────────────────────
  Widget _buildGoalsStep() {
    return Form(
      key: _step3FormKey,
      child: _SignupCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _CardTitle('Your Goals'),
            const SizedBox(height: 34),
            const _SectionDescription("What's your primary goal?"),
            const SizedBox(height: 28),
            ..._goalOptions.map(
              (option) => Padding(
                padding: const EdgeInsets.only(bottom: 18),
                child: _SelectionTile(
                  emoji: option.emoji,
                  title: option.label,
                  selected: _goal == option.label,
                  onTap: () => setState(() => _goal = option.label),
                ),
              ),
            ),

            // ── Divider ──────────────────────────
            const SizedBox(height: 10),
            const Divider(height: 1, thickness: 1.2, color: Color(0xFFE3E5E8)),
            const SizedBox(height: 28),

            // ── Account Credentials ───────────────
            const _CardTitle('Create Account'),
            const SizedBox(height: 8),
            const _SectionDescription('Set up your login details'),
            const SizedBox(height: 28),

            // Email
            const _FieldLabel('Email Address'),
            const SizedBox(height: 14),
            _ValidatedInputField(
              controller: _emailController,
              hintText: 'your.email@example.com',
              keyboardType: TextInputType.emailAddress,
              prefixIcon: Icons.mail_outline_rounded,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Email is required';
                if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(v.trim())) {
                  return 'Enter a valid email address';
                }
                return null;
              },
            ),
            const SizedBox(height: 26),

            // Password
            const _FieldLabel('Password'),
            const SizedBox(height: 14),
            _ValidatedInputField(
              controller: _passwordController,
              hintText: 'Min. 6 characters',
              obscureText: _obscurePassword,
              prefixIcon: Icons.lock_outline_rounded,
              suffix: IconButton(
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: const Color(0xFF98A2B3),
                  size: 24,
                ),
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Password is required';
                if (v.length < 6) {
                  return 'Password must be at least 6 characters';
                }
                if (!RegExp(r'(?=.*[A-Za-z])(?=.*\d)').hasMatch(v)) {
                  return 'Include at least one letter and one number';
                }
                return null;
              },
            ),
            const SizedBox(height: 26),

            // Confirm Password
            const _FieldLabel('Confirm Password'),
            const SizedBox(height: 14),
            _ValidatedInputField(
              controller: _confirmPasswordController,
              hintText: 'Re-enter your password',
              obscureText: _obscureConfirmPassword,
              prefixIcon: Icons.lock_outline_rounded,
              suffix: IconButton(
                onPressed: () => setState(
                  () => _obscureConfirmPassword = !_obscureConfirmPassword,
                ),
                icon: Icon(
                  _obscureConfirmPassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: const Color(0xFF98A2B3),
                  size: 24,
                ),
              ),
              validator: (v) {
                if (v == null || v.isEmpty) {
                  return 'Please confirm your password';
                }
                if (v != _passwordController.text) {
                  return 'Passwords do not match';
                }
                return null;
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════
// Reusable Widgets
// ════════════════════════════════════════════════════════════

class _SignupBackButton extends StatelessWidget {
  const _SignupBackButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 28,
              color: Color(0xFF4A556B),
            ),
            SizedBox(width: 10),
            Text(
              'Back',
              style: TextStyle(
                color: Color(0xFF4A556B),
                fontSize: 25,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SignupStepHeader extends StatelessWidget {
  const _SignupStepHeader({required this.currentStep});
  final int currentStep;

  static const _icons = <IconData>[
    Icons.person_outline_rounded,
    Icons.restaurant_menu_outlined,
    Icons.favorite_border_rounded,
    Icons.track_changes_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: List.generate(_icons.length * 2 - 1, (index) {
            if (index.isEven) {
              final stepIndex = index ~/ 2;
              final isActive = stepIndex <= currentStep;
              return _ProgressCircle(icon: _icons[stepIndex], active: isActive);
            }
            final lineIndex = index ~/ 2;
            final isFilled = lineIndex < currentStep;
            return Expanded(
              child: Container(
                height: 6,
                margin: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: isFilled
                      ? AppColors.brandGreen
                      : const Color(0xFFDADDE3),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 18),
        Text(
          'Step ${currentStep + 1} of 4',
          style: const TextStyle(
            color: Color(0xFF4A556B),
            fontSize: 24,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _ProgressCircle extends StatelessWidget {
  const _ProgressCircle({required this.icon, required this.active});
  final IconData icon;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 68,
      height: 68,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: active ? AppColors.brandGreen : const Color(0xFFDADDE3),
      ),
      child: Icon(
        icon,
        size: 33,
        color: active ? Colors.white : const Color(0xFF98A2B3),
      ),
    );
  }
}

class _SignupCard extends StatelessWidget {
  const _SignupCard({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 28, 22, 26),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(34),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _CardTitle extends StatelessWidget {
  const _CardTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.primaryText,
        fontSize: 35,
        fontWeight: FontWeight.w800,
        height: 1.05,
      ),
    );
  }
}

class _SectionDescription extends StatelessWidget {
  const _SectionDescription(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: Color(0xFF4C586E),
        fontSize: 26,
        fontWeight: FontWeight.w500,
        height: 1.2,
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: Color(0xFF344054),
        fontSize: 21,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

// Validated field — Form validation සඳහා (TextFormField)
class _ValidatedInputField extends StatelessWidget {
  const _ValidatedInputField({
    required this.controller,
    required this.hintText,
    required this.validator,
    this.keyboardType,
    this.readOnly = false,
    this.onTap,
    this.suffix,
    this.prefixIcon,
    this.obscureText = false,
    this.hintColor,
  });

  final TextEditingController controller;
  final String hintText;
  final String? Function(String?) validator;
  final TextInputType? keyboardType;
  final bool readOnly;
  final VoidCallback? onTap;
  final Widget? suffix;
  final IconData? prefixIcon;
  final bool obscureText;
  final Color? hintColor;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      readOnly: readOnly,
      onTap: onTap,
      keyboardType: keyboardType,
      obscureText: obscureText,
      validator: validator,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      style: const TextStyle(
        color: Colors.black,
        fontSize: 21,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        filled: true,
        fillColor: const Color(0xFFF7F8FA),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          vertical: 22,
          horizontal: 20,
        ),
        prefixIcon: prefixIcon != null
            ? Icon(prefixIcon, color: const Color(0xFF98A2B3), size: 24)
            : null,
        suffixIcon: suffix,
        hintText: hintText,
        hintStyle: TextStyle(
          color: hintColor ?? const Color(0xFF8D8D8D),
          fontSize: 21,
          fontWeight: FontWeight.w500,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: const BorderSide(color: Color(0xFFD8DEE6), width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: const BorderSide(color: Color(0xFFD8DEE6), width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: const BorderSide(color: AppColors.brandGreen, width: 2.0),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: const BorderSide(color: Color(0xFFE53935), width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: const BorderSide(color: Color(0xFFE53935), width: 2.0),
        ),
      ),
    );
  }
}

// Plain field — validation නැති fields සඳහා (plain TextField)
class _PlainInputField extends StatelessWidget {
  const _PlainInputField({
    required this.controller,
    required this.hintText,
    this.maxLines = 1,
    this.minLines,
    this.alignTop = false,
  });

  final TextEditingController controller;
  final String hintText;
  final int maxLines;
  final int? minLines;
  final bool alignTop;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF7F8FA),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFD8DEE6), width: 1.5),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        minLines: minLines,
        style: const TextStyle(
          color: Colors.black,
          fontSize: 21,
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          border: InputBorder.none,
          isDense: true,
          contentPadding: EdgeInsets.fromLTRB(
            20,
            alignTop ? 20 : 22,
            20,
            alignTop ? 20 : 22,
          ),
          hintText: hintText,
          hintStyle: TextStyle(
            color: const Color(0xFF8D8D8D),
            fontSize: 21,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _DropdownInputField<T> extends StatelessWidget {
  const _DropdownInputField({
    required this.value,
    required this.hintText,
    required this.items,
    required this.onChanged,
  });

  final T? value;
  final String hintText;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 82,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F8FA),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFD8DEE6), width: 1.5),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 30,
            color: Colors.black,
          ),
          borderRadius: BorderRadius.circular(18),
          dropdownColor: Colors.white,
          hint: Text(
            hintText,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 21,
              fontWeight: FontWeight.w500,
            ),
          ),
          style: const TextStyle(
            color: Colors.black,
            fontSize: 21,
            fontWeight: FontWeight.w500,
          ),
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _SelectionTile extends StatelessWidget {
  const _SelectionTile({
    required this.emoji,
    required this.title,
    required this.selected,
    required this.onTap,
  });

  final String emoji;
  final String title;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: onTap,
      child: Container(
        height: 122,
        padding: const EdgeInsets.symmetric(horizontal: 22),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.brandGreen.withValues(alpha: 0.06)
              : const Color(0xFFFBFBFC),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected ? AppColors.brandGreen : const Color(0xFFD8DEE6),
            width: selected ? 2 : 1.5,
          ),
        ),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 38)),
            const SizedBox(width: 18),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 23,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (selected)
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.brandGreen,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ConditionTile extends StatelessWidget {
  const _ConditionTile({
    required this.title,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: onTap,
      child: Container(
        height: 112,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          color: const Color(0xFFFBFBFC),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFFD8DEE6), width: 1.5),
        ),
        child: Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(left: 14),
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected
                      ? AppColors.brandGreen
                      : const Color(0xFFC0C6D0),
                  width: 2.5,
                ),
                color: selected ? AppColors.brandGreen : Colors.transparent,
              ),
              child: selected
                  ? const Icon(
                      Icons.check_rounded,
                      size: 24,
                      color: Colors.white,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomActionButton extends StatelessWidget {
  const _BottomActionButton({
    required this.label,
    required this.onPressed,
    required this.isLoading,
  });

  final String label;
  final VoidCallback onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 76,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [AppColors.brandGreen, AppColors.buttonColor],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            foregroundColor: Colors.white,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            textStyle: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          child: isLoading
              ? const SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 3,
                  ),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(label),
                    const SizedBox(width: 10),
                    const Icon(Icons.chevron_right_rounded, size: 30),
                  ],
                ),
        ),
      ),
    );
  }
}

class _ChoiceItem {
  const _ChoiceItem({required this.emoji, required this.label});
  final String emoji;
  final String label;
}
