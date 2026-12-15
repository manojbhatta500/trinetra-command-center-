/// What went wrong with an invite code, so the UI can offer the right next
/// step. Shared by the invite_verify and invite_accept features.
enum InviteProblem {
  /// Retype the code.
  wrongCode,

  /// Wrong email, or the code was already used: offer login.
  noPendingInvite,

  /// Only the admin can help: ask for a new invite.
  expired,

  /// The account is already there: go to login.
  accountExists,

  /// Anything else: just show the message.
  other,
}

/// The backend only tells these apart by the `detail` text.
InviteProblem inviteProblemOf(String detail) {
  final text = detail.toLowerCase();
  if (text.contains('invalid invite code')) return InviteProblem.wrongCode;
  if (text.contains('no pending invite')) return InviteProblem.noPendingInvite;
  if (text.contains('invite code has expired')) return InviteProblem.expired;
  if (text.contains('already exists')) return InviteProblem.accountExists;
  return InviteProblem.other;
}
