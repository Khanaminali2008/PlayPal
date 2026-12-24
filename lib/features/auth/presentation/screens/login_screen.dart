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
import '../widgets/auth_logo.dart';
import '../widgets/auth_text_field.dart';

/// Screen that allows existing users to sign in with email and password.
///
/// Responsibilities:
/// - Renders the login form (email + password).
/// - Delegates the login action to [AuthController] via [authControllerProvider].
/// - Displays inline errors via [AuthErrorBanner], including a one-tap link
///   to [EmailVerificationScreen] if the user has not yet verified their email.
/// - Navigation on success is handled reactively by GoRouter in [router.dart].
class LoginScreen extends ConsumerStatefulWidget {
  final String? initialEmail;

  const LoginScreen({super.key, this.initialEmail});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  final _passwordController = TextEditingController();

  late final AnimationController _animController;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.initialEmail ?? '');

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
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _animController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    await ref.read(authControllerProvider.notifier).login(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
  }

  void _openVerificationForUnconfirmed(String email) {
    ref.read(authControllerProvider.notifier).clearError();
    context.go(
      AppRoutes.verifyEmail,
      extra: {
        'email': email,
        'justSignedUp': false,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final callbackError = ref.watch(authCallbackErrorProvider);
    final unconfirmedEmail = ref.watch(unconfirmedLoginEmailProvider);
    final isLoading = authState.isLoading;
    final errorMessage = authState.hasError
        ? authState.error.toString()
        : callbackError;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // ── Decorative background ─────────────────────────────────────────
          const AuthDecorationWidget(),

          // ── Main scrollable content ───────────────────────────────────────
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
                        const SizedBox(height: 48),

                        // ── Illustration + logo ─────────────────────────────
                        const AuthLogo(
                          tagline: 'Connect. Book. Play.',
                          illustrationSize: 130,
                        ),
                        const SizedBox(height: 40),

                        // ── Error banner ────────────────────────────────────
                        AuthErrorBanner(message: errorMessage),
                        if (unconfirmedEmail != null) ...[
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: isLoading
                                  ? null
                                  : () => _openVerificationForUnconfirmed(
                                        unconfirmedEmail,
                                      ),
                              icon: const Icon(
                                Icons.mark_email_unread_outlined,
                                size: 16,
                                color: AppColors.primary,
                              ),
                              label: Text(
                                'Verify Email / Resend Link',
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ),
                        ],
                        AnimatedSize(
                          duration: const Duration(milliseconds: 250),
                          child: SizedBox(
                            height: errorMessage != null ? 12 : 0,
                          ),
                        ),

                        // ── Email ────────────────────────────────────────────
                        AuthTextField(
                          controller: _emailController,
                          labelText: 'Email Address',
                          hintText: 'you@example.com',
                          prefixIcon: Icons.email_outlined,
                          keyboardType: TextInputType.emailAddress,
                          enabled: !isLoading,
                          autofillHints: const [AutofillHints.email],
                          validator: FormValidators.validateEmail,
                        ),
                        const SizedBox(height: 16),

                        // ── Password ─────────────────────────────────────────
                        AuthTextField(
                          controller: _passwordController,
                          labelText: 'Password',
                          hintText: 'Your password',
                          prefixIcon: Icons.lock_outline_rounded,
                          isPassword: true,
                          enabled: !isLoading,
                          autofillHints: const [AutofillHints.password],
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _submit(),
                          validator: FormValidators.validatePassword,
                        ),
                        const SizedBox(height: 8),

                        // ── Forgot password ──────────────────────────────────
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: isLoading
                                ? null
                                : () {
                                    ref
                                        .read(authControllerProvider.notifier)
                                        .clearError();
                                    context.push(AppRoutes.forgotPassword);
                                  },
                            style: TextButton.styleFrom(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 4),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Text(
                              'Forgot Password?',
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // ── CTA button ───────────────────────────────────────
                        AppButton(
                          label: "Let's Play! ⚡",
                          onPressed: isLoading ? null : _submit,
                          isLoading: isLoading,
                        ),
                        const SizedBox(height: 16),

                        // ── Sign-up row ──────────────────────────────────────
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Don't have an account?",
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            TextButton(
                              onPressed: isLoading
                                  ? null
                                  : () {
                                      ref
                                          .read(authControllerProvider.notifier)
                                          .clearError();
                                      context.go(AppRoutes.signup);
                                    },
                              style: TextButton.styleFrom(
                                minimumSize: Size.zero,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                ),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: Text(
                                'Sign Up',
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
