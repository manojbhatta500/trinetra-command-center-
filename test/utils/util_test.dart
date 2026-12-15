import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:trinetra_command_center/utils/invite_problem.dart';
import 'package:trinetra_command_center/utils/util.dart';

void main() {
  test('apiErrorMessage reads string, 422 list, and non-JSON bodies', () {
    expect(apiErrorMessage(http.Response('{"detail":"nope"}', 400)), 'nope');
    expect(
      apiErrorMessage(
        http.Response('{"detail":[{"msg":"bad email"},{"msg":"bad id"}]}', 422),
      ),
      'bad email, bad id',
    );
    expect(
      apiErrorMessage(http.Response('<html>', 502)),
      'Request failed (502)',
    );
  });

  test('inviteProblemOf recognises every documented error', () {
    const expected = {
      'invalid invite code': InviteProblem.wrongCode,
      'no pending invite for this mail': InviteProblem.noPendingInvite,
      'invite code has expired, ask for a new invite': InviteProblem.expired,
      'A user with this email already exists': InviteProblem.accountExists,
      'password cannot be only spaces': InviteProblem.other,
    };
    expected.forEach((detail, problem) {
      expect(inviteProblemOf(detail), problem, reason: detail);
    });
  });

  test('parseUtcDate treats dates without a zone as UTC', () {
    final expected = DateTime.utc(2026, 12, 17, 10);
    expect(parseUtcDate('2026-12-17T10:00:00'), expected);
    expect(parseUtcDate('2026-12-17T10:00:00Z'), expected);
    expect(parseUtcDate('2026-12-17T15:45:00+05:45'), expected);
    expect(parseUtcDate('nonsense'), isNull);
    expect(parseUtcDate(null), isNull);
  });

  test('isSuperadmin checks the role name', () {
    expect(isSuperadmin('Superadmin'), isTrue);
    expect(isSuperadmin('Admin'), isFalse);
    expect(isSuperadmin(null), isFalse);
  });
}
