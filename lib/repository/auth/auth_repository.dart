import 'dart:convert';
import 'dart:developer';
import 'package:dartz/dartz.dart';
import 'package:http/http.dart' as http;
import 'package:trinetra_command_center/models/auth/auth_models.dart';
import 'package:trinetra_command_center/models/auth/my_cred.dart';
import 'package:trinetra_command_center/utils/api.dart' as api;
import 'package:trinetra_command_center/utils/storage_manager.dart';


class AuthRepository {

  Future<Either<String, MyCred>> getMyCred(String token) async {
    try {
      final response = await http.get(
        Uri.parse(api.get_my_cred),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      log('status: ${response.statusCode}');
      log('body: ${response.body}');

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        return Right(MyCred.fromJson(body));
      }
      final errorMsg = jsonDecode(response.body) as Map<String, dynamic>;
      return Left('(${errorMsg["detail"]})');
    } catch (e) {
      log('getMyCred error: $e');
      return Left('No internet or server not reachable');
    }
  }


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

      // if (response.statusCode == 200) {
      //   final body = jsonDecode(response.body) as Map<String, dynamic>;
      //   var retrive_token = EmailLoginModel.fromJson(body);
      //   await StorageManager.set(StorageManager.tokenKey,retrive_token.token! );
      //   return Right(EmailLoginModel.fromJson(body));
      // }
      if (response.statusCode == 200) {
  final body = jsonDecode(response.body) as Map<String, dynamic>;
  print('login body: $body');

  final retriveToken = EmailLoginModel.fromJson(body);
  print('parsed token: ${retriveToken.accessToken}');

  final token = retriveToken.accessToken;
  if (token == null || token.isEmpty) {
    print('ERROR: token is null or empty');
    return Left('Token missing in response');
  }

  try {
    await StorageManager.set(StorageManager.tokenKey, token);
    print('saved token ok');
  } catch (e) {
    print('StorageManager.set failed: $e');
    return Left('Storage error: $e');
  }

  return Right(retriveToken);
}
      final error_msg = jsonDecode(response.body) as Map<String,dynamic>;
      return Left('(${error_msg["detail"]})');
    } catch (e) {
      log('login error: $e');
      return Left('No internet or server not reachable');
    }
  }
}
