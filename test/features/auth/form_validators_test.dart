import 'package:flutter_test/flutter_test.dart';
import 'package:play_pal/core/validators/form_validators.dart';

void main() {
  group('FormValidators', () {
    test('validateFullName enforces non-empty and minimum length', () {
      expect(FormValidators.validateFullName(null), isNotNull);
      expect(FormValidators.validateFullName('   '), isNotNull);
      expect(FormValidators.validateFullName('A'), isNotNull);
      expect(FormValidators.validateFullName('Amin Khan'), isNull);
    });

    test('validateEmail validates standard and modern TLD email addresses', () {
      expect(FormValidators.validateEmail(''), isNotNull);
      expect(FormValidators.validateEmail('not-an-email'), isNotNull);
      expect(FormValidators.validateEmail('user@domain'), isNotNull);
      expect(FormValidators.validateEmail('player@playpal.com'), isNull);
      expect(FormValidators.validateEmail('player.1@club.sports'), isNull);
    });

    test('validateRegistrationPassword requires 8+ chars with letters & digits',
        () {
      expect(FormValidators.validateRegistrationPassword(''), isNotNull);
      expect(FormValidators.validateRegistrationPassword('abc123'), isNotNull);
      expect(
        FormValidators.validateRegistrationPassword('onlyletters'),
        isNotNull,
      );
      expect(
        FormValidators.validateRegistrationPassword('12345678'),
        isNotNull,
      );
      expect(
        FormValidators.validateRegistrationPassword('PlayPal123'),
        isNull,
      );
    });

    test('validateConfirmPassword checks equality', () {
      expect(
        FormValidators.validateConfirmPassword('', 'PlayPal123'),
        isNotNull,
      );
      expect(
        FormValidators.validateConfirmPassword('Mismatch1', 'PlayPal123'),
        isNotNull,
      );
      expect(
        FormValidators.validateConfirmPassword('PlayPal123', 'PlayPal123'),
        isNull,
      );
    });

    test('validateOptionalPhone allows empty or valid phone strings', () {
      expect(FormValidators.validateOptionalPhone(''), isNull);
      expect(FormValidators.validateOptionalPhone('123'), isNotNull);
      expect(FormValidators.validateOptionalPhone('+92 300 1234567'), isNull);
    });
  });
}
