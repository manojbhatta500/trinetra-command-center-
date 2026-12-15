import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:trinetra_command_center/features/invite_verify/controller/invite_verify_controller.dart';
import 'package:trinetra_command_center/features/invite_verify/models/invite_verify_model.dart';
import 'package:trinetra_command_center/features/invite_verify/presentation/invite_verify_view.dart';
import 'package:trinetra_command_center/features/invite_verify/repository/invite_verify_repository.dart';

final successJson = {
  'status': 'success',
  'message': 'code is valid',
  'email': 'new@x.com',
  'user_type': 'Engineer',
};

http.Response reply(int status, Object body) =>
    http.Response(jsonEncode(body), status);

Future<T> withHttp<T>(
  http.Response Function(http.Request request) handler,
  Future<T> Function() body,
) =>
    http.runWithClient(body, () => MockClient((r) async => handler(r)));

void main() {
  test('model reads every field', () {
    final model = InviteVerifyModel.fromJson(successJson);
    expect(model.email, 'new@x.com');
    expect(model.userType, 'Engineer');
    expect(model.toJson(), successJson);
  });

  test('email and code validation', () {
    expect(validateInviteeEmail(' a@x.com '), isNull);
    expect(validateInviteeEmail(''), isNotNull);
    expect(validateInviteeEmail('nope'), isNotNull);
    expect(validateInviteCode(' aB3dE6gH '), isNull);
    expect(validateInviteCode(''), isNotNull);
    expect(validateInviteCode('short'), isNotNull);
    expect(validateInviteCode('aB3d-6gH'), isNotNull);
  });

  test('repository: exact path, no token, first 422 message only', () async {
    late http.Request sent;
    final result = await withHttp((request) {
      sent = request;
      return reply(422, {
        'detail': [
          {'msg': 'bad email'},
          {'msg': 'missing code'},
        ],
      });
    }, () => InviteVerifyRepository().verifyInvite(email: 'a', code: 'b'));

    expect(sent.method, 'POST');
    expect(sent.url.path, '/invite/verify');
    expect(sent.headers.containsKey('Authorization'), isFalse);
    expect(jsonDecode(sent.body), {'email': 'a', 'code': 'b'});
    expect(result.swap().getOrElse(() => ''), 'bad email');
  });

  group('view', () {
    final verified = <Object?>[];
    String? loginEmail;

    Future<void> submit(WidgetTester tester, {String code = 'aB3dE6gH'}) async {
      verified.clear();
      loginEmail = null;
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: InviteVerifyView(
            onVerified: (email, code, role) =>
                verified.addAll([email, code, role]),
            onGoToLogin: (email) => loginEmail = email,
            onClose: () {},
          ),
        ),
      ));
      await tester.enterText(find.byType(TextField).first, ' New@X.com ');
      await tester.enterText(find.byType(TextField).last, code);
      await tester.tap(find.text('Check code'));
      await tester.pumpAndSettle();
    }

    testWidgets('valid code: reports the backend email, keeps code case',
        (tester) async {
      await withHttp((_) => reply(200, successJson), () => submit(tester));
      expect(verified, ['new@x.com', 'aB3dE6gH', 'Engineer']);
    });

    testWidgets('malformed code is not sent', (tester) async {
      await withHttp(
        (_) => throw TestFailure('should not call the API'),
        () => submit(tester, code: 'abc'),
      );
      expect(find.text('The code is 8 letters and numbers'), findsOneWidget);
    });

    testWidgets('wrong code: stays and keeps what was typed', (tester) async {
      await withHttp(
        (_) => reply(400, {'detail': 'invalid invite code'}),
        () => submit(tester),
      );
      expect(find.text('invalid invite code'), findsOneWidget);
      expect(find.text('aB3dE6gH'), findsOneWidget);
      expect(find.text('Sign in'), findsNothing);
      expect(verified, isEmpty);
    });

    testWidgets('no pending invite: offers login', (tester) async {
      await withHttp(
        (_) => reply(400, {'detail': 'no pending invite for this mail'}),
        () => submit(tester),
      );
      await tester.tap(find.text('Sign in'));
      expect(loginEmail, 'New@X.com');
    });

    testWidgets('expired: says to contact the admin', (tester) async {
      await withHttp(
        (_) => reply(
          400,
          {'detail': 'invite code has expired, ask for a new invite'},
        ),
        () => submit(tester),
      );
      expect(find.textContaining('Contact your admin'), findsOneWidget);
    });
  });
}
