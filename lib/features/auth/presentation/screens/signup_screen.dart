import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/validators/form_validators.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/auth_decoration.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_error_banner.dart';
import '../widgets/auth_text_field.dart';

/// Screen allowing new users to register an account with full name, email,
/// and password.
///
/// Responsibilities:
/// - Validates all fields inline using [FormValidators].
/// - Prevents duplicate registration requests via local + controller guards.
/// - Sends verification email via Supabase Auth and navigates directly to
///   [EmailVerificationScreen] when verification is required.
class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isSubmitting = false;

  late final AnimationController _animController;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOut),
    );
    _animController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(authControllerProvider.notifier).clearError();
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _animController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    setState(() => _isSubmitting = true);
    try {
      final fullName = _nameController.text.trim();
      final email = _emailController.text.trim();

      final result = await ref.read(authControllerProvider.notifier).signUp(
            fullName: fullName,
            email: email,
            password: _passwordController.text,
          );

      if (!mounted || result == null) return;

      if (result.requiresEmailVerification) {
        context.go(
          AppRoutes.verifyEmail,
          extra: {
            'email': email,
            'fullName': fullName,
            'justSignedUp': true,
          },
        );
      } else {
        // If auto-confirm is enabled in Supabase, GoRouter transitions
        // automatically to onboarding or home once authStateProvider updates.
        context.go(AppRoutes.onboarding, extra: {'justVerified': true});
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  void _goToLogin() {
    ref.read(authControllerProvider.notifier).clearError();
    context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final isLoading = _isSubmitting || authState.isLoading;
    final errorMessage =
        authState.hasError ? authState.error.toString() : null;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // ── Decorative background ─────────────────────────────────────────
          const AuthDecorationWidget(),

          // ── Main content ──────────────────────────────────────────────────
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 16),

                        // ── Back arrow ──────────────────────────────────────
                        Align(
                          alignment: Alignment.centerLeft,
                          child: IconButton(
                            icon: const Icon(
                              Icons.arrow_back_rounded,
                              color: AppColors.textPrimary,
                            ),
                            onPressed: isLoading ? null : _goToLogin,
                            padding: EdgeInsets.zero,
                          ),
                        ),
                        const SizedBox(height: 8),

                        // ── Title + subtitle ────────────────────────────────
                        Text(
                          'Create Account',
                          style: GoogleFonts.inter(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Join thousands of players today',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 24),

                        // ── Small football illustration ─────────────────────
                        Center(
                          child: Container(
                            width: 88,
                            height: 88,
                            decoration: BoxDecoration(
                              color: AppColors.primaryLight,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color:
                                      AppColors.primary.withValues(alpha: 0.15),
                                  blurRadius: 16,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            alignment: Alignment.center,
                            child: const Text(
                              '⚽',
                              style: TextStyle(fontSize: 44),
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),

                        // ── Error banner ────────────────────────────────────
                        AuthErrorBanner(message: errorMessage),
                        AnimatedSize(
                          duration: const Duration(milliseconds: 250),
                          child: SizedBox(
                            height: errorMessage != null ? 12 : 0,
                          ),
                        ),

                        // ── Full Name ────────────────────────────────────────
                        AuthTextField(
                          controller: _nameController,
                          labelText: 'Full Name',
                          hintText: 'John Doe',
                          prefixIcon: Icons.person_outline_rounded,
                          keyboardType: TextInputType.name,
                          enabled: !isLoading,
                          autofillHints: const [AutofillHints.name],
                          textInputAction: TextInputAction.next,
                          validator: FormValidators.validateFullName,
                        ),
                        const SizedBox(height: 16),

                        // ── Email ────────────────────────────────────────────
                        AuthTextField(
                          controller: _emailController,
                          labelText: 'Email Address',
                          hintText: 'you@example.com',
                          prefixIcon: Icons.email_outlined,
                          keyboardType: TextInputType.emailAddress,
                          enabled: !isLoading,
                          autofillHints: const [AutofillHints.email],
                          textInputAction: TextInputAction.next,
                          validator: FormValidators.validateEmail,
                        ),
                        const SizedBox(height: 16),

                        // ── Password ─────────────────────────────────────────
                        AuthTextField(
                          controller: _passwordController,
                          labelText: 'Password',
                          hintText: 'Min. 8 chars with letters & numbers',
                          prefixIcon: Icons.lock_outline_rounded,
                          isPassword: true,
                          enabled: !isLoading,
                          autofillHints: const [AutofillHints.newPassword],
                          textInputAction: TextInputAction.next,
                          validator:
                              FormValidators.validateRegistrationPassword,
                        ),
                        const SizedBox(height: 16),

                        // ── Confirm Password ─────────────────────────────────
                        AuthTextField(
                          controller: _confirmPasswordController,
                          labelText: 'Confirm Password',
                          hintText: 'Re-enter your password',
                          prefixIcon: Icons.lock_clock_outlined,
                          isPassword: true,
                          enabled: !isLoading,
                          autofillHints: const [AutofillHints.newPassword],
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _submit(),
                          validator: (value) =>
                              FormValidators.validateConfirmPassword(
                            value,
                            _passwordController.text,
                          ),
                        ),
                        const SizedBox(height: 28),

                        // ── CTA button ───────────────────────────────────────
                        AppButton(
                          label: 'Create Account',
                          onPressed: isLoading ? null : _submit,
                          isLoading: isLoading,
                        ),
                        const SizedBox(height: 16),

                        // ── Log in row ───────────────────────────────────────
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Already have an account?',
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            TextButton(
                              onPressed: isLoading ? null : _goToLogin,
                              style: TextButton.styleFrom(
                                minimumSize: Size.zero,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                ),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: Text(
                                'Log In',
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),
                      ],
                    ),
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
