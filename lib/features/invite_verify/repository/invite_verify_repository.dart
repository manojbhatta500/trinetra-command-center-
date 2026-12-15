import 'dart:convert';
import 'dart:developer';

import 'package:dartz/dartz.dart';
import 'package:http/http.dart' as http;
import 'package:trinetra_command_center/features/invite_verify/models/invite_verify_model.dart';
import 'package:trinetra_command_center/utils/api.dart' as api;
import 'package:trinetra_command_center/utils/util.dart';

class InviteVerifyRepository {
  /// `POST /invite/verify` (public). Only checks the code, creates nothing.
  Future<Either<String, InviteVerifyModel>> verifyInvite({
    required String email,
    required String code,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(api.inviteVerify),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'code': code}),
      );
      log('inviteVerify status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        return Right(InviteVerifyModel.fromJson(body));
      }
      return Left(apiErrorMessage(response, firstOnly: true));
    } catch (e) {
      log('verifyInvite error: $e');
      return const Left('No internet or server not reachable');
    }
  }
}
