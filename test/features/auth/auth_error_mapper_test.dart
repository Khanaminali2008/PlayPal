import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:play_pal/core/errors/failures.dart';
import 'package:play_pal/features/auth/data/mappers/auth_error_mapper.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('AuthErrorMapper', () {
    test('maps email_not_confirmed to EmailNotConfirmedFailure', () {
      final failure = AuthErrorMapper.mapException(
        const AuthException(
          'Email not confirmed',
          code: 'email_not_confirmed',
        ),
      );
      expect(failure, isA<EmailNotConfirmedFailure>());
      expect(failure.message.toLowerCase(), contains('verify your email'));
    });

    test('maps already registered error to friendly message', () {
      final failure = AuthErrorMapper.mapException(
        const AuthException(
          'User already registered',
          code: 'user_already_exists',
        ),
      );
      expect(failure, isA<AuthFailure>());
      expect(failure.message.toLowerCase(), contains('already exists'));
    });

    test('maps rate limit error cleanly', () {
      final failure = AuthErrorMapper.mapException(
        const AuthException(
          'For security purposes, you can only request this after 60 seconds.',
          statusCode: '429',
          code: 'over_email_send_rate_limit',
        ),
      );
      expect(failure, isA<AuthFailure>());
      expect(failure.message.toLowerCase(), contains('wait a minute'));
    });

    test('maps SocketException and TimeoutException to NetworkFailure', () {
      final socketFailure = AuthErrorMapper.mapException(
        const SocketException('Failed host lookup'),
      );
      expect(socketFailure, isA<NetworkFailure>());

      final timeoutFailure = AuthErrorMapper.mapException(
        TimeoutException('timed out'),
      );
      expect(timeoutFailure, isA<NetworkFailure>());
    });

    test('maps expired and PKCE deep-link callback errors cleanly', () {
      final expiredMessage = AuthErrorMapper.mapCallbackError(
        const AuthException(
          'Email link is invalid or has expired',
          code: 'otp_expired',
        ),
      );
      expect(expiredMessage.toLowerCase(), contains('expired'));

      final pkceMessage = AuthErrorMapper.mapCallbackError(
        const AuthException(
          'Code verifier could not be found in storage',
          code: 'flow_state_not_found',
        ),
      );
      expect(pkceMessage.toLowerCase(), contains('request a new verification'));
    });
  });
}
