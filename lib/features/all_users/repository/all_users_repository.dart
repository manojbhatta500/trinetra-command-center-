import 'dart:convert';
import 'dart:developer';

import 'package:dartz/dartz.dart';
import 'package:http/http.dart' as http;
import 'package:trinetra_command_center/features/all_users/models/all_users_model.dart';
import 'package:trinetra_command_center/utils/api.dart' as api;
import 'package:trinetra_command_center/utils/storage_manager.dart';
import 'package:trinetra_command_center/utils/util.dart';

class AllUsersRepository {
  Future<Either<String, AllUsersModel>> fetchAllUsers() async {
    try {
      final token = await StorageManager.get(StorageManager.tokenKey);
      if (token == null || token.isEmpty) {
        return const Left('Not logged in. Please log in again.');
      }

      final response = await http.get(
        Uri.parse(api.allUsers),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      log('allUsers status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        return Right(AllUsersModel.fromJson(body));
      }
      return Left(apiErrorMessage(response));
    } catch (e) {
      log('fetchAllUsers error: $e');
      return const Left('No internet or server not reachable');
    }
  }
}
