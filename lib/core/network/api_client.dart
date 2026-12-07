import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiException implements Exception {
  const ApiException(this.statusCode, this.message);

  final int statusCode;
  final String message;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

class ApiClient {
  ApiClient({http.Client? client, String? baseUrl, String? apiToken})
    : _client = client ?? http.Client(),
      _baseUrl = _normalizeBaseUrl(
        baseUrl ??
            const String.fromEnvironment(
              'API_BASE_URL',
              defaultValue: 'http://43.157.226.59:8090',
            ),
      ),
      _apiToken =
          (apiToken ??
                  const String.fromEnvironment('API_TOKEN', defaultValue: ''))
              .trim();

  static const Duration _timeout = Duration(seconds: 5);

  final http.Client _client;
  String _baseUrl;
  String _apiToken;

  String get baseUrl => _baseUrl;
  String get apiToken => _apiToken;

  void updateConfig({required String baseUrl, required String apiToken}) {
    final normalized = _normalizeBaseUrl(baseUrl);
    if (normalized.isNotEmpty) {
      _baseUrl = normalized;
    }
    _apiToken = apiToken.trim();
  }

  static String _normalizeBaseUrl(String raw) {
    final trimmed = raw.trim();
    if (trimmed.endsWith('/')) {
      return trimmed.substring(0, trimmed.length - 1);
    }
    return trimmed;
  }

  Map<String, String> _headers({bool hasBody = false}) {
    return {
      if (hasBody) 'Content-Type': 'application/json',
      if (_apiToken.isNotEmpty) 'Authorization': 'Bearer $_apiToken',
    };
  }

  Uri _uri(String path) => Uri.parse('$_baseUrl$path');

  Future<Map<String, dynamic>> getJson(String path) async {
    final response = await _client
        .get(_uri(path), headers: _headers())
        .timeout(_timeout);
    return _decodeResponse(response);
  }

  Future<Map<String, dynamic>> postJson(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final response = await _client
        .post(
          _uri(path),
          headers: _headers(hasBody: body != null),
          body: body == null ? null : jsonEncode(body),
        )
        .timeout(_timeout);
    return _decodeResponse(response);
  }

  Future<Map<String, dynamic>> patchJson(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final response = await _client
        .patch(
          _uri(path),
          headers: _headers(hasBody: body != null),
          body: body == null ? null : jsonEncode(body),
        )
        .timeout(_timeout);
    return _decodeResponse(response);
  }

  Future<Map<String, dynamic>> deleteJson(String path) async {
    final response = await _client
        .delete(_uri(path), headers: _headers())
        .timeout(_timeout);
    return _decodeResponse(response);
  }

  Future<({bool ok, bool mqttConnected, String message})> checkHealth() async {
    try {
      final health = await getJson('/health');
      final ok = health['status'] == 'ok';
      final mqtt = (health['mqttConnected'] as bool?) ?? false;
      if (!ok) {
        return (ok: false, mqttConnected: false, message: 'Server tidak sehat');
      }
      // Jika API_TOKEN diisi, verifikasi juga endpoint terproteksi /api/profile.
      await getJson('/api/profile');
      return (
        ok: true,
        mqttConnected: mqtt,
        message: mqtt
            ? 'Terhubung ke VPS • MQTT Aktif'
            : 'Terhubung ke VPS • MQTT Nonaktif',
      );
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        return (
          ok: false,
          mqttConnected: false,
          message: 'Token salah atau belum diisi (401)',
        );
      }
      return (
        ok: false,
        mqttConnected: false,
        message: 'Error HTTP ${e.statusCode}',
      );
    } catch (e) {
      return (
        ok: false,
        mqttConnected: false,
        message: 'Gagal terhubung ke server',
      );
    }
  }

  Map<String, dynamic> _decodeResponse(http.Response response) {
    final body = response.body.trim();
    final decoded = body.isEmpty ? <String, dynamic>{} : jsonDecode(body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final msg = decoded is Map<String, dynamic>
          ? (decoded['error']?.toString() ?? 'Request failed')
          : 'Request failed';
      throw ApiException(response.statusCode, msg);
    }
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    return <String, dynamic>{};
  }
}
