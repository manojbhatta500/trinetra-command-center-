import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:trinetra_command_center/features/invite_accept/controller/invite_accept_controller.dart';
import 'package:trinetra_command_center/features/invite_accept/models/invite_accept_model.dart';
import 'package:trinetra_command_center/features/invite_accept/presentation/invite_accept_view.dart';

final successJson = {
  'status': 'success',
  'message': 'account created',
  'user': {'id': 7, 'email': 'New@x.com', 'user_type_id': 6},
};

http.Response reply(int status, Object body) =>
    http.Response(jsonEncode(body), status);

void main() {
  test('model reads every field', () {
    final model = InviteAcceptModel.fromJson(successJson);
    expect(model.user!.id, 7);
    expect(model.user!.email, 'New@x.com');
    expect(model.user!.userTypeId, 6);
    expect(model.toJson(), successJson);
  });

  test('password rules match the backend', () {
    expect(validateNewPassword('12345678'), isNull);
    expect(validateNewPassword(' 123456 '), isNull); // spaces count, no trim
    expect(validateNewPassword('a' * 72), isNull);
    expect(validateNewPassword(''), isNotNull);
    expect(validateNewPassword('1234567'), isNotNull);
    expect(validateNewPassword(' ' * 10), 'Password cannot be only spaces');
    expect(validateNewPassword('a' * 73), isNotNull);
    expect(validateNewPassword('é' * 37), isNotNull); // 74 bytes
    expect(validateRepeatedPassword('a', 'a'), isNull);
    expect(validateRepeatedPassword('a', 'a '), isNotNull);
  });

  group('view', () {
    final accepted = <String>[];
    final requests = <http.Request>[];
    String? loginEmail;
    var changeCode = false;

    /// Opens the view and submits [password]; [respond] answers the request.
    Future<void> submit(
      WidgetTester tester,
      FutureOr<http.Response> Function() respond, {
      String password = ' secret pass ',
      String? repeated,
      bool settle = true,
    }) {
      accepted.clear();
      requests.clear();
      loginEmail = null;
      changeCode = false;
      return http.runWithClient(() async {
        await tester.pumpWidget(MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: InviteAcceptView(
                email: 'new@x.com',
                code: 'aB3dE6gH',
                userType: 'Engineer',
                onAccepted: (email, password) =>
                    accepted.addAll([email, password]),
                onChangeCode: () => changeCode = true,
                onGoToLogin: (email) => loginEmail = email,
                onClose: () {},
              ),
            ),
          ),
        ));
        await tester.enterText(find.byType(TextField).first, password);
        await tester.enterText(
          find.byType(TextField).last,
          repeated ?? password,
        );
        await tester.tap(find.text('Create account'));
        await tester.pump();
        if (settle) await tester.pumpAndSettle();
      }, () => MockClient((request) async {
            requests.add(request);
            return respond();
          }));
    }

    testWidgets('loading, then success with the email from the backend',
        (tester) async {
      final gate = Completer<http.Response>();
      await submit(tester, () => gate.future, settle: false);

      expect(find.text('Joining as Engineer with new@x.com'), findsOneWidget);
      expect(find.text('Creating account...'), findsOneWidget);
      final button =
          tester.widget<ElevatedButton>(find.byType(ElevatedButton));
      expect(button.onPressed, isNull);

      gate.complete(reply(200, successJson));
      await tester.pumpAndSettle();
      expect(accepted, ['New@x.com', ' secret pass ']);
      expect(requests.single.url.path, '/invite/accept');
      expect(requests.single.headers.containsKey('Authorization'), isFalse);
      expect(jsonDecode(requests.single.body), {
        'email': 'new@x.com',
        'code': 'aB3dE6gH',
        'password': ' secret pass ', // not trimmed
      });
    });

    testWidgets('different passwords are not sent', (tester) async {
      await submit(tester, () => reply(200, successJson), repeated: 'other');
      expect(find.text('Passwords do not match'), findsOneWidget);
      expect(requests, isEmpty);
    });

    testWidgets('password error from the backend stays here', (tester) async {
      const detail = 'password cannot be less then 8 characters';
      await submit(tester, () => reply(400, {'detail': detail}));
      expect(find.text(detail), findsOneWidget);
      expect(find.text('Create account'), findsOneWidget);
      expect(accepted, isEmpty);
    });

    testWidgets('account exists: go to login', (tester) async {
      await submit(
        tester,
        () => reply(400, {'detail': 'A user with this email already exists'}),
      );
      await tester.tap(find.text('Sign in'));
      expect(loginEmail, 'new@x.com');
    });

    testWidgets('code no longer valid: go back', (tester) async {
      await submit(tester, () => reply(400, {'detail': 'invalid invite code'}));
      await tester.tap(find.text('Change code'));
      expect(changeCode, isTrue);
    });
  });
}
