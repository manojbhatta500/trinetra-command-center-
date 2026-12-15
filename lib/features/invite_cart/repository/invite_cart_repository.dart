import 'dart:convert';
import 'dart:developer';

import 'package:dartz/dartz.dart';
import 'package:http/http.dart' as http;
import 'package:trinetra_command_center/features/invite_cart/models/invite_cart_model.dart';
import 'package:trinetra_command_center/utils/api.dart' as api;
import 'package:trinetra_command_center/utils/storage_manager.dart';
import 'package:trinetra_command_center/utils/util.dart';

/// Why loading failed. Unlike other features a plain String is not enough:
/// an expired session has to send the user back to login.
class InviteCartFailure {
  final String message;

  /// No stored token, or the backend answered 401.
  final bool sessionExpired;

  const InviteCartFailure(this.message, {this.sessionExpired = false});
}

class InviteCartRepository {
  /// `GET /invite-cart/` (Superadmin only), newest first.
  Future<Either<InviteCartFailure, InviteCartModel>> fetchInvites() async {
    try {
      final token = await StorageManager.get(StorageManager.tokenKey);
      if (token == null || token.isEmpty) {
        return const Left(
          InviteCartFailure('Not logged in', sessionExpired: true),
        );
      }

      final response = await http.get(
        Uri.parse(api.inviteCart),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      log('inviteCart status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        return Right(InviteCartModel.fromJson(body));
      }
      return Left(
        InviteCartFailure(
          apiErrorMessage(response),
          sessionExpired: response.statusCode == 401,
        ),
      );
    } catch (e) {
      log('fetchInvites error: $e');
      return const Left(
        InviteCartFailure('No internet or server not reachable'),
      );
    }
  }
}
