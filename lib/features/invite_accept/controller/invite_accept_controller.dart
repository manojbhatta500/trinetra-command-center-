import 'dart:convert';

/// Plain-Dart logic for the invite_accept feature (no Flutter imports).

/// Error text for the password field, or null if it is valid. Same limits as
/// the backend. The password is never trimmed.
String? validateNewPassword(String password) {
  if (password.isEmpty) return 'Choose a password';
  if (password.trim().isEmpty) return 'Password cannot be only spaces';
  if (password.runes.length < 8) return 'Use at least 8 characters';
  // The limit is 72 bytes: accents and emoji count as more than one.
  if (utf8.encode(password).length > 72) {
    return 'Password is too long, maximum is 72 characters';
  }
  return null;
}

/// Error text for the "repeat password" field, or null if it matches.
String? validateRepeatedPassword(String password, String repeated) =>
    password == repeated ? null : 'Passwords do not match';
