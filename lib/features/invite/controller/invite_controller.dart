import 'package:trinetra_command_center/features/invite/models/invite_models.dart';

/// Plain-Dart logic for the invite feature (no Flutter imports).

final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

/// Normalises what the user typed: trimmed and lower-cased.
String normalizeEmail(String input) => input.trim().toLowerCase();

/// Error text for the email field, or null if it is valid.
String? validateInviteEmail(String input) {
  final email = normalizeEmail(input);
  if (email.isEmpty) return 'Enter an email address';
  if (!_emailPattern.hasMatch(email)) return 'Enter a valid email address';
  return null;
}

/// Error text for the role picker, or null if one is chosen.
String? validateUserType(int? userTypeId) =>
    userTypeId == null ? 'Choose a role for this user' : null;

/// Types that can be selected (have both an id and a name).
List<InviteUserType> selectableUserTypes(List<InviteUserType> types) =>
    types.where((t) => t.id != null && (t.name ?? '').isNotEmpty).toList();

/// Message shown after a successful invite.
String inviteSuccessMessage(CreateInviteResponse response, String email) {
  final serverMessage = response.message?.trim() ?? '';
  return serverMessage.isNotEmpty ? serverMessage : 'Invite sent to $email';
}
