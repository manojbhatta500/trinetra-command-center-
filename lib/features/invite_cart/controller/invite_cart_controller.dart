import 'package:trinetra_command_center/features/invite_cart/models/invite_cart_model.dart';

/// Plain-Dart logic for the invite_cart feature (no Flutter imports).

enum InviteCartStatus {
  pending('Pending'),
  accepted('Accepted'),
  expired('Expired');

  const InviteCartStatus(this.label);

  final String label;
}

/// Used wins over expired: an accepted invite stays "Accepted" forever.
InviteCartStatus inviteStatus(InviteCartInvite invite) {
  if (invite.isUsed == true) return InviteCartStatus.accepted;
  if (invite.isExpired == true) return InviteCartStatus.expired;
  return InviteCartStatus.pending;
}

/// Filters by a free-text [query] (matches email, role, or inviter) and,
/// when [status] is not null, by status.
List<InviteCartInvite> filterInvites(
  List<InviteCartInvite> invites, {
  String query = '',
  InviteCartStatus? status,
}) {
  final q = query.trim().toLowerCase();
  return invites.where((invite) {
    if (status != null && inviteStatus(invite) != status) return false;
    return [invite.email, invite.userType, invite.invitedByEmail]
        .any((field) => (field ?? '').toLowerCase().contains(q));
  }).toList();
}

int countByStatus(List<InviteCartInvite> invites, InviteCartStatus status) =>
    invites.where((invite) => inviteStatus(invite) == status).length;

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// UTC date -> local `17 Dec 2026, 15:45`. Returns `-` if null.
String formatInviteDate(DateTime? utcDate) {
  if (utcDate == null) return '-';
  final date = utcDate.toLocal();
  String twoDigits(int n) => n.toString().padLeft(2, '0');
  return '${date.day} ${_months[date.month - 1]} ${date.year}, '
      '${twoDigits(date.hour)}:${twoDigits(date.minute)}';
}
