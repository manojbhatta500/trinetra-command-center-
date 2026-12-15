import 'dart:convert';
import 'dart:developer';

import 'package:dartz/dartz.dart';
import 'package:http/http.dart' as http;
import 'package:trinetra_command_center/features/invite_accept/models/invite_accept_model.dart';
import 'package:trinetra_command_center/utils/api.dart' as api;
import 'package:trinetra_command_center/utils/util.dart';

class InviteAcceptRepository {
  /// `POST /invite/accept` (public). Creates the account and uses up the code.
  Future<Either<String, InviteAcceptModel>> acceptInvite({
    required String email,
    required String code,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(api.inviteAccept),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'code': code,
          'password': password,
        }),
      );
      log('inviteAccept status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        return Right(InviteAcceptModel.fromJson(body));
      }
      return Left(apiErrorMessage(response, firstOnly: true));
    } catch (e) {
      log('acceptInvite error: $e');
      return const Left('No internet or server not reachable');
    }
  }
}
