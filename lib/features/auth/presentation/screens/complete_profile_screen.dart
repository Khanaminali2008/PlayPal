import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/constants.dart';
import '../../../../app/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/validators/form_validators.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/auth_decoration.dart';
import '../../../profile/domain/entities/profile.dart';
import '../../../profile/domain/entities/skill_level.dart';
import '../../../profile/domain/entities/user_sport.dart';
import '../../../profile/presentation/providers/profile_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_error_banner.dart';
import '../widgets/auth_text_field.dart';

/// Post-verification profile completion screen shown once for newly verified
/// users before entering PlayPal Home.
///
/// - Pre-fills the Full Name collected during registration (never asks the user
///   to re-enter it unnecessarily).
/// - Collects remaining profile details (City, optional Phone, optional
///   primary Sport & Skill Level).
/// - Saves idempotently to `profiles` (keyed by authenticated `auth.uid()`),
///   preventing duplicate profiles even if the verification link is revisited.
/// - Redirects automatically to PlayPal Home (`/venues`) on completion.
class CompleteProfileScreen extends ConsumerStatefulWidget {
  final bool justVerified;
  final String? initialFullName;

  const CompleteProfileScreen({
    super.key,
    this.justVerified = false,
    this.initialFullName,
  });

  @override
  ConsumerState<CompleteProfileScreen> createState() =>
      _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends ConsumerState<CompleteProfileScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _cityController = TextEditingController();
  final _phoneController = TextEditingController();

  static const List<String> _popularSports = [
    'Football',
    'Cricket',
    'Badminton',
    'Tennis',
    'Basketball',
    'Padel',
  ];

  String? _selectedSport;
  SkillLevel _selectedSkill = SkillLevel.beginner;
  bool _isSaving = false;
  String? _errorMessage;

