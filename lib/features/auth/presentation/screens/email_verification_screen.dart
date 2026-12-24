import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/constants.dart';
import '../../../../app/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/auth_decoration.dart';
import '../../domain/entities/auth_user.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_error_banner.dart';

/// Dedicated screen displayed immediately after sign-up (or when returning to
/// the app with an unverified account) instructing the user to verify their
/// email via the Supabase verification link.
///
/// Features:
/// - Displays the registered email address clearly.
/// - Resends verification emails with a live countdown cooldown timer.
/// - Checks real Supabase verification status (never fakes verification).
/// - Surfaces expired/invalid deep-link callback errors cleanly inline.
/// - Automatically transitions to a verified confirmation state and redirects
///   into profile onboarding (or PlayPal Home) as soon as Supabase confirms
///   the email and establishes the session.
class EmailVerificationScreen extends ConsumerStatefulWidget {
  final String? email;
  final String? fullName;
  final bool justSignedUp;

  const EmailVerificationScreen({
    super.key,
    this.email,
    this.fullName,
    this.justSignedUp = false,
  });

  @override
  ConsumerState<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState
    extends ConsumerState<EmailVerificationScreen>
    with SingleTickerProviderStateMixin {
  Timer? _cooldownTimer;
  Timer? _autoRedirectTimer;

  int _cooldownSeconds = 0;
  bool _isChecking = false;
  bool _isResending = false;
  bool _isVerified = false;
  bool _hasRedirected = false;

  String? _statusMessage;
  String? _infoMessage;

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

    if (widget.justSignedUp) {
      _startCooldown(AppConstants.initialResendCooldownDuration.inSeconds);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final currentUser = ref.read(authStateProvider).valueOrNull;
      if (currentUser != null && currentUser.isEmailVerified) {
        _handleVerified(currentUser);
      }
    });
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    _autoRedirectTimer?.cancel();
    _animController.dispose();
    super.dispose();
  }

  String get _resolvedEmail {
    final fromWidget = widget.email?.trim();
    if (fromWidget != null && fromWidget.isNotEmpty) return fromWidget;
    final fromPending =
        ref.read(pendingVerificationProvider).valueOrNull?.email;
    if (fromPending != null && fromPending.isNotEmpty) return fromPending;
    return ref.read(authStateProvider).valueOrNull?.email ?? '';
  }

  void _startCooldown(int seconds) {
    _cooldownTimer?.cancel();
    setState(() => _cooldownSeconds = seconds);
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_cooldownSeconds <= 1) {
        timer.cancel();
        setState(() => _cooldownSeconds = 0);
      } else {
        setState(() => _cooldownSeconds -= 1);
      }
    });
  }

  Future<void> _handleResend() async {
    final email = _resolvedEmail;
    if (email.isEmpty || _cooldownSeconds > 0 || _isResending || _isVerified) {
      return;
    }

    setState(() {
      _isResending = true;
      _statusMessage = null;
      _infoMessage = null;
    });

    final success = await ref
        .read(authControllerProvider.notifier)
        .resendVerificationEmail(email: email);

    if (!mounted) return;
    setState(() => _isResending = false);

    if (success) {
      setState(() {
        _statusMessage =
            'Verification email resent! Please check your inbox and spam folder.';
      });
      _startCooldown(AppConstants.resendCooldownDuration.inSeconds);
    }
  }

  Future<void> _handleCheckStatus() async {
    if (_isChecking || _isVerified) return;

    setState(() {
      _isChecking = true;
      _statusMessage = null;
      _infoMessage = null;
    });

    final verifiedUser =
        await ref.read(authControllerProvider.notifier).checkVerificationStatus();

    if (!mounted) return;
    setState(() => _isChecking = false);

    if (verifiedUser != null && verifiedUser.isEmailVerified) {
      _handleVerified(verifiedUser);
    } else if (!ref.read(authControllerProvider).hasError) {
      // Do NOT falsely claim verification — clearly guide the user.
      setState(() {
        _infoMessage =
            "We haven't received a verified session on this device yet. Open the verification link from your email on this phone — or if you verified on another device, tap Log In below.";
      });
    }
  }

  void _handleVerified(AuthUser user) {
    if (_isVerified) return;
    setState(() {
      _isVerified = true;
      _statusMessage = null;
      _infoMessage = null;
    });
    ref.read(authCallbackErrorProvider.notifier).clear();

    _autoRedirectTimer?.cancel();
    _autoRedirectTimer = Timer(const Duration(milliseconds: 1200), () {
      if (mounted) {
        _proceedAfterVerification();
      }
    });
  }

  Future<void> _proceedAfterVerification() async {
    if (_hasRedirected || !mounted) return;
    _hasRedirected = true;

    final onboardingStatus = await ref
        .read(onboardingStatusProvider.future)
        .catchError((_) => OnboardingStatus.needsOnboarding);

    if (!mounted) return;

    if (onboardingStatus == OnboardingStatus.needsOnboarding) {
      context.go(
        AppRoutes.onboarding,
        extra: {
          'justVerified': true,
          'fullName': widget.fullName,
        },
      );
    } else {
      context.go(AppRoutes.venues);
    }
  }

  Future<void> _handleChangeEmail() async {
    ref.read(authControllerProvider.notifier).clearError();
    await ref.read(pendingVerificationProvider.notifier).clear();
    if (!mounted) return;
    context.go(AppRoutes.signup);
  }

  Future<void> _handleGoToLogin() async {
    final email = _resolvedEmail;
    ref.read(authControllerProvider.notifier).clearError();
    await ref.read(pendingVerificationProvider.notifier).clear();
    if (!mounted) return;
    context.go(
      AppRoutes.login,
      extra: email.isNotEmpty ? {'email': email} : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    // React automatically when Supabase establishes a verified session from
    // the incoming verification deep link.
    ref.listen<AsyncValue<AuthUser?>>(authStateProvider, (previous, next) {
      final user = next.valueOrNull;
      if (user != null && user.isEmailVerified) {
        _handleVerified(user);
      }
    });

    final authControllerState = ref.watch(authControllerProvider);
    final callbackError = ref.watch(authCallbackErrorProvider);
    final pendingEmail =
        ref.watch(pendingVerificationProvider).valueOrNull?.email;
    final displayEmail = (widget.email?.trim().isNotEmpty == true)
        ? widget.email!.trim()
        : (pendingEmail ??
            ref.watch(authStateProvider).valueOrNull?.email ??
            'your email address');

    final errorMessage = _isVerified
        ? null
        : (callbackError ??
            (authControllerState.hasError
                ? authControllerState.error.toString()
                : null));

    final isBusy = _isChecking || _isResending;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          const AuthDecorationWidget(),
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: IntrinsicHeight(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const SizedBox(height: 16),

                            // ── Back / Change Email button ───────────────────
                            if (!_isVerified)
                              Align(
                                alignment: Alignment.centerLeft,
                                child: IconButton(
                                  icon: const Icon(
                                    Icons.arrow_back_rounded,
                                    color: AppColors.textPrimary,
                                  ),
                                  tooltip: 'Change email',
                                  onPressed: isBusy ? null : _handleChangeEmail,
                                  padding: EdgeInsets.zero,
                                ),
                              )
                            else
                              const SizedBox(height: 48),

                            const Spacer(),

                            // ── Animated Verification Illustration ───────────
                            Center(
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 350),
                                transitionBuilder: (child, animation) =>
                                    ScaleTransition(
                                  scale: CurvedAnimation(
                                    parent: animation,
                                    curve: Curves.easeOutBack,
                                  ),
                                  child: FadeTransition(
                                    opacity: animation,
                                    child: child,
                                  ),
                                ),
                                child: _isVerified
                                    ? Container(
                                        key: const ValueKey('verified_icon'),
                                        width: 108,
                                        height: 108,
                                        decoration: BoxDecoration(
                                          color: AppColors.success
                                              .withValues(alpha: 0.14),
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(
                                              color: AppColors.success
                                                  .withValues(alpha: 0.2),
                                              blurRadius: 24,
                                              offset: const Offset(0, 8),
                                            ),
                                          ],
                                        ),
                                        alignment: Alignment.center,
                                        child: const Icon(
                                          Icons.verified_rounded,
                                          size: 56,
                                          color: AppColors.success,
                                        ),
                                      )
                                    : Container(
                                        key: const ValueKey('pending_icon'),
                                        width: 108,
                                        height: 108,
                                        decoration: BoxDecoration(
                                          color: AppColors.primaryLight,
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(
                                              color: AppColors.primary
                                                  .withValues(alpha: 0.18),
                                              blurRadius: 24,
                                              offset: const Offset(0, 8),
                                            ),
                                          ],
                                        ),
                                        alignment: Alignment.center,
                                        child: const Icon(
                                          Icons.mark_email_unread_rounded,
                                          size: 50,
                                          color: AppColors.primary,
                                        ),
                                      ),
                              ),
                            ),
                            const SizedBox(height: 28),

                            // ── Heading ──────────────────────────────────────
                            Text(
                              _isVerified
                                  ? 'Email Verified!'
                                  : 'Check Your Email',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.inter(
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 12),

                            // ── Subtitle ─────────────────────────────────────
                            Text(
                              _isVerified
                                  ? 'Your email has been confirmed. Taking you into PlayPal now...'
                                  : "We've sent a verification link to your email address. Please check your inbox and verify your email address to continue.",
                              textAlign: TextAlign.center,
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                color: AppColors.textSecondary,
                                height: 1.55,
                              ),
                            ),
                            const SizedBox(height: 20),

                            // ── Registered Email Pill ────────────────────────
                            Center(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: _isVerified
                                      ? AppColors.success
                                          .withValues(alpha: 0.1)
                                      : AppColors.primaryLight,
                                  borderRadius: BorderRadius.circular(100),
                                  border: Border.all(
                                    color: (_isVerified
                                            ? AppColors.success
                                            : AppColors.primary)
                                        .withValues(alpha: 0.25),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      _isVerified
                                          ? Icons.check_circle_rounded
                                          : Icons.email_outlined,
                                      size: 16,
                                      color: _isVerified
                                          ? AppColors.success
                                          : AppColors.primaryDark,
                                    ),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: Text(
                                        displayEmail,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.inter(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: _isVerified
                                              ? AppColors.success
                                              : AppColors.primaryDark,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),

                            if (_isVerified) ...[
                              AppButton(
                                label: 'Continue',
                                leadingIcon: Icons.arrow_forward_rounded,
                                onPressed: _proceedAfterVerification,
                              ),
                            ] else ...[
                              // ── Error Banner ───────────────────────────────
                              AuthErrorBanner(message: errorMessage),
                              if (errorMessage != null)
                                const SizedBox(height: 12),

                              // ── Success Banner (Email Resent) ──────────────
                              if (_statusMessage != null) ...[
                                _StatusNoticeCard(
                                  message: _statusMessage!,
                                  icon: Icons.check_circle_outline_rounded,
                                  color: AppColors.success,
                                ),
                                const SizedBox(height: 12),
                              ],

                              // ── Info Banner (Not yet verified on device) ───
                              if (_infoMessage != null) ...[
                                _StatusNoticeCard(
                                  message: _infoMessage!,
                                  icon: Icons.info_outline_rounded,
                                  color: AppColors.info,
                                ),
                                const SizedBox(height: 12),
                              ],

                              // ── Helpful Tip Card ───────────────────────────
                              Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceSecondary,
                                  borderRadius: BorderRadius.circular(
                                    AppConstants.borderRadiusMd,
                                  ),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(
                                      Icons.tips_and_updates_outlined,
                                      size: 18,
                                      color: AppColors.primary,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        "Tap the link in the email on this phone to return to PlayPal automatically. Don't see it? Check your spam or junk folder.",
                                        style: GoogleFonts.inter(
                                          fontSize: 12.5,
                                          color: AppColors.textSecondary,
                                          height: 1.45,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 24),

                              // ── Check Verification Status CTA ──────────────
                              AppButton(
                                label: "I've Verified My Email",
                                leadingIcon: Icons.refresh_rounded,
                                isLoading: _isChecking,
                                onPressed: isBusy ? null : _handleCheckStatus,
                              ),
                              const SizedBox(height: 12),

                              // ── Resend Email Button with Cooldown ──────────
                              AppButton.outline(
                                label: _cooldownSeconds > 0
                                    ? 'Resend Email in ${_cooldownSeconds}s'
                                    : 'Resend Verification Email',
                                leadingIcon: _cooldownSeconds > 0
                                    ? Icons.timer_outlined
                                    : Icons.send_rounded,
                                isLoading: _isResending,
                                onPressed: (isBusy || _cooldownSeconds > 0)
                                    ? null
                                    : _handleResend,
                              ),
                              const SizedBox(height: 20),

                              // ── Secondary Actions: Change Email / Log In ───
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  TextButton(
                                    onPressed:
                                        isBusy ? null : _handleChangeEmail,
                                    child: Text(
                                      'Change Email',
                                      style: GoogleFonts.inter(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    width: 4,
                                    height: 4,
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    decoration: const BoxDecoration(
                                      color: AppColors.textHint,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: isBusy ? null : _handleGoToLogin,
                                    child: Text(
                                      'Back to Log In',
                                      style: GoogleFonts.inter(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],

                            const Spacer(),
                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusNoticeCard extends StatelessWidget {
  final String message;
  final IconData icon;
  final Color color;

  const _StatusNoticeCard({
    required this.message,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusMd),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: GoogleFonts.inter(
                fontSize: 13,
                color: AppColors.textPrimary,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
