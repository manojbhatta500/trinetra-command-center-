import 'dart:convert';
import 'dart:developer';
import 'package:dartz/dartz.dart';
import 'package:http/http.dart' as http;
import 'package:trinetra_command_center/models/auth/auth_models.dart';
import 'package:trinetra_command_center/utils/api.dart' as api;


class AuthRepository {
  Future<Either<String, EmailLoginModel>> emailLogin(
      String loginId, String password) async {
    try {
      final response = await http.post(
        Uri.parse(api.login),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({"email": loginId, "password": password}),
      );

      log('status: ${response.statusCode}');
      log('body: ${response.body}');

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        return Right(EmailLoginModel.fromJson(body));
      }
      final error_msg = jsonDecode(response.body) as Map<String,dynamic>;
      return Left('(${error_msg["detail"]})');
    } catch (e) {
      log('login error: $e');
      return Left('No internet or server not reachable');
    }
  }
}
