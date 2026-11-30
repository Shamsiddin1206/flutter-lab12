import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/people_page.dart';

class ApiException implements Exception {
  const ApiException(this.message);
  final String message;

  @override
  String toString() => message;
}

class PeopleApi {
  /// The client is injected so tests can pass a MockClient (no network).
  PeopleApi({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;

  static const _host = 'randomuser.me';
  static const _fields = 'name,location,email,login,dob,phone,id,picture,nat';
  static const _timeout = Duration(seconds: 10);

  Future<PeoplePage> getPeople({
    required String seed,
    int page = 1,
    int results = 20,
    List<String> nats = const [],
  }) async {
    final uri = Uri.https(_host, '/api/1.4/', {
      'seed': seed, 'page': '$page', 'results': '$results', // 4. seed + page
      'inc': _fields, // 5. ask for less
      if (nats.isNotEmpty) 'nat': nats.join(','),
    });
    final json = await _get(uri);
    try {
      return PeoplePage.fromJson(json);
    } on TypeError {
      throw const ApiException('The server sent people in a format the app does not understand.');
    }
  }

  /// T6: every way a request can fail ends here as an ApiException.
  Future<Map<String, dynamic>> _get(Uri uri) async {
    final http.Response response;
    try {
      response = await _client.get(uri).timeout(_timeout);
    } on TimeoutException {
      throw const ApiException('The server is taking too long to answer. Please try again.');
    } on http.ClientException {
      throw const ApiException('Could not connect. Check your internet connection and try again.');
    }

    if (response.statusCode != 200) {
      throw ApiException('The server answered with an error (${response.statusCode}). Try again later.');
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw const ApiException('The server sent a reply the app could not read.');
    }
    if (decoded is! Map<String, dynamic>) {
      throw const ApiException('The server sent a reply the app could not read.');
    }

    if (decoded['error'] case final String message) { // 6. error with a body
      throw ApiException('The people service has a problem: $message');
    }
    return decoded;
  }
}