import 'dart:convert';

import 'package:http/http.dart' as http;

/// User-readable error from a failed API response.
///
/// FastAPI sends `{"detail": "..."}`, or for validation errors (422)
/// `{"detail": [{"msg": "..."}, ...]}`. Falls back to the status code.
/// With [firstOnly], only the first validation error is returned.
String apiErrorMessage(http.Response response, {bool firstOnly = false}) {
  try {
    final body = jsonDecode(response.body);
    final detail = body is Map<String, dynamic> ? body['detail'] : null;
    if (detail is String && detail.isNotEmpty) return detail;
    if (detail is List && detail.isNotEmpty) {
      return detail
          .take(firstOnly ? 1 : detail.length)
          .map((e) => e is Map ? (e['msg'] ?? e.toString()) : e.toString())
          .join(', ');
    }
  } catch (_) {
    // Body was not JSON; fall through to the generic message.
  }
  return 'Request failed (${response.statusCode})';
}

final _timeZoneSuffix = RegExp(r'(Z|[+-]\d{2}:?\d{2})$', caseSensitive: false);

/// Parses a backend date as UTC. The API sends UTC without a trailing `Z`,
/// which `DateTime.parse` alone would wrongly read as local time.
/// Returns null if [raw] is missing or not a date. Use `.toLocal()` to display.
DateTime? parseUtcDate(Object? raw) {
  if (raw is! String) return null;
  return DateTime.tryParse(_timeZoneSuffix.hasMatch(raw) ? raw : '${raw}Z');
}

/// Whether `user_type` is the Superadmin role. Always compare roles by name:
/// the ids can differ between databases.
bool isSuperadmin(String? userType) => userType == 'Superadmin';
