// Plain-Dart logic for the invite_verify feature (no Flutter imports).

final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
final _codePattern = RegExp(r'^[A-Za-z0-9]{8}$');

/// Error text for the email field, or null if it is valid.
String? validateInviteeEmail(String input) {
  final email = input.trim();
  if (email.isEmpty) return 'Enter your email';
  if (!_emailPattern.hasMatch(email)) return 'Enter a valid email address';
  return null;
}

/// Error text for the code field, or null if it looks like a code.
/// Spaces around it are ignored (copy-paste), but the case is never changed:
/// upper and lower case matter.
String? validateInviteCode(String input) {
  final code = input.trim();
  if (code.isEmpty) return 'Enter your invite code';
  if (!_codePattern.hasMatch(code)) {
    return 'The code is 8 letters and numbers';
  }
  return null;
}