  late final AnimationController _animController;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );
    _animController.forward();

    _prefillFromAvailableSources();
  }

  Future<void> _prefillFromAvailableSources() async {
    final authUser = ref.read(authStateProvider).valueOrNull;
    final pending = await ref.read(pendingVerificationStorageProvider).read();

    final resolvedName = _firstNonEmpty([
      widget.initialFullName,
      authUser?.fullName,
      pending?.fullName,
    ]);

    if (mounted && resolvedName != null && _nameController.text.isEmpty) {
      setState(() => _nameController.text = resolvedName);
    }

    // If a partial profile row already exists, pre-fill its values so nothing
    // is lost or duplicated.
    if (authUser != null) {
      final profileResult =
          await ref.read(getProfileUseCaseProvider).call(userId: authUser.id);
      profileResult.fold((_) {}, (existing) {
        if (!mounted || existing == null) return;
        setState(() {
          if (_nameController.text.isEmpty &&
              existing.fullName?.trim().isNotEmpty == true) {
            _nameController.text = existing.fullName!.trim();
          }
          if (_cityController.text.isEmpty &&
              existing.city?.trim().isNotEmpty == true) {
            _cityController.text = existing.city!.trim();
          }
          if (_phoneController.text.isEmpty &&
              existing.phone?.trim().isNotEmpty == true) {
            _phoneController.text = existing.phone!.trim();
          }
        });
      });
    }
  }

  String? _firstNonEmpty(List<String?> candidates) {
    for (final value in candidates) {
      final trimmed = value?.trim();
      if (trimmed != null && trimmed.isNotEmpty) return trimmed;
    }
    return null;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _cityController.dispose();
    _phoneController.dispose();
    _animController.dispose();
    super.dispose();
  }

  Future<void> _completeSetup({bool skipped = false}) async {
    if (_isSaving) return;

    if (!skipped && !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final authUser = ref.read(authStateProvider).valueOrNull;
    if (authUser == null) {
      setState(() {
        _errorMessage = 'Your session expired. Please log in again.';
      });
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      final pending = await ref.read(pendingVerificationStorageProvider).read();
      final resolvedFullName = _firstNonEmpty([
            _nameController.text,
            authUser.fullName,
            pending?.fullName,
            authUser.email.split('@').first,
          ]) ??
          'Player';

      final city = _cityController.text.trim();
      final phone = _phoneController.text.trim();

      final profile = Profile(
        id: authUser.id,
        fullName: resolvedFullName,
        city: city.isNotEmpty ? city : null,
        phone: phone.isNotEmpty ? phone : null,
      );

      // Idempotent upsert keyed by `authUser.id` — obeys RLS (`auth.uid() = id`)
      // and guarantees a single profile row per user.
      final upsertResult =
          await ref.read(upsertProfileUseCaseProvider).call(profile: profile);

      final savedSuccessfully = upsertResult.fold(
        (failure) {
          if (mounted) {
            setState(() {
              _errorMessage =
                  'Could not save your profile right now. Please check your connection and try again.';
            });
          }
          return false;
        },
        (_) => true,
      );

      if (!savedSuccessfully) return;

      // Ensure optional companion `users` table row safely (never overwrites).
      await ref.read(authRepositoryProvider).ensureLegacyUserRecord(
            userId: authUser.id,
            email: authUser.email,
            fullName: resolvedFullName,
          );

      // Save optional favorite sport if chosen (avoid duplicates).
      if (!skipped && _selectedSport != null) {
        final existingSportsResult = await ref
            .read(getUserSportsUseCaseProvider)
            .call(userId: authUser.id);
        final alreadyHasSport = existingSportsResult.fold(
          (_) => false,
          (sports) => sports.any(
            (s) => s.sportName.toLowerCase() == _selectedSport!.toLowerCase(),
          ),
        );
        if (!alreadyHasSport) {
          await ref.read(addUserSportUseCaseProvider).call(
                sport: UserSport(
                  id: '',
                  userId: authUser.id,
                  sportName: _selectedSport!,
                  skillLevel: _selectedSkill,
                ),
              );
        }
      }

      // Clear temporary pending verification metadata and update providers.
      await ref.read(pendingVerificationProvider.notifier).clear();
      await ref.read(profileNotifierProvider.notifier).loadProfile(authUser.id);
      ref.read(onboardingStatusProvider.notifier).markCompleted();

      if (!mounted) return;
      context.go(AppRoutes.venues);
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasPrefilledName = _nameController.text.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          const AuthDecorationWidget(),
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 12),

                      // ── Top bar with Skip option ───────────────────────────
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          if (widget.justVerified)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.success.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(100),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.verified_rounded,
                                    size: 16,
                                    color: AppColors.success,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Email Verified',
                                    style: GoogleFonts.inter(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.success,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            const SizedBox.shrink(),
                          TextButton(
                            onPressed: _isSaving
                                ? null
                                : () => _completeSetup(skipped: true),
                            child: Text(
                              'Skip for now',
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // ── Avatar badge ───────────────────────────────────────
                      Center(
                        child: Container(
                          width: 84,
                          height: 84,
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withValues(alpha: 0.16),
                                blurRadius: 18,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: hasPrefilledName
                              ? Text(
                                  _nameController.text.trim()[0].toUpperCase(),
                                  style: GoogleFonts.inter(
                                    fontSize: 34,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.primary,
                                  ),
                                )
                              : const Icon(
                                  Icons.sports_soccer_rounded,
                                  size: 40,
                                  color: AppColors.primary,
                                ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // ── Heading ────────────────────────────────────────────
                      Text(
                        'Complete Your Profile',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Tell us where and what you play so we can match you with courts and players nearby.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // ── Error banner ───────────────────────────────────────
                      AuthErrorBanner(message: _errorMessage),
                      if (_errorMessage != null) const SizedBox(height: 12),

                      // ── Full Name (pre-filled from registration) ───────────
                      AuthTextField(
                        controller: _nameController,
                        labelText: 'Full Name',
                        hintText: 'Your full name',
                        prefixIcon: Icons.person_outline_rounded,
                        keyboardType: TextInputType.name,
                        enabled: !_isSaving,
                        textInputAction: TextInputAction.next,
                        validator: FormValidators.validateFullName,
                      ),
                      const SizedBox(height: 16),

                      // ── City ───────────────────────────────────────────────
                      AuthTextField(
                        controller: _cityController,
                        labelText: 'City',
                        hintText: 'e.g. Karachi, Lahore, Islamabad',
                        prefixIcon: Icons.location_on_outlined,
                        keyboardType: TextInputType.text,
                        enabled: !_isSaving,
                        textInputAction: TextInputAction.next,
                        validator: (value) =>
                            FormValidators.validateRequired(value, 'City'),
                      ),
                      const SizedBox(height: 16),

                      // ── Phone Number (Optional) ────────────────────────────
                      AuthTextField(
                        controller: _phoneController,
                        labelText: 'Phone Number (Optional)',
                        hintText: 'e.g. +92 300 1234567',
                        prefixIcon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                        enabled: !_isSaving,
                        textInputAction: TextInputAction.done,
                        validator: FormValidators.validateOptionalPhone,
                      ),
                      const SizedBox(height: 22),

                      // ── Optional Favorite Sport Selector ───────────────────
                      Text(
                        'Favorite Sport (Optional)',
                        style: GoogleFonts.inter(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _popularSports.map((sport) {
                          final selected = _selectedSport == sport;
                          return ChoiceChip(
                            label: Text(sport),
                            selected: selected,
                            selectedColor: AppColors.primaryLight,
                            backgroundColor: AppColors.surfaceSecondary,
                            labelStyle: GoogleFonts.inter(
                              fontSize: 13,
                              fontWeight:
                                  selected ? FontWeight.w700 : FontWeight.w500,
                              color: selected
                                  ? AppColors.primaryDark
                                  : AppColors.textPrimary,
                            ),
                            side: BorderSide(
                              color: selected
                                  ? AppColors.primary
                                  : Colors.transparent,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                AppConstants.borderRadiusSm + 2,
                              ),
                            ),
                            onSelected: _isSaving
                                ? null
                                : (isSelected) {
                                    setState(() {
                                      _selectedSport =
                                          isSelected ? sport : null;
                                    });
                                  },
                          );
                        }).toList(),
                      ),

                      if (_selectedSport != null) ...[
                        const SizedBox(height: 16),
                        Text(
                          'Skill Level',
                          style: GoogleFonts.inter(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: SkillLevel.values.map((level) {
                            final selected = _selectedSkill == level;
                            return ChoiceChip(
                              label: Text(level.label),
                              selected: selected,
                              selectedColor: AppColors.secondaryLight,
                              backgroundColor: AppColors.surfaceSecondary,
                              labelStyle: GoogleFonts.inter(
                                fontSize: 12.5,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: AppColors.textPrimary,
                              ),
                              side: BorderSide(
                                color: selected
                                    ? AppColors.secondaryDark
                                    : Colors.transparent,
                              ),
                              onSelected: _isSaving
                                  ? null
                                  : (_) =>
                                      setState(() => _selectedSkill = level),
                            );
                          }).toList(),
                        ),
                      ],

                      const SizedBox(height: 28),

                      // ── Finish CTA ─────────────────────────────────────────
                      AppButton(
                        label: 'Start Playing ⚡',
                        isLoading: _isSaving,
                        onPressed: _isSaving ? null : () => _completeSetup(),
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
