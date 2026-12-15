import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
// Ships with shared_preferences; only used to fake token storage in tests.
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:trinetra_command_center/main.dart';
import 'package:trinetra_command_center/presentation/initials/pages/dashboard/screens/dashboard.dart';
import 'package:trinetra_command_center/presentation/initials/pages/homepage/homepage.dart';
import 'package:trinetra_command_center/presentation/initials/pages/login/login.dart';
import 'package:trinetra_command_center/utils/storage_manager.dart';

void main() {
  /// Runs [body] on the login page of the real app, with a fake backend.
  Future<List<http.Request>> onLoginPage(
    WidgetTester tester,
    Map<String, (int, Object)> replies,
    Future<void> Function() body,
  ) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // Stops the endless background animation, so pumpAndSettle works.
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(
      tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
    );

    final requests = <http.Request>[];
    await http.runWithClient(() async {
      await tester.pumpWidget(const MyApp());
      Navigator.of(tester.element(find.byType(HomePage))).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const LoginPage()),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Use your invite code'));
      await tester.pumpAndSettle();
      await body();
    }, () => MockClient((request) async {
          requests.add(request);
          final (status, json) = replies[request.url.path]!;
          return http.Response(jsonEncode(json), status);
        }));
    return requests;
  }

  Finder dialogField(int index) => find
      .descendant(of: find.byType(Dialog), matching: find.byType(TextField))
      .at(index);

  Future<void> submitCode(WidgetTester tester) async {
    await tester.enterText(dialogField(0), 'new@x.com');
    await tester.enterText(dialogField(1), 'aB3dE6gH');
    await tester.tap(find.text('Check code'));
    await tester.pumpAndSettle();
  }

  final verified = (
    200,
    {
      'status': 'success',
      'message': 'ok',
      'email': 'new@x.com',
      'user_type': 'Engineer',
    },
  );

  testWidgets('invite code -> password -> signed in', (tester) async {
    final requests = await onLoginPage(tester, {
      '/invite/verify': verified,
      '/invite/accept': (
        200,
        {
          'status': 'success',
          'message': 'ok',
          'user': {'id': 7, 'email': 'New@x.com', 'user_type_id': 6},
        },
      ),
      '/user/login': (200, {'status': 'success', 'access_token': 'abc'}),
      '/user/me': (
        200,
        {
          'status': 'success',
          'user': {'id': 7, 'email': 'New@x.com', 'user_type': 'Engineer'},
        },
      ),
    }, () async {
      await submitCode(tester);
      expect(find.text('Create your password'), findsOneWidget);
      await tester.enterText(dialogField(0), 'secret pass');
      await tester.enterText(dialogField(1), 'secret pass');
      await tester.tap(find.text('Create account'));
      await tester.pumpAndSettle();
      expect(find.byType(DashboardPage), findsOneWidget);
      expect(await StorageManager.get(StorageManager.tokenKey), 'abc');
    });

    expect(
      requests.map((request) => request.url.path),
      ['/invite/verify', '/invite/accept', '/user/login', '/user/me'],
    );
    // Login is case sensitive: it must use the email accept returned.
    expect(
      jsonDecode(requests[2].body),
      {'email': 'New@x.com', 'password': 'secret pass'},
    );
  });

  testWidgets('going back keeps the email and code', (tester) async {
    await onLoginPage(tester, {'/invite/verify': verified}, () async {
      await submitCode(tester);
      await tester.tap(find.text('Back to invite code'));
      await tester.pumpAndSettle();
      expect(find.text('new@x.com'), findsOneWidget);
      expect(find.text('aB3dE6gH'), findsOneWidget);
    });
  });

  testWidgets('already used invite: back to login with the email filled in',
      (tester) async {
    final requests = await onLoginPage(tester, {
      '/invite/verify': (400, {'detail': 'no pending invite for this mail'}),
    }, () async {
      await submitCode(tester);
      await tester.tap(
        find.descendant(of: find.byType(Dialog), matching: find.text('Sign in')),
      );
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
      expect(find.byType(LoginPage), findsOneWidget);
      expect(find.text('new@x.com'), findsOneWidget);
    });
    expect(requests, hasLength(1)); // no automatic login attempt
  });
}
