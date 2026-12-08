import 'package:flutter_test/flutter_test.dart';
import 'package:sakina_swipe/features/auth/domain/credential_rules.dart';

void main() {
  test('recognises an email address, whatever its case or spacing', () {
    expect(CredentialRules.isEmail(' Reader@Test.dev '), isTrue);
    expect(
      CredentialRules.normaliseEmail(' Reader@Test.dev '),
      'reader@test.dev',
    );
    for (final bad in [
      '',
      'reader',
      'reader@',
      'reader@test',
      'a b@test.dev',
    ]) {
      expect(CredentialRules.isEmail(bad), isFalse, reason: bad);
    }
  });

  test('asks for eight characters with letters and numbers', () {
    expect(CredentialRules.passwordProblem('Abcdefg1'), isNull);
    expect(CredentialRules.passwordProblem('Abc1'), isNotNull);
    expect(CredentialRules.passwordProblem('abcdefghij'), isNotNull);
    expect(CredentialRules.passwordProblem('1234567890'), isNotNull);
  });

  test('a code is exactly its length in digits', () {
    expect(CredentialRules.isCode('123456'), isTrue);
    expect(CredentialRules.isCode(' 123456 '), isTrue);
    expect(CredentialRules.isCode('12345'), isFalse);
    expect(CredentialRules.isCode('1234567'), isFalse);
    expect(CredentialRules.isCode('12a456'), isFalse);
  });
}
