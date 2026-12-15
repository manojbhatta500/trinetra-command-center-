import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
// Ships with shared_preferences; only used to fake token storage in tests.
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:trinetra_command_center/blocs/auth/auth_cubit.dart';
import 'package:trinetra_command_center/blocs/my_cred/my_cred_cubit.dart';
import 'package:trinetra_command_center/features/invite_cart/controller/invite_cart_controller.dart';
import 'package:trinetra_command_center/features/invite_cart/models/invite_cart_model.dart';
import 'package:trinetra_command_center/features/invite_cart/presentation/invite_cart_view.dart';
import 'package:trinetra_command_center/features/invite_cart/presentation/widgets/invite_cart_tile.dart';
import 'package:trinetra_command_center/features/invite_cart/repository/invite_cart_repository.dart';
import 'package:trinetra_command_center/presentation/initials/pages/dashboard/screens/dashboard_home_page.dart';
import 'package:trinetra_command_center/presentation/initials/pages/login/login.dart';
import 'package:trinetra_command_center/utils/storage_manager.dart';

Map<String, dynamic> inviteJson(
  int id,
  String email, {
  String role = 'Engineer',
  bool used = false,
  bool expired = false,
}) =>
    {
      'id': id,
      'email': email,
      'user_type_id': 6,
      'user_type': role,
      'invited_by_id': 1,
      'invited_by_email': 'boss@x.com',
      'is_used': used,
      'is_expired': expired,
      'expires_at': '2026-12-17T10:00:00.073181',
      'created_at': '2026-12-15T10:00:00.099628',
    };

http.Response listResponse(List<Map<String, dynamic>> invites) => http.Response(
      jsonEncode({'status': 'success', 'count': invites.length, 'data': invites}),
      200,
    );

http.Response errorResponse(int status, String detail) =>
    http.Response(jsonEncode({'detail': detail}), status);

final sampleInvites = [
  inviteJson(3, 'pending@x.com'),
  inviteJson(2, 'expired@x.com', expired: true),
  inviteJson(1, 'accepted@x.com', role: 'Operator', used: true, expired: true),
];

/// Runs [body] with every http call answered by [handler].
Future<T> withHttp<T>(
  http.Response Function(http.Request request) handler,
  Future<T> Function() body,
) =>
    http.runWithClient(
      body,
      () => MockClient((request) async => handler(request)),
    );

void useWideScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(1400, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> pumpInvites(WidgetTester tester, {VoidCallback? onExpired}) async {
  useWideScreen(tester);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: InviteCartView(onSessionExpired: onExpired ?? () {}),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// The dashboard home page, after its role check (`GET /user/me`) finished.
Future<void> pumpDashboard(WidgetTester tester) async {
  useWideScreen(tester);
  final myCred = MyCredCubit();
  addTearDown(myCred.close);
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthCubit()),
        BlocProvider.value(value: myCred),
      ],
      child: const MaterialApp(home: Scaffold(body: DashboardHomePage())),
    ),
  );
  expect(find.text('Invites'), findsNothing); // role not known yet
  await myCred.get_my_cred('token');
  await tester.pumpAndSettle();
}

http.Response meResponse(String role) => http.Response(
      jsonEncode({
        'status': 'success',
        'user': {'id': 1, 'email': 'a@x.com', 'user_type_id': 99, 'user_type': role},
      }),
      200,
    );

