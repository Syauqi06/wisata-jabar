import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiService {
  ApiService({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl =
          (baseUrl ??
                  const String.fromEnvironment(
                    'MOCKAPI_BASE_URL',
                    defaultValue:
                        'https://6b1ba96911ecea21e8b754fb.mockapi.io/api/v1',
                  ))
              .trim();

  final http.Client _client;
  final String _baseUrl;

  bool get isConfigured => _baseUrl.isNotEmpty;

  Uri endpoint(String resource, [String? id]) {
    if (!isConfigured) {
      throw StateError(
        'URL MockAPI belum diatur. Jalankan dengan --dart-define=MOCKAPI_BASE_URL=https://<project-id>.mockapi.io/api/v1',
      );
    }
    final normalizedBase = _baseUrl.endsWith('/')
        ? _baseUrl.substring(0, _baseUrl.length - 1)
        : _baseUrl;
    final path = '$normalizedBase/$resource${id == null ? '' : '/$id'}';
    return Uri.parse(path);
  }

  Future<List<Map<String, dynamic>>> getList(String resource) async {
    final response = await _client.get(endpoint(resource));
    _ensureSuccess(response);
    final decoded = jsonDecode(response.body);
    if (decoded is! List) {
      throw const FormatException('Respons API harus berupa daftar data.');
    }
    return decoded
        .map((item) {
          if (item is! Map) {
            throw const FormatException('Format item dari API tidak valid.');
          }
          return Map<String, dynamic>.from(item);
        })
        .toList(growable: false);
  }

  Future<Map<String, dynamic>> create(
    String resource,
    Map<String, dynamic> body,
  ) async {
    final response = await _client.post(
      endpoint(resource),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );
    _ensureSuccess(response);
    return _decodeObject(response);
  }

  Future<Map<String, dynamic>> update(
    String resource,
    String id,
    Map<String, dynamic> body,
  ) async {
    final response = await _client.put(
      endpoint(resource, id),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );
    _ensureSuccess(response);
    return _decodeObject(response);
  }

  Future<void> delete(String resource, String id) async {
    final response = await _client.delete(endpoint(resource, id));
    _ensureSuccess(response);
  }

  Map<String, dynamic> _decodeObject(http.Response response) {
    final decoded = jsonDecode(response.body);
    if (decoded is! Map) {
      throw const FormatException('Respons API tidak berisi satu data.');
    }
    return Map<String, dynamic>.from(decoded);
  }

  void _ensureSuccess(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) return;
    final detail = response.body.trim();
    throw http.ClientException(
      'MockAPI merespons ${response.statusCode}${detail.isEmpty ? '' : ': $detail'}',
      response.request?.url,
    );
  }

  @visibleForTesting
  void close() => _client.close();
}
