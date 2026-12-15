import 'dart:convert';
import 'dart:developer';

import 'package:dartz/dartz.dart';
import 'package:http/http.dart' as http;
import 'package:trinetra_command_center/features/invite/models/invite_models.dart';
import 'package:trinetra_command_center/utils/api.dart' as api;
import 'package:trinetra_command_center/utils/storage_manager.dart';
import 'package:trinetra_command_center/utils/util.dart';

class InviteRepository {
  /// `GET /user-types/` (public).
  Future<Either<String, InviteUserTypesModel>> fetchUserTypes() async {
    try {
      final response = await http.get(
        Uri.parse(api.userTypes),
        headers: {'Content-Type': 'application/json'},
      );
      log('userTypes status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        return Right(InviteUserTypesModel.fromJson(body));
      }
      return Left(apiErrorMessage(response));
    } catch (e) {
      log('fetchUserTypes error: $e');
      return const Left('No internet or server not reachable');
    }
  }

  /// `POST /invite/` with Bearer token.
  Future<Either<String, CreateInviteResponse>> createInvite(
    CreateInvitePayload payload,
  ) async {
    try {
      final token = await StorageManager.get(StorageManager.tokenKey);
      if (token == null || token.isEmpty) {
        return const Left('Not logged in. Please log in again.');
      }

      final response = await http.post(
        Uri.parse(api.createInvite),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(payload.toJson()),
      );
      log('createInvite status: ${response.statusCode}');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        Object? body;
        try {
          body = jsonDecode(response.body);
        } catch (_) {
          // Success with a non-JSON or empty body is still a success.
        }
        return Right(
          body is Map<String, dynamic>
              ? CreateInviteResponse.fromJson(body)
              : CreateInviteResponse(),
        );
      }
      return Left(apiErrorMessage(response));
    } catch (e) {
      log('createInvite error: $e');
      return const Left('No internet or server not reachable');
    }
  }
}
