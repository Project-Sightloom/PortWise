import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

typedef JsonFetch = Future<Object?> Function(Uri url);

/// A service answered, but not with data.
class FetchFailure implements Exception {
  const FetchFailure(this.status);

  final int status;

  /// The service asked for fewer requests or refused them.
  bool get refused => status == 429 || status == 403;
}

const _limit = Duration(seconds: 12);
const _maxBytes = 2 * 1024 * 1024;

/// Reads JSON from a public service. Nothing about the user is added.
Future<Object?> fetchJson(Uri url) async {
  final response = await http
      .get(
        url,
        headers: {
          'Accept': 'application/json',
          // MET Norway requires apps to say who they are. Browsers do it by
          // themselves and do not allow this header.
          if (!kIsWeb) 'User-Agent': 'com.portwise.navyrix/1.0',
        },
      )
      .timeout(_limit);
  final status = response.statusCode;
  // 203 is data from a version of the service that will be retired.
  if (status != 200 && status != 203) throw FetchFailure(status);
  if (response.bodyBytes.length > _maxBytes) throw const FormatException();
  return jsonDecode(utf8.decode(response.bodyBytes));
}
