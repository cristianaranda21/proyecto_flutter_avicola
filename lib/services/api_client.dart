import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_config.dart';

/// Excepción estructurada para errores de comunicación con el backend en Render.
class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.details,
  });

  final String message;
  final int? statusCode;
  final dynamic details;

  @override
  String toString() {
    if (statusCode != null) {
      return 'ApiException($statusCode): $message';
    }
    return 'ApiException: $message';
  }
}

/// Cliente HTTP REST multiplataforma (Web, Android, iOS, Desktop) listo para
/// consumir endpoints Django/REST desplegados en Render.
class ApiClient {
  ApiClient({
    required this.config,
    http.Client? httpClient,
    String? authToken,
  })  : _httpClient = httpClient ?? http.Client(),
        _authToken = (authToken != null && authToken.trim().isNotEmpty)
            ? authToken.trim()
            : null;

  ApiConfig config;
  final http.Client _httpClient;
  String? _authToken;

  String? get authToken => _authToken;

  void updateConfig(ApiConfig newConfig) {
    config = newConfig;
  }

  void setAuthToken(String? token) {
    _authToken = (token != null && token.trim().isNotEmpty)
        ? token.trim()
        : null;
  }

  Uri buildUri(String path, [Map<String, String>? queryParameters]) {
    final base = config.normalizedBaseUrl;
    if (base.isEmpty) {
      throw const ApiException(
        message: 'La URL base del servidor Render no está configurada.',
      );
    }
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse('$base$normalizedPath');
    if (queryParameters == null || queryParameters.isEmpty) return uri;
    return uri.replace(
      queryParameters: {...uri.queryParameters, ...queryParameters},
    );
  }

  Map<String, String> _headers([Map<String, String>? extra]) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (_authToken != null) {
      headers['Authorization'] = 'Bearer $_authToken';
    }
    if (extra != null) {
      headers.addAll(extra);
    }
    return headers;
  }

  Future<dynamic> get(
    String path, {
    Map<String, String>? queryParameters,
  }) async {
    return _send(
      () => _httpClient.get(
        buildUri(path, queryParameters),
        headers: _headers(),
      ),
    );
  }

  Future<List<Map<String, dynamic>>> getList(
    String path, {
    Map<String, String>? queryParameters,
  }) async {
    final decoded = await get(path, queryParameters: queryParameters);
    return extractList(decoded);
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final decoded = await _send(
      () => _httpClient.post(
        buildUri(path),
        headers: _headers(),
        body: body == null ? null : jsonEncode(body),
      ),
    );
    return extractMap(decoded);
  }

  Future<Map<String, dynamic>> put(
    String path, {
    required Map<String, dynamic> body,
  }) async {
    final decoded = await _send(
      () => _httpClient.put(
        buildUri(path),
        headers: _headers(),
        body: jsonEncode(body),
      ),
    );
    return extractMap(decoded);
  }

  Future<Map<String, dynamic>> patch(
    String path, {
    required Map<String, dynamic> body,
  }) async {
    final decoded = await _send(
      () => _httpClient.patch(
        buildUri(path),
        headers: _headers(),
        body: jsonEncode(body),
      ),
    );
    return extractMap(decoded);
  }

  Future<void> delete(String path) async {
    await _send(
      () => _httpClient.delete(buildUri(path), headers: _headers()),
    );
  }

  /// Extrae listas tanto de respuestas planas `[...]` como paginadas DRF `{"results": [...]}`.
  static List<Map<String, dynamic>> extractList(dynamic decoded) {
    if (decoded is List) {
      return decoded.whereType<Map<String, dynamic>>().toList();
    }
    if (decoded is Map<String, dynamic>) {
      final dynamic results = decoded['results'] ?? decoded['data'] ?? decoded['items'];
      if (results is List) {
        return results.whereType<Map<String, dynamic>>().toList();
      }
    }
    return const [];
  }

  static Map<String, dynamic> extractMap(dynamic decoded) {
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    return const {};
  }

  Future<dynamic> _send(Future<http.Response> Function() request) async {
    try {
      final response = await request().timeout(config.timeout);
      final bodyText = utf8.decode(response.bodyBytes, allowMalformed: true);
      dynamic decoded;
      if (bodyText.trim().isNotEmpty) {
        try {
          decoded = jsonDecode(bodyText);
        } on FormatException {
          decoded = bodyText;
        }
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return decoded;
      }

      final message = _extractErrorMessage(decoded, response.statusCode);
      throw ApiException(
        message: message,
        statusCode: response.statusCode,
        details: decoded,
      );
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException(
        message:
            'El servidor en Render tardó demasiado en responder. Intenta nuevamente.',
      );
    } catch (error) {
      throw ApiException(
        message: 'No se pudo conectar con el servidor: $error',
        details: error,
      );
    }
  }

  String _extractErrorMessage(dynamic decoded, int statusCode) {
    if (decoded is Map<String, dynamic>) {
      for (final key in ['detail', 'message', 'error', 'non_field_errors']) {
        final value = decoded[key];
        if (value is String && value.trim().isNotEmpty) return value;
        if (value is List && value.isNotEmpty) return '${value.first}';
      }
    }
    if (decoded is String && decoded.trim().isNotEmpty) {
      return decoded.trim();
    }
    return 'Error HTTP $statusCode al comunicarse con la API.';
  }
}
