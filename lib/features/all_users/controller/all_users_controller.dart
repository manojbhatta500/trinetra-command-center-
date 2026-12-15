import 'package:trinetra_command_center/features/all_users/models/all_users_model.dart';
import 'package:trinetra_command_center/utils/util.dart';

/// Plain-Dart logic for the all_users feature (no Flutter imports).

/// Filters by a free-text [query] (matches email, user type, or id) and,
/// when [userType] is not null, by exact user type.
List<AllUsersUser> filterUsers(
  List<AllUsersUser> users, {
  String query = '',
  String? userType,
}) {
  final q = query.trim().toLowerCase();
  return users.where((user) {
    if (userType != null && user.userType != userType) return false;
    if (q.isEmpty) return true;
    return (user.email ?? '').toLowerCase().contains(q) ||
        (user.userType ?? '').toLowerCase().contains(q) ||
        (user.id?.toString() ?? '') == q;
  }).toList();
}

/// Distinct user types present in [users], sorted, for the filter chips.
List<String> userTypesOf(List<AllUsersUser> users) {
  final types = users
      .map((user) => user.userType)
      .whereType<String>()
      .where((type) => type.isNotEmpty)
      .toSet()
      .toList()
    ..sort();
  return types;
}

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// UTC `2026-11-19T13:48:52.937856` -> local `19 Nov 2026`.
/// Returns `-` if unparseable.
String formatJoinedDate(String? createdAt) {
  final date = parseUtcDate(createdAt)?.toLocal();
  if (date == null) return '-';
  return '${date.day} ${_months[date.month - 1]} ${date.year}';
}

/// First letter of the email, upper-cased, for the avatar.
String userInitial(AllUsersUser user) {
  final email = user.email?.trim() ?? '';
  return email.isEmpty ? '?' : email[0].toUpperCase();
}
