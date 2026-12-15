import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trinetra_command_center/features/invite/bloc/invite_user_types_cubit.dart';
import 'package:trinetra_command_center/features/invite/bloc/send_invite_cubit.dart';
import 'package:trinetra_command_center/features/invite/controller/invite_controller.dart';
import 'package:trinetra_command_center/features/invite/models/invite_models.dart';
import 'package:trinetra_command_center/features/invite/presentation/invite_view.dart';
import 'package:trinetra_command_center/features/invite/repository/invite_repository.dart';

/// Real `GET /user-types/` response from the local backend.
final userTypesJson = <String, dynamic>{
  'status': 'success',
  'count': 5,
  'data': [
    {'name': 'Superadmin', 'desc': 'Full system control', 'id': 5},
    {'name': 'Engineer', 'desc': 'System engineering and infrastructure', 'id': 6},
    {'name': 'Operator', 'desc': 'System operations and monitoring', 'id': 7},
    {'name': 'Admin', 'desc': 'Partial control and management', 'id': 8},
    {'name': 'Consumer', 'desc': 'Standard customer account', 'id': 9},
  ],
};

class FakeInviteRepository extends InviteRepository {
  FakeInviteRepository({required this.typeResults, this.inviteResults = const []});

  final List<Either<String, InviteUserTypesModel>> typeResults;
  final List<Either<String, CreateInviteResponse>> inviteResults;
  final sent = <CreateInvitePayload>[];
  int typeCalls = 0;
  Completer<void>? inviteGate;

  @override
  Future<Either<String, InviteUserTypesModel>> fetchUserTypes() async =>
      typeResults[typeCalls++];

  @override
  Future<Either<String, CreateInviteResponse>> createInvite(
      CreateInvitePayload payload) async {
    sent.add(payload);
    if (inviteGate != null) await inviteGate!.future;
    return inviteResults[sent.length - 1];
  }
}

