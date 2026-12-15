import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trinetra_command_center/features/all_users/bloc/all_users_cubit.dart';
import 'package:trinetra_command_center/features/all_users/controller/all_users_controller.dart';
import 'package:trinetra_command_center/features/all_users/models/all_users_model.dart';
import 'package:trinetra_command_center/features/all_users/presentation/all_users_view.dart';
import 'package:trinetra_command_center/features/all_users/presentation/widgets/user_tile.dart';
import 'package:trinetra_command_center/features/all_users/repository/all_users_repository.dart';

/// Same shape as the real `GET /all-users/` response (fake emails).
final sampleJson = <String, dynamic>{
  'status': 'success',
  'count': 4,
  'data': [
    {'id': 1, 'email': 'alpha@example.com', 'user_type_id': 5, 'user_type': 'Superadmin', 'created_at': '2026-11-19T13:48:52.937856'},
    {'id': 2, 'email': 'bravo@example.com', 'user_type_id': 5, 'user_type': 'Superadmin', 'created_at': '2026-11-23T17:02:25.889834'},
    {'id': 3, 'email': 'charlie@example.com', 'user_type_id': 2, 'user_type': 'Operator', 'created_at': '2026-11-23T17:42:52.915892'},
    {'id': 14, 'email': 'delta@example.com', 'user_type_id': 2, 'user_type': 'Operator', 'created_at': 'not-a-date'},
  ],
};

class FakeAllUsersRepository extends AllUsersRepository {
  FakeAllUsersRepository(this.results);

  /// Returned in order, one per call.
  final List<Either<String, AllUsersModel>> results;
  int calls = 0;
  Completer<void>? gate;

  @override
  Future<Either<String, AllUsersModel>> fetchAllUsers() async {
    if (gate != null) await gate!.future;
    return results[calls++];
  }
}

Future<void> pumpView(WidgetTester tester, FakeAllUsersRepository repo) async {
  tester.view.physicalSize = const Size(1400, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: AllUsersView(cubit: AllUsersCubit(repository: repo)),
    ),
  ));
}

void main() {
  group('model', () {
    test('parses the API response', () {
      final model = AllUsersModel.fromJson(sampleJson);
      expect(model.status, 'success');
      expect(model.count, 4);
      expect(model.data, hasLength(4));
      expect(model.data!.first.email, 'alpha@example.com');
      expect(model.data!.first.userTypeId, 5);
      expect(model.data!.first.userType, 'Superadmin');
      expect(model.data!.first.createdAt, '2026-11-19T13:48:52.937856');
    });

    test('round-trips through toJson', () {
      final json = AllUsersModel.fromJson(sampleJson).toJson();
      expect(json, sampleJson);
    });

    test('tolerates missing data', () {
      expect(AllUsersModel.fromJson({'status': 'success'}).data, isNull);
    });
  });

  group('controller', () {
    final users = AllUsersModel.fromJson(sampleJson).data!;

    test('empty query returns everyone', () {
      expect(filterUsers(users), hasLength(4));
    });

    test('searches email case-insensitively', () {
      expect(filterUsers(users, query: '  BRAVO ').map((u) => u.id), [2]);
    });

    test('searches user type', () {
      expect(filterUsers(users, query: 'operat').map((u) => u.id), [3, 14]);
    });

    test('id must match exactly (1 does not match 14)', () {
      expect(filterUsers(users, query: '1').map((u) => u.id), [1]);
    });

    test('type filter combines with query', () {
      expect(filterUsers(users, userType: 'Operator').map((u) => u.id), [3, 14]);
      expect(filterUsers(users, query: 'alpha', userType: 'Operator'), isEmpty);
    });

    test('user types are distinct and sorted', () {
      expect(userTypesOf(users), ['Operator', 'Superadmin']);
    });

    test('formats dates', () {
      // Local midnight and 23:59, written the way the API sends them (UTC, no
      // Z). In any zone other than UTC one of them is on another UTC day.
      for (final local in [DateTime(2026, 11, 19), DateTime(2026, 11, 19, 23, 59)]) {
        final fromApi = local.toUtc().toIso8601String().replaceAll('Z', '');
        expect(formatJoinedDate(fromApi), '19 Nov 2026');
      }
      expect(formatJoinedDate('not-a-date'), '-');
      expect(formatJoinedDate(null), '-');
    });

    test('initial', () {
      expect(userInitial(users.first), 'A');
      expect(userInitial(AllUsersUser()), '?');
    });
  });

  group('view', () {
    testWidgets('loading -> list, then search and filter', (tester) async {
      final repo = FakeAllUsersRepository([Right(AllUsersModel.fromJson(sampleJson))])
        ..gate = Completer();
      await pumpView(tester, repo);
      await tester.pump();
      expect(find.byType(UserTile), findsNothing); // still loading

      repo.gate!.complete();
      await tester.pumpAndSettle();
      expect(find.text('All Users (4)'), findsOneWidget);
      expect(find.byType(UserTile), findsNWidgets(4));
      expect(find.text('Showing 4 of 4'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'charlie');
      await tester.pumpAndSettle();
      expect(find.byType(UserTile), findsOneWidget);
      expect(find.text('Showing 1 of 4'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'nobody');
      await tester.pumpAndSettle();
      expect(find.text('No users match your search.'), findsOneWidget);

      await tester.tap(find.byTooltip('Clear search'));
      await tester.pumpAndSettle();
      expect(find.byType(UserTile), findsNWidgets(4));

      await tester.tap(find.widgetWithText(ChoiceChip, 'Operator'));
      await tester.pumpAndSettle();
      expect(find.byType(UserTile), findsNWidgets(2));

      await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
      await tester.pumpAndSettle();
      expect(find.byType(UserTile), findsNWidgets(4));
    });

    testWidgets('error shows message and Retry reloads', (tester) async {
      final repo = FakeAllUsersRepository([
        const Left('Not authenticated'),
        Right(AllUsersModel.fromJson(sampleJson)),
      ]);
      await pumpView(tester, repo);
      await tester.pumpAndSettle();
      expect(find.text('Not authenticated'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(repo.calls, 2);
      expect(find.byType(UserTile), findsNWidgets(4));
    });

    testWidgets('empty list', (tester) async {
      final repo = FakeAllUsersRepository([
        Right(AllUsersModel.fromJson({'status': 'success', 'count': 0, 'data': []})),
      ]);
      await pumpView(tester, repo);
      await tester.pumpAndSettle();
      expect(find.text('No users found.'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('dialog opens from a button and closes', (tester) async {
      tester.view.physicalSize = const Size(1400, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showAllUsersDialog(context),
            child: const Text('open'),
          ),
        ),
      ));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      // No token stored in tests, so the real repository returns the
      // not-logged-in error without any network call.
      expect(find.text('USER DIRECTORY'), findsOneWidget);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(find.text('USER DIRECTORY'), findsNothing);
    });
  });
}
