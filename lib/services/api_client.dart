import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/config/app_config.dart';

class ApiClient {
  ApiClient({http.Client? httpClient}) : _httpClient = httpClient ?? http.Client();

  final http.Client _httpClient;

  Future<Map<String, dynamic>> getJson(String path) async {
    final response = await _httpClient.get(_buildUri(path));
    return _parseJson(response);
  }

  Future<Map<String, dynamic>> postJson(String path, Map<String, dynamic> body) async {
    final response = await _httpClient.post(
      _buildUri(path),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );
    return _parseJson(response);
  }

  Future<Map<String, dynamic>> putJson(String path, Map<String, dynamic> body) async {
    final response = await _httpClient.put(
      _buildUri(path),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );
    return _parseJson(response);
  }

  Future<void> delete(String path) async {
    final response = await _httpClient.delete(_buildUri(path));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException(response.statusCode, response.body);
    }
  }

  Uri _buildUri(String path) {
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    return Uri.parse('${AppConfig.apiBaseUrl}$normalizedPath');
  }

  Map<String, dynamic> _parseJson(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException(response.statusCode, response.body);
    }

    final decoded = jsonDecode(response.body);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }

    throw const FormatException('Response JSON is not an object');
  }

  void dispose() {
    _httpClient.close();
  }
}

class HttpException implements Exception {
  const HttpException(this.statusCode, this.body);

  final int statusCode;
  final String body;

  @override
  String toString() => 'HttpException(statusCode: $statusCode, body: $body)';
}
