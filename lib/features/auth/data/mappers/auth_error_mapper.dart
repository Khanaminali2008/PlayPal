import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import '../../../../core/errors/failures.dart';

/// Translates raw Supabase Auth, HTTP, and network exceptions into clear,
/// human-friendly [Failure] messages suitable for display in the UI.
abstract final class AuthErrorMapper {
  /// Returns `true` when [error] indicates an unconfirmed email address.
  static bool isEmailNotConfirmed(Object error) {
    if (error is supabase.AuthException) {
      final code = (error.code ?? '').toLowerCase();
      final msg = error.message.toLowerCase();
      return code == 'email_not_confirmed' ||
          msg.contains('email not confirmed');
    }
    return error.toString().toLowerCase().contains('email not confirmed');
  }

  /// Maps any authentication or network exception into a domain [Failure].
  static Failure mapException(Object error) {
    if (error is SocketException) {
      return const NetworkFailure(
        'No internet connection. Please check your network and try again.',
      );
    }
    if (error is TimeoutException) {
      return const NetworkFailure(
        'The request timed out. Please check your connection and try again.',
      );
    }

    if (error is supabase.AuthException) {
      return _mapAuthException(error);
    }

    final raw = error.toString().toLowerCase();
    if (raw.contains('socketexception') ||
        raw.contains('failed host lookup') ||
        raw.contains('clientexception') ||
        raw.contains('network is unreachable') ||
        raw.contains('connection refused') ||
        raw.contains('connection reset')) {
      return const NetworkFailure(
        'Unable to reach PlayPal servers. Please check your internet connection and try again.',
      );
    }

    return const ServerFailure(
      'Something went wrong. Please try again in a moment.',
    );
  }

  /// Maps a deep-link authentication callback error to a user-friendly string.
  static String mapCallbackError(Object error) {
    if (error is supabase.AuthException) {
      final code = (error.code ?? '').toLowerCase();
      final msg = error.message.toLowerCase();

      if (code == 'otp_expired' ||
          msg.contains('expired') ||
          msg.contains('otp_expired')) {
        return 'This verification link has expired. Please request a new verification email.';
      }
      if (msg.contains('code verifier') ||
          msg.contains('pkce') ||
          code == 'flow_state_not_found' ||
          code == 'flow_state_expired') {
        return 'This verification link could not be completed on this device (it may have expired or been requested from another device). Please request a new verification email or log in.';
      }
      if (code == 'access_denied' ||
          msg.contains('invalid') ||
          msg.contains('token')) {
        return 'This verification link is invalid or has already been used. Please request a new verification email or log in.';
      }
    }

    return mapException(error).message;
  }

  static Failure _mapAuthException(supabase.AuthException error) {
    final code = (error.code ?? '').toLowerCase();
    final msg = error.message.toLowerCase();
    final status = error.statusCode ?? '';

    // Email not verified yet
    if (code == 'email_not_confirmed' || msg.contains('email not confirmed')) {
      return const EmailNotConfirmedFailure();
    }

    // Email already registered
    if (code == 'user_already_exists' ||
        code == 'email_exists' ||
        msg.contains('already registered') ||
        msg.contains('already been registered') ||
        msg.contains('user already exists')) {
      return const AuthFailure(
        'An account with this email already exists. Please log in instead or reset your password.',
      );
    }

    // Wrong login credentials
    if (code == 'invalid_credentials' ||
        msg.contains('invalid login credentials') ||
        msg.contains('invalid email or password')) {
      return const AuthFailure(
        'Incorrect email or password. Please double-check and try again.',
      );
    }

    // Rate limiting
    if (code == 'over_email_send_rate_limit' ||
        code == 'over_request_rate_limit' ||
        status == '429' ||
        msg.contains('rate limit') ||
        msg.contains('for security purposes, you can only request this')) {
      return const AuthFailure(
        'Too many email requests. Please wait a minute before trying again.',
      );
    }

    // Expired or invalid OTP / link
    if (code == 'otp_expired' ||
        code == 'flow_state_expired' ||
        msg.contains('expired') ||
        msg.contains('invalid token')) {
      return const AuthFailure(
        'This verification link is invalid or has expired. Please request a new verification email.',
      );
    }

    // Weak password
    if (code == 'weak_password' || msg.contains('password should be')) {
      return const AuthFailure(
        'Please choose a stronger password (at least 8 characters with letters and numbers).',
      );
    }

    // Invalid email format on server
    if (code == 'validation_failed' && msg.contains('email') ||
        code == 'email_address_invalid' ||
        msg.contains('unable to validate email')) {
      return const AuthFailure(
        'Please enter a valid email address.',
      );
    }

    // Signup disabled
    if (code == 'signup_disabled' || msg.contains('signups not allowed')) {
      return const AuthFailure(
        'New registrations are temporarily unavailable. Please try again later.',
      );
    }

    // Missing session
    if (error is supabase.AuthSessionMissingException ||
        code == 'session_not_found' ||
        msg.contains('session missing')) {
      return const AuthFailure(
        'Your session has expired. Please log in again.',
      );
    }

    // Network errors wrapped in AuthRetryableFetchException
    if (error is supabase.AuthRetryableFetchException ||
        msg.contains('socketexception') ||
        msg.contains('failed host lookup') ||
        msg.contains('network')) {
      return const NetworkFailure(
        'No internet connection. Please check your network and try again.',
      );
    }

    return const AuthFailure(
      'Authentication failed. Please check your details and try again.',
    );
  }
}