void main() {
  setUp(() async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    await StorageManager.set(StorageManager.tokenKey, 'test-token');
  });

  group('model', () {
    test('reads every field, dates as UTC', () {
      final invite = InviteCartInvite.fromJson(inviteJson(1, 'new@x.com'));
      expect(invite.id, 1);
      expect(invite.email, 'new@x.com');
      expect(invite.userTypeId, 6);
      expect(invite.userType, 'Engineer');
      expect(invite.invitedById, 1);
      expect(invite.invitedByEmail, 'boss@x.com');
      expect(invite.isUsed, isFalse);
      expect(invite.isExpired, isFalse);
      expect(invite.expiresAt, DateTime.utc(2026, 12, 17, 10, 0, 0, 73, 181));
      expect(invite.createdAt, DateTime.utc(2026, 12, 15, 10, 0, 0, 99, 628));
      expect(invite.createdAt!.isUtc, isTrue);
    });
  });

  group('controller', () {
    InviteCartStatus status({bool used = false, bool expired = false}) =>
        inviteStatus(InviteCartInvite(isUsed: used, isExpired: expired));

    test('status label', () {
      expect(status().label, 'Pending');
      expect(status(expired: true).label, 'Expired');
      expect(status(used: true).label, 'Accepted');
      expect(status(used: true, expired: true).label, 'Accepted');
    });

    test('search and status filter', () {
      final invites = sampleInvites.map(InviteCartInvite.fromJson).toList();
      List<int?> ids({String query = '', InviteCartStatus? status}) =>
          filterInvites(invites, query: query, status: status)
              .map((invite) => invite.id)
              .toList();

      expect(ids(), [3, 2, 1]);
      expect(ids(query: ' PENDING@ '), [3]);
      expect(ids(query: 'operator'), [1]);
      expect(ids(query: 'boss'), [3, 2, 1]);
      expect(ids(status: InviteCartStatus.expired), [2]);
      expect(ids(query: 'operator', status: InviteCartStatus.expired), isEmpty);
    });

    test('dates are shown in local time', () {
      final local = DateTime(2026, 12, 17, 9, 5);
      expect(formatInviteDate(local.toUtc()), '17 Dec 2026, 09:05');
      expect(formatInviteDate(null), '-');
    });
  });

  group('repository', () {
    Future<InviteCartFailure> failure(http.Response response) async {
      final result = await withHttp(
        (_) => response,
        () => InviteCartRepository().fetchInvites(),
      );
      return result.fold((f) => f, (_) => throw TestFailure('expected Left'));
    }

    test('success sends the token to the right url', () async {
      late http.Request sent;
      final result = await withHttp((request) {
        sent = request;
        return listResponse(sampleInvites);
      }, () => InviteCartRepository().fetchInvites());

      expect(sent.method, 'GET');
      expect(sent.url.path, '/invite-cart/');
      expect(sent.headers['Authorization'], 'Bearer test-token');
      final model = result.getOrElse(() => throw TestFailure('expected Right'));
      expect(model.count, 3);
      expect(model.data!.map((invite) => invite.id), [3, 2, 1]);
    });

    test('empty list', () async {
      final result = await withHttp(
        (_) => listResponse([]),
        () => InviteCartRepository().fetchInvites(),
      );
      expect(result.getOrElse(() => InviteCartModel()).data, isEmpty);
    });

    test('401 is a session expiry', () async {
      final result = await failure(errorResponse(401, 'Invalid token'));
      expect(result.message, 'Invalid token');
      expect(result.sessionExpired, isTrue);
    });

    test('403 keeps the session', () async {
      final result = await failure(errorResponse(403, 'Superadmin only'));
      expect(result.message, 'Superadmin only');
      expect(result.sessionExpired, isFalse);
    });

    test('no stored token is a session expiry, without a request', () async {
      await StorageManager.remove(StorageManager.tokenKey);
      final result = await withHttp(
        (_) => throw TestFailure('should not call the API'),
        () => InviteCartRepository().fetchInvites(),
      );
      expect(result.fold((f) => f.sessionExpired, (_) => false), isTrue);
    });
  });

  group('screen', () {
    testWidgets('shows invites, search, filter', (tester) async {
      await withHttp((_) => listResponse(sampleInvites), () async {
        await pumpInvites(tester);
        expect(find.text('Invites'), findsOneWidget);
        expect(find.text('3 total'), findsOneWidget);
        expect(find.byType(InviteCartTile), findsNWidgets(3));
        for (final label in ['Pending', 'Expired', 'Accepted']) {
          expect(find.text(label), findsOneWidget);
        }

        await tester.enterText(find.byType(TextField), 'operator');
        await tester.pumpAndSettle();
        expect(find.byType(InviteCartTile), findsOneWidget);
        expect(find.text('accepted@x.com'), findsOneWidget);
        await tester.tap(find.byTooltip('Clear search'));
        await tester.pumpAndSettle();

        await tester.tap(find.widgetWithText(ChoiceChip, 'Expired (1)'));
        await tester.pumpAndSettle();
        expect(find.byType(InviteCartTile), findsOneWidget);
        expect(find.text('expired@x.com'), findsOneWidget);
      });
    });

    testWidgets('empty, then pull to refresh loads new invites', (tester) async {
      var calls = 0;
      await withHttp(
        (_) => listResponse(calls++ == 0 ? [] : sampleInvites),
        () async {
          await pumpInvites(tester);
          expect(find.text('No invites yet'), findsOneWidget);

          await tester.fling(
            find.text('No invites yet'),
            const Offset(0, 400),
            1000,
          );
          await tester.pumpAndSettle();
          expect(calls, 2);
          expect(find.byType(InviteCartTile), findsNWidgets(3));
        },
      );
    });

    testWidgets('403 shows detail, stays logged in, Retry works', (tester) async {
      var calls = 0;
      var expired = false;
      await withHttp(
        (_) => calls++ == 0
            ? errorResponse(403, 'Superadmin only')
            : listResponse(sampleInvites),
        () async {
          await pumpInvites(tester, onExpired: () => expired = true);
          expect(find.text('Superadmin only'), findsOneWidget);
          expect(expired, isFalse);

          await tester.tap(find.text('Retry'));
          await tester.pumpAndSettle();
          expect(find.byType(InviteCartTile), findsNWidgets(3));
        },
      );
    });

    testWidgets('fits a narrow window', (tester) async {
      await withHttp((_) => listResponse(sampleInvites), () async {
        await pumpInvites(tester);
        tester.view.physicalSize = const Size(600, 900);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    });
  });

  group('dashboard card', () {
    testWidgets('hidden for other roles', (tester) async {
      await withHttp((_) => meResponse('Admin'), () async {
        await pumpDashboard(tester);
        expect(find.text('All Users'), findsOneWidget);
        expect(find.text('Invites'), findsNothing);
      });
    });

    testWidgets('Superadmin: card is on the second row, opens and closes a dialog', (tester) async {
      await withHttp(
        (request) => request.url.path == '/user/me'
            ? meResponse('Superadmin')
            : listResponse(sampleInvites),
        () async {
          await pumpDashboard(tester);
          final inviteUser = tester.getTopLeft(find.text('Invite User'));
          final allUsers = tester.getTopLeft(find.text('All Users'));
          final invites = tester.getTopLeft(find.text('Invites'));
          expect(allUsers.dy, inviteUser.dy);
          expect(invites.dy, greaterThan(inviteUser.dy));
          expect(invites.dx, inviteUser.dx);

          await tester.tap(find.text('Invites'));
          await tester.pumpAndSettle();
          expect(find.byType(Dialog), findsOneWidget);
          expect(find.byType(InviteCartTile), findsNWidgets(3));
          // Still on the dashboard: it is visible behind the dialog.
          expect(find.byType(DashboardHomePage), findsOneWidget);

          await tester.tap(find.byTooltip('Close'));
          await tester.pumpAndSettle();
          expect(find.byType(InviteCartView), findsNothing);
        },
      );
    });

    testWidgets('401 clears the token and goes to login', (tester) async {
      await withHttp(
        (request) => request.url.path == '/user/me'
            ? meResponse('Superadmin')
            : errorResponse(401, 'Invalid or expired token'),
        () async {
          await pumpDashboard(tester);
          await tester.tap(find.text('Invites'));
          // The login page animates forever, so pumpAndSettle would time out.
          for (var i = 0; i < 20; i++) {
            await tester.pump(const Duration(milliseconds: 100));
          }
          expect(find.byType(LoginPage), findsOneWidget);
          expect(find.byType(InviteCartView), findsNothing);
          expect(await StorageManager.get(StorageManager.tokenKey), isNull);
        },
      );
    });
  });
}
