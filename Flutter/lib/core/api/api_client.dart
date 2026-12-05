import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

import '../config/app_config.dart';

/// An error the UI can show directly.
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

/// HTTP client for the Food Atlas FastAPI backend.
/// Sends the Firebase ID token when a user is signed in.
class ApiClient {
  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<dynamic> get(
    String path, {
    Map<String, String?> query = const {},
    bool refresh = false,
  }) => request('GET', path, query: query);

  Future<dynamic> post(String path, {Object? body}) => request('POST', path, body: body);

  Future<dynamic> put(String path, {Object? body}) => request('PUT', path, body: body);

  Future<dynamic> delete(String path) => request('DELETE', path);

  /// Compatibility hook for repositories; this client currently has no response cache.
  void clearCache() {}

  Future<dynamic> request(
    String method,
    String path, {
    Map<String, String?> query = const {},
    Object? body,
  }) async {
    final params = {
      for (final entry in query.entries)
        if (entry.value != null && entry.value!.isNotEmpty) entry.key: entry.value!,
    };
    final uri = Uri.parse('${AppConfig.apiBaseUrl}/api$path').replace(
      queryParameters: params.isEmpty ? null : params,
    );

    final headers = <String, String>{'Accept': 'application/json'};
    final token = await FirebaseAuth.instance.currentUser?.getIdToken();
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }
    final encodedBody = body == null ? null : jsonEncode(body);
    if (encodedBody != null) {
      headers['Content-Type'] = 'application/json';
    }

    try {
      final future = switch (method) {
        'POST' => _client.post(uri, headers: headers, body: encodedBody),
        'PUT' => _client.put(uri, headers: headers, body: encodedBody),
        'DELETE' => _client.delete(uri, headers: headers),
        _ => _client.get(uri, headers: headers),
      };
      final response = await future.timeout(const Duration(seconds: 25));
      final body = response.bodyBytes.isEmpty
          ? null
          : jsonDecode(utf8.decode(response.bodyBytes));

      if (response.statusCode >= 400) {
        throw ApiException(
          _detailOf(body, response.statusCode),
          statusCode: response.statusCode,
        );
      }
      return body;
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException(
        'Could not reach Food Atlas. Check your connection and try again.',
      );
    }
  }

  String _detailOf(dynamic body, int status) {
    if (status == 401) return 'Please sign in to continue.';
    if (status == 404) return 'Not found.';
    if (body is Map && body['detail'] is String) {
      return body['detail'] as String;
    }
    return 'Something went wrong (error $status).';
  }
}