Future<void> pumpInvite(WidgetTester tester, FakeInviteRepository repo,
    {VoidCallback? onClose}) async {
  tester.view.physicalSize = const Size(1400, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: SingleChildScrollView(
        child: InviteView(
          onClose: onClose ?? () {},
          userTypesCubit: InviteUserTypesCubit(repository: repo),
          sendInviteCubit: SendInviteCubit(repository: repo),
        ),
      ),
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  group('models', () {
    test('parses user types', () {
      final model = InviteUserTypesModel.fromJson(userTypesJson);
      expect(model.count, 5);
      expect(model.data!.map((t) => t.id), [5, 6, 7, 8, 9]);
      expect(model.data![1].name, 'Engineer');
      expect(model.toJson(), userTypesJson);
    });

    test('payload matches the API schema', () {
      expect(
        const CreateInvitePayload(email: 'a@b.com', userTypeId: 7).toJson(),
        {'email': 'a@b.com', 'user_type_id': 7},
      );
    });

    test('invite response reads message if present', () {
      expect(CreateInviteResponse.fromJson({'message': 'ok'}).message, 'ok');
      expect(CreateInviteResponse.fromJson({'status': 'success'}).message, isNull);
    });
  });

  group('controller', () {
    test('email validation', () {
      expect(validateInviteEmail(''), 'Enter an email address');
      expect(validateInviteEmail('   '), 'Enter an email address');
      expect(validateInviteEmail('nope'), 'Enter a valid email address');
      expect(validateInviteEmail('a@b'), 'Enter a valid email address');
      expect(validateInviteEmail(' Someone@Example.com '), isNull);
    });

    test('normalizes email', () {
      expect(normalizeEmail('  Someone@Example.COM '), 'someone@example.com');
    });

    test('role required', () {
      expect(validateUserType(null), isNotNull);
      expect(validateUserType(6), isNull);
    });

    test('drops types without id or name', () {
      final types = [
        InviteUserType(id: 1, name: 'A'),
        InviteUserType(id: null, name: 'B'),
        InviteUserType(id: 3, name: ''),
      ];
      expect(selectableUserTypes(types).map((t) => t.id), [1]);
    });

    test('success message', () {
      expect(inviteSuccessMessage(CreateInviteResponse(), 'a@b.com'),
          'Invite sent to a@b.com');
      expect(inviteSuccessMessage(CreateInviteResponse(message: 'Code emailed'), 'a@b.com'),
          'Code emailed');
    });
  });

  group('view', () {
    testWidgets('validates, sends the right payload, shows success, invite another',
        (tester) async {
      final repo = FakeInviteRepository(
        typeResults: [Right(InviteUserTypesModel.fromJson(userTypesJson))],
        inviteResults: [Right(CreateInviteResponse()), Right(CreateInviteResponse())],
      )..inviteGate = Completer();
      await pumpInvite(tester, repo);

      for (final name in ['Superadmin', 'Engineer', 'Operator', 'Admin', 'Consumer']) {
        expect(find.text(name), findsOneWidget);
      }

      // Empty submit -> both errors, nothing sent.
      await tester.tap(find.text('Send invite'));
      await tester.pump();
      expect(find.text('Enter an email address'), findsOneWidget);
      expect(find.text('Choose a role for this user'), findsOneWidget);
      expect(repo.sent, isEmpty);

      await tester.enterText(find.byType(TextField), '  New.User@Example.com ');
      await tester.tap(find.text('Operator'));
      await tester.pump();
      expect(find.text('Choose a role for this user'), findsNothing);

      await tester.tap(find.text('Send invite'));
      await tester.pump();
      expect(find.text('Sending…'), findsOneWidget);
      // Double tap while sending is ignored.
      await tester.tap(find.text('Sending…'), warnIfMissed: false);
      await tester.pump();
      expect(repo.sent, hasLength(1));
      expect(repo.sent.single.toJson(),
          {'email': 'new.user@example.com', 'user_type_id': 7});

      repo.inviteGate!.complete();
      await tester.pumpAndSettle();
      expect(find.text('Invite sent'), findsOneWidget);
      expect(find.text('Invite sent to new.user@example.com'), findsOneWidget);

      await tester.tap(find.text('Invite another'));
      await tester.pumpAndSettle();
      expect(find.text('Send invite'), findsOneWidget);
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.controller!.text, isEmpty);
    });

    testWidgets('server error is shown and form stays filled', (tester) async {
      final repo = FakeInviteRepository(
        typeResults: [Right(InviteUserTypesModel.fromJson(userTypesJson))],
        inviteResults: [const Left('this email already has a pending invite')],
      );
      await pumpInvite(tester, repo);
      await tester.enterText(find.byType(TextField), 'dup@example.com');
      await tester.tap(find.text('Admin'));
      await tester.tap(find.text('Send invite'));
      await tester.pumpAndSettle();

      expect(find.text('this email already has a pending invite'), findsOneWidget);
      expect(find.text('Send invite'), findsOneWidget);
      expect(tester.widget<TextField>(find.byType(TextField)).controller!.text,
          'dup@example.com');
    });

    testWidgets('roles failing to load can be retried', (tester) async {
      final repo = FakeInviteRepository(typeResults: [
        const Left('No internet or server not reachable'),
        Right(InviteUserTypesModel.fromJson(userTypesJson)),
      ]);
      await pumpInvite(tester, repo);
      expect(find.text('Could not load roles: No internet or server not reachable'),
          findsOneWidget);

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(repo.typeCalls, 2);
      expect(find.text('Engineer'), findsOneWidget);
    });

    testWidgets('Done closes', (tester) async {
      var closed = false;
      final repo = FakeInviteRepository(
        typeResults: [Right(InviteUserTypesModel.fromJson(userTypesJson))],
        inviteResults: [Right(CreateInviteResponse(message: 'Invite code emailed'))],
      );
      await pumpInvite(tester, repo, onClose: () => closed = true);
      await tester.enterText(find.byType(TextField), 'x@example.com');
      await tester.tap(find.text('Consumer'));
      await tester.tap(find.text('Send invite'));
      await tester.pumpAndSettle();
      expect(find.text('Invite code emailed'), findsOneWidget);
      await tester.tap(find.text('Done'));
      expect(closed, isTrue);
    });
  });
}
