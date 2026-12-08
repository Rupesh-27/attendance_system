import 'dart:async';
import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../config/backend_config.dart';

/// Storage abstraction so production uses [FlutterSecureStorage] while tests can
/// use [MemoryTokenStore].
abstract class TokenStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

class SecureTokenStore implements TokenStore {
  SecureTokenStore([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

class MemoryTokenStore implements TokenStore {
  final Map<String, String> _map = {};

  @override
  Future<String?> read(String key) async => _map[key];

  @override
  Future<void> write(String key, String value) async => _map[key] = value;

  @override
  Future<void> delete(String key) async => _map.remove(key);
}

class HrmsUnauthorized implements Exception {
  final String message;
  const HrmsUnauthorized([this.message = 'Session expired']);

  @override
  String toString() => message;
}

class HrmsApiError implements Exception {
  final int status;
  final String message;
  const HrmsApiError(this.status, this.message);

  @override
  String toString() => message;
}

/// HTTPS client for BrandHRMS `/server/api` endpoints.
class HrmsClient {
  HrmsClient({
    String? baseUrl,
    http.Client? httpClient,
    TokenStore? tokenStore,
    this.onUnauthorized,
    this.confirmUnauthorized,
  })  : baseUrl = _normalizeBaseUrl(baseUrl ?? BackendConfig.hrmsBaseUrl),
        _http = httpClient ?? http.Client(),
        _tokenStore = tokenStore ?? SecureTokenStore();

  static const String tokenKey = 'hrms_token';
  static const String userAgent = 'BrandHRMS-Mobile/1.0 (Android)';
  static const Duration _timeout = Duration(seconds: 20);

  final String baseUrl;
  final http.Client _http;
  final TokenStore _tokenStore;
  final VoidCallback? onUnauthorized;
  final Future<bool> Function()? confirmUnauthorized;

  String? _cachedToken;
  Future<bool>? _inFlightConfirm;

  static String _normalizeBaseUrl(String raw) {
    var trimmed = raw.trim();
    while (trimmed.endsWith('/')) {
      trimmed = trimmed.substring(0, trimmed.length - 1);
    }
    return trimmed;
  }

  /// Builds the full request URI without duplicating `/server/api`.
  Uri buildUri(String path, [Map<String, String>? query]) {
    var cleanPath = path.startsWith('/') ? path : '/$path';
    if (baseUrl.endsWith('/server/api') && cleanPath.startsWith('/server/api')) {
      cleanPath = cleanPath.substring('/server/api'.length);
    }
    final uri = Uri.parse('$baseUrl$cleanPath');
    if (query == null || query.isEmpty) return uri;
    return uri.replace(queryParameters: query);
  }

  Future<String?> readToken() async {
    if (_cachedToken != null && _cachedToken!.isNotEmpty) {
      return _cachedToken;
    }
    try {
      final stored = await _tokenStore.read(tokenKey);
      if (stored != null && stored.isNotEmpty) {
        _cachedToken = stored;
      }
      return stored;
    } catch (_) {
      return _cachedToken;
    }
  }

  Future<void> saveToken(String token) async {
    _cachedToken = token;
    try {
      await _tokenStore.write(tokenKey, token);
    } catch (_) {}
  }

  Future<void> clearToken() async {
    _cachedToken = null;
    try {
      await _tokenStore.delete(tokenKey);
    } catch (_) {}
  }

  Future<Map<String, String>> _headers({bool includeAuth = true}) async {
    final token = includeAuth ? await readToken() : null;
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'User-Agent': userAgent,
      if (includeAuth && token != null && token.isNotEmpty)
        'Authorization': 'Bearer $token',
    };
  }

  Future<dynamic> get(
    String path, {
    Map<String, String>? query,
    bool includeAuth = true,
  }) async {
    final response = await _http
        .get(buildUri(path, query), headers: await _headers(includeAuth: includeAuth))
        .timeout(_timeout);
    return _handleResponse(response);
  }

  /// Sends POST without automatic retries to prevent duplicate write actions.
  Future<dynamic> post(
    String path, {
    Object? body,
    Map<String, String>? query,
    bool includeAuth = true,
    bool fireUnauthorizedCallback = true,
  }) async {
    final response = await _http
        .post(
          buildUri(path, query),
          headers: await _headers(includeAuth: includeAuth),
          body: body == null ? '{}' : jsonEncode(body),
        )
        .timeout(_timeout);
    return _handleResponse(
      response,
      fireUnauthorizedCallback: fireUnauthorizedCallback,
    );
  }

  /// Sends a `multipart/form-data` POST request without automatic retries.
  Future<dynamic> postMultipart(
    String path, {
    required Map<String, String> fields,
    String fileField = 'attach_file',
    PlatformFile? file,
    bool fireUnauthorizedCallback = true,
  }) async {
    final request = http.MultipartRequest('POST', buildUri(path));
    final token = await readToken();
    request.headers['Accept'] = 'application/json';
    request.headers['User-Agent'] = userAgent;
    if (token != null && token.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    request.fields.addAll(fields);
    if (file != null) {
      final bytes = await file.readAsBytes();
      if (bytes.isNotEmpty) {
        request.files.add(
          http.MultipartFile.fromBytes(fileField, bytes, filename: file.name),
        );
      }
    }

    final streamed = await _http.send(request).timeout(_timeout);
    final response = await http.Response.fromStream(streamed);
    return _handleResponse(
      response,
      fireUnauthorizedCallback: fireUnauthorizedCallback,
    );
  }

  Future<bool> _confirmSessionExpired() {
    final existing = _inFlightConfirm;
    if (existing != null) return existing;
    final future = confirmUnauthorized!().catchError((_) => false).whenComplete(
      () {
        _inFlightConfirm = null;
      },
    );
    _inFlightConfirm = future;
    return future;
  }

  Future<Never> _handleUnauthorized(
    String message, {
    required bool fireUnauthorizedCallback,
  }) async {
    if (fireUnauthorizedCallback && confirmUnauthorized != null) {
      final confirmed = await _confirmSessionExpired();
      if (!confirmed) {
        throw HrmsUnauthorized(message);
      }
    }
    await clearToken();
    if (fireUnauthorizedCallback) {
      onUnauthorized?.call();
    }
    throw HrmsUnauthorized(message);
  }

  Future<dynamic> _handleResponse(
    http.Response response, {
    bool fireUnauthorizedCallback = true,
  }) async {
    final trimmed = response.body.trim();

    dynamic decoded;
    if (trimmed.isNotEmpty) {
      if (trimmed.startsWith('<')) {
        if (response.statusCode == 401) {
          await _handleUnauthorized(
            'Unauthorized',
            fireUnauthorizedCallback: fireUnauthorizedCallback,
          );
        }
        throw HrmsApiError(
          response.statusCode,
          'Endpoint not available (${response.statusCode}).',
        );
      }
      try {
        decoded = jsonDecode(trimmed);
      } catch (_) {
        if (response.statusCode == 401) {
          await _handleUnauthorized(
            'Unauthorized',
            fireUnauthorizedCallback: fireUnauthorizedCallback,
          );
        }
        throw HrmsApiError(
          response.statusCode,
          'Invalid response from server (${response.statusCode}).',
        );
      }
    }

    if (response.statusCode == 401) {
      final msg = decoded is Map
          ? (decoded['error'] ?? decoded['message'] ?? 'Session expired')
              .toString()
          : 'Session expired';
      await _handleUnauthorized(
        msg,
        fireUnauthorizedCallback: fireUnauthorizedCallback,
      );
    }

    if (response.statusCode >= 400) {
      final msg = decoded is Map
          ? (decoded['error'] ?? decoded['message'] ?? 'Request failed')
              .toString()
          : 'Request failed (${response.statusCode})';
      throw HrmsApiError(response.statusCode, msg);
    }

    return decoded;
  }
}
