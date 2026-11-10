Future<bool> login({
	required String username,
	required String password,
	required Future<dynamic> Function(String username, String password)
			loginApi,
}) async {
	try {
		final response = await loginApi(username, password);
		return response.statusCode == 200;
	} catch (_) {
		return false;
	}
}
