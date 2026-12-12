import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../l10n/locale_controller.dart';

/// The encoded multipart body exceeds an endpoint's complete request limit.
class MultipartBodyTooLargeException implements Exception {
  const MultipartBodyTooLargeException();
}

/// Excepció estandarditzada per a les peticions HTTP al backend d'AProp!.
class ApiException extends StateError implements Exception {
  ApiException(
    super.message, {
    this.statusCode,
    this.isTimeout = false,
    this.isNetworkError = false,
  });

  ApiException.timeout([String? message])
    : statusCode = null,
      isTimeout = true,
      isNetworkError = false,
      super(message ?? currentL10n.apiTimeout);

  ApiException.network([String? message])
    : statusCode = null,
      isTimeout = false,
      isNetworkError = true,
      super(message ?? currentL10n.apiNetwork);

  final int? statusCode;
  final bool isTimeout;
  final bool isNetworkError;

  @override
  String toString() => statusCode != null
      ? 'ApiException($statusCode): $message'
      : 'ApiException: $message';
}

/// Bearer and session scope captured together for a complete operation.
/// Only ApiClient creates contexts; callers cannot attach a token to a new owner.
class ApiRequestContext {
  ApiRequestContext._(Map<String, String> headers, this._scope, this._owner)
    : headers = Map.unmodifiable(headers);
  final Map<String, String> headers;
  final Object? _scope;
  final ApiClient _owner;
}

/// Client HTTP centralitzat per comunicar-se amb el backend d'AProp! a Render.
///
/// Gestiona:
/// - Injecció de capçaleres comunes (`Accept`, `Content-Type`).
/// - Injecció d'autenticació (`Authorization: Bearer <token>`): el backend
///   treu l'usuari del token.
/// - Timeout de 60s per absorbir el cold start de Render Free.
/// - Descodificació UTF-8 i d'errors estandarditzats `{"error": "..."}`.
class ApiClient {
  ApiClient({
    Uri? baseUrl,
    Future<String?> Function()? idToken,
    http.Client? client,
    this.timeout = ApiConfig.connectTimeout,
    this.language,
    this.sessionScope,
    this.onAccountDeactivated,
    DateTime Function()? clock,
  }) : baseUrl = baseUrl ?? Uri.parse(ApiConfig.baseUrl),
       idTokenProvider = idToken,
       _client = client ?? http.Client(),
       _clock = clock ?? DateTime.now;

  static const Duration ownProfileCacheTtl = Duration(seconds: 30);

  final Uri baseUrl;
  final Future<String?> Function()? idTokenProvider;
  final http.Client _client;
  final Duration timeout;
  final DateTime Function() _clock;

  int _ownProfileGeneration = 0;
  int _ownProfileFetchId = 0;
  ({
    Object? scope,
    String bearer,
    Map<String, Object?> profile,
    DateTime fetchedAt,
  })?
  _ownProfileCache;
  ({Object? scope, String bearer, int generation, Future<Object?> future})?
  _ownProfileInFlight;

  /// Current UI language; sent as `lang` on the `events`,
  /// `preferences/test` and `notifications` endpoints so the backend can
  /// return translated texts.
  final String Function()? language;

  /// Opaque request owner, captured before asynchronous token acquisition.
  /// Composition handles invalidation; core does not import auth features.
  final Object? Function()? sessionScope;
  final void Function(Object? scope)? onAccountDeactivated;

  static final _translatedPaths = RegExp(
    r'^(events(/|$)|users/[^/]+/(events|created-events|attended)$|preferences/test$|notifications(/|$))',
  );

  /// Construeix la URI completa a partir d'un camí relatiu i paràmetres opcionals.
  /// [withLanguage] afegeix `lang` (només les lectures, `GET`) als camins amb
  /// esdeveniments.
  Uri resolveUri(
    String path, [
    Map<String, String>? queryParameters,
    bool withLanguage = false,
  ]) {
    final normalizedBase = baseUrl.toString().replaceAll(RegExp(r'/+$'), '');
    final normalizedPath = path.replaceAll(RegExp(r'^/+'), '');
    final uri = Uri.parse('$normalizedBase/$normalizedPath');
    final lang = language?.call();
    final isEventPath =
        withLanguage &&
        _translatedPaths.hasMatch(
          uri.path.substring(Uri.parse(normalizedBase).path.length + 1),
        );
    final query = <String, String>{
      ...uri.queryParameters,
      ...?queryParameters,
      if (lang != null && isEventPath) 'lang': lang,
    };
    if (query.isEmpty) return uri;
    return uri.replace(queryParameters: query);
  }

  Future<ApiRequestContext> captureContext() async {
    final scope = sessionScope?.call();
    final headers = await buildHeaders();
    _checkScope(scope);
    return ApiRequestContext._(headers, scope, this);
  }

  void _checkScope(Object? origin) {
    if (sessionScope != null && !identical(origin, sessionScope!())) {
      throw ApiException(currentL10n.apiSessionChanged, statusCode: 401);
    }
  }

  /// Construeix les capçaleres comunes i d'autenticació.
  Future<Map<String, String>> buildHeaders({
    bool hasJsonBody = false,
    Map<String, String>? extraHeaders,
    ApiRequestContext? requestContext,
  }) async {
    if (requestContext != null) {
      if (!identical(requestContext._owner, this)) {
        throw ArgumentError('Request context belongs to another API client');
      }
      _checkScope(requestContext._scope);
      if (extraHeaders?.keys.any(
            (key) => key.toLowerCase() == 'authorization',
          ) ==
          true) {
        throw ArgumentError('A request context already owns its bearer');
      }
      return {
        ...requestContext.headers,
        if (hasJsonBody) 'Content-Type': 'application/json',
        ...?extraHeaders,
      };
    }
    if (sessionScope != null &&
        extraHeaders?.keys.any((key) => key.toLowerCase() == 'authorization') ==
            true) {
      throw ArgumentError(
        'Capture an authenticated context instead of retaining bearer headers',
      );
    }
    final token = await idTokenProvider?.call();

    return <String, String>{
      'Accept': 'application/json',
      if (hasJsonBody) 'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      ...?extraHeaders,
    };
  }

  Future<http.Response> get(
    String path, {
    Map<String, String>? queryParameters,
    Map<String, String>? headers,
    ApiRequestContext? requestContext,
  }) async {
    final scope = requestContext == null
        ? sessionScope?.call()
        : requestContext._scope;
    final uri = resolveUri(path, queryParameters, true);
    final resolvedHeaders = await buildHeaders(
      extraHeaders: headers,
      requestContext: requestContext,
    );
    _checkScope(scope);
    return _send(
      () => _client.get(uri, headers: resolvedHeaders),
      scope: scope,
      authenticated: resolvedHeaders.containsKey('Authorization'),
    );
  }

  void _invalidateOwnProfileCache() {
    _ownProfileGeneration++;
    _ownProfileFetchId++;
    _ownProfileCache = null;
    _ownProfileInFlight = null;
  }

  /// Profile writes (`PATCH /users/me`, avatar) drop the shared snapshot.
  /// Other writes, such as joining an activity, do not.
  static bool _writesOwnProfile(String path) {
    final normalized = path.split('?').first.replaceAll(RegExp(r'^/+'), '');
    return normalized == 'users/me' || normalized == 'users/me/avatar';
  }

  /// `jsonDecode` yields `Map<String, dynamic>`, which is not a
  /// `Map<String, Object?>`. Copy it so callers and the cache share one type.
  static Map<String, Object?>? _ownProfileSnapshot(Object? decoded) {
    if (decoded is! Map) return null;
    final id = decoded['id'];
    if (id is! String || id.isEmpty) return null;
    return Map<String, Object?>.unmodifiable(
      Map<String, Object?>.from(decoded),
    );
  }

  /// Reads `GET /users/me` using [requestContext], coalescing concurrent
  /// requests and reusing a recent response for the same session scope and
  /// bearer token. Profile mutations clear the cached response.
  Future<Object?> getOwnProfile({
    required ApiRequestContext requestContext,
    bool forceRefresh = false,
  }) async {
    if (!identical(requestContext._owner, this)) {
      throw ArgumentError('Request context belongs to another API client');
    }
    final scope = requestContext._scope;
    _checkScope(scope);
    final bearer = requestContext.headers['Authorization'];
    if (bearer == null || bearer.isEmpty) {
      return getJson('users/me', requestContext: requestContext);
    }
    final cached = _ownProfileCache;
    if (!forceRefresh &&
        cached != null &&
        identical(cached.scope, scope) &&
        cached.bearer == bearer &&
        _clock().difference(cached.fetchedAt) < ownProfileCacheTtl) {
      return cached.profile;
    }
    final inFlight = _ownProfileInFlight;
    if (!forceRefresh &&
        inFlight != null &&
        identical(inFlight.scope, scope) &&
        inFlight.bearer == bearer) {
      final decoded = await inFlight.future;
      _checkScope(scope);
      return decoded;
    }
    final generation = _ownProfileGeneration;
    final fetchId = ++_ownProfileFetchId;
    final future = getJson(
      'users/me',
      requestContext: requestContext,
    ).then((decoded) => _ownProfileSnapshot(decoded) ?? decoded);
    final entry = (
      scope: scope,
      bearer: bearer,
      generation: generation,
      future: future,
    );
    _ownProfileInFlight = entry;
    try {
      final decoded = await future;
      _checkScope(scope);
      final snapshot = decoded is Map<String, Object?> ? decoded : null;
      if (snapshot != null &&
          generation == _ownProfileGeneration &&
          fetchId == _ownProfileFetchId) {
        _ownProfileCache = (
          scope: scope,
          bearer: bearer,
          profile: snapshot,
          fetchedAt: _clock(),
        );
      }
      return decoded;
    } finally {
      if (identical(_ownProfileInFlight, entry)) {
        _ownProfileInFlight = null;
      }
    }
  }

  Future<http.Response> post(
    String path, {
    Object? body,
    Map<String, String>? queryParameters,
    Map<String, String>? headers,
    ApiRequestContext? requestContext,
  }) async {
    final scope = requestContext == null
        ? sessionScope?.call()
        : requestContext._scope;
    final uri = resolveUri(path, queryParameters);
    final hasBody = body != null;
    final resolvedHeaders = await buildHeaders(
      hasJsonBody: hasBody,
      extraHeaders: headers,
      requestContext: requestContext,
    );
    _checkScope(scope);
    final encodedBody = hasBody ? jsonEncode(body) : null;
    final dropsProfile = _writesOwnProfile(path);
    if (dropsProfile) _invalidateOwnProfileCache();
    try {
      return await _send(
        () => _client.post(uri, headers: resolvedHeaders, body: encodedBody),
        scope: scope,
        authenticated: resolvedHeaders.containsKey('Authorization'),
      );
    } finally {
      if (dropsProfile) _invalidateOwnProfileCache();
    }
  }

  Future<http.Response> put(
    String path, {
    Object? body,
    Map<String, String>? queryParameters,
    Map<String, String>? headers,
    ApiRequestContext? requestContext,
  }) async {
    final scope = requestContext == null
        ? sessionScope?.call()
        : requestContext._scope;
    final uri = resolveUri(path, queryParameters);
    final hasBody = body != null;
    final resolvedHeaders = await buildHeaders(
      hasJsonBody: hasBody,
      extraHeaders: headers,
      requestContext: requestContext,
    );
    _checkScope(scope);
    final encodedBody = hasBody ? jsonEncode(body) : null;
    final dropsProfile = _writesOwnProfile(path);
    if (dropsProfile) _invalidateOwnProfileCache();
    try {
      return await _send(
        () => _client.put(uri, headers: resolvedHeaders, body: encodedBody),
        scope: scope,
        authenticated: resolvedHeaders.containsKey('Authorization'),
      );
    } finally {
      if (dropsProfile) _invalidateOwnProfileCache();
    }
  }

  Future<http.Response> patch(
    String path, {
    Object? body,
    Map<String, String>? queryParameters,
    Map<String, String>? headers,
    ApiRequestContext? requestContext,
  }) async {
    final scope = requestContext == null
        ? sessionScope?.call()
        : requestContext._scope;
    final uri = resolveUri(path, queryParameters);
    final hasBody = body != null;
    final resolvedHeaders = await buildHeaders(
      hasJsonBody: hasBody,
      extraHeaders: headers,
      requestContext: requestContext,
    );
    _checkScope(scope);
    final encodedBody = hasBody ? jsonEncode(body) : null;
    final dropsProfile = _writesOwnProfile(path);
    if (dropsProfile) _invalidateOwnProfileCache();
    try {
      return await _send(
        () => _client.patch(uri, headers: resolvedHeaders, body: encodedBody),
        scope: scope,
        authenticated: resolvedHeaders.containsKey('Authorization'),
      );
    } finally {
      if (dropsProfile) _invalidateOwnProfileCache();
    }
  }

  Future<http.Response> delete(
    String path, {
    Object? body,
    Map<String, String>? queryParameters,
    Map<String, String>? headers,
    ApiRequestContext? requestContext,
  }) async {
    final scope = requestContext == null
        ? sessionScope?.call()
        : requestContext._scope;
    final uri = resolveUri(path, queryParameters);
    final hasBody = body != null;
    final resolvedHeaders = await buildHeaders(
      hasJsonBody: hasBody,
      extraHeaders: headers,
      requestContext: requestContext,
    );
    _checkScope(scope);
    final encodedBody = hasBody ? jsonEncode(body) : null;
    final dropsProfile = _writesOwnProfile(path);
    if (dropsProfile) _invalidateOwnProfileCache();
    try {
      return await _send(
        () => _client.delete(uri, headers: resolvedHeaders, body: encodedBody),
        scope: scope,
        authenticated: resolvedHeaders.containsKey('Authorization'),
      );
    } finally {
      if (dropsProfile) _invalidateOwnProfileCache();
    }
  }

  Future<Object?> getJson(
    String path, {
    Map<String, String>? queryParameters,
    Map<String, String>? headers,
    ApiRequestContext? requestContext,
  }) async {
    final response = await get(
      path,
      queryParameters: queryParameters,
      headers: headers,
      requestContext: requestContext,
    );
    return decodeOrThrow(response);
  }

  Future<Object?> postJson(
    String path, {
    Object? body,
    Map<String, String>? queryParameters,
    Map<String, String>? headers,
    ApiRequestContext? requestContext,
  }) async {
    final response = await post(
      path,
      body: body,
      queryParameters: queryParameters,
      headers: headers,
      requestContext: requestContext,
    );
    return decodeOrThrow(response);
  }

  Future<Object?> putJson(
    String path, {
    Object? body,
    Map<String, String>? queryParameters,
    Map<String, String>? headers,
    ApiRequestContext? requestContext,
  }) async {
    final response = await put(
      path,
      body: body,
      queryParameters: queryParameters,
      headers: headers,
      requestContext: requestContext,
    );
    return decodeOrThrow(response);
  }

  Future<Object?> patchJson(
    String path, {
    Object? body,
    Map<String, String>? queryParameters,
    Map<String, String>? headers,
    ApiRequestContext? requestContext,
  }) async {
    final response = await patch(
      path,
      body: body,
      queryParameters: queryParameters,
      headers: headers,
      requestContext: requestContext,
    );
    return decodeOrThrow(response);
  }

  Future<Object?> deleteJson(
    String path, {
    Object? body,
    Map<String, String>? queryParameters,
    Map<String, String>? headers,
    ApiRequestContext? requestContext,
  }) async {
    final response = await delete(
      path,
      body: body,
      queryParameters: queryParameters,
      headers: headers,
      requestContext: requestContext,
    );
    return decodeOrThrow(response);
  }

  /// Envia un fitxer `multipart/form-data` (p. ex. imatge d'esdeveniment o avatar).
  Future<Object?> postMultipart(
    String path, {
    required String fieldName,
    required List<int> bytes,
    required String filename,
    Map<String, String>? fields,
    Map<String, String>? headers,
    ApiRequestContext? requestContext,
    int? maximumBodyBytes,
  }) async {
    final scope = requestContext == null
        ? sessionScope?.call()
        : requestContext._scope;
    final uri = resolveUri(path);
    final resolvedHeaders = await buildHeaders(
      extraHeaders: headers,
      requestContext: requestContext,
    );
    _checkScope(scope);
    final request = http.MultipartRequest('POST', uri)
      ..headers.addAll(resolvedHeaders)
      ..files.add(
        http.MultipartFile.fromBytes(fieldName, bytes, filename: filename),
      );
    if (fields != null) {
      request.fields.addAll(fields);
    }
    if (maximumBodyBytes != null && request.contentLength > maximumBodyBytes) {
      throw const MultipartBodyTooLargeException();
    }

    final http.Response response;
    final dropsProfile = _writesOwnProfile(path);
    if (dropsProfile) _invalidateOwnProfileCache();
    try {
      final streamed = await _client.send(request).timeout(timeout);
      response = await http.Response.fromStream(streamed);
    } on TimeoutException {
      throw ApiException.timeout();
    } on http.ClientException {
      throw ApiException.network();
    } finally {
      if (dropsProfile) _invalidateOwnProfileCache();
    }

    _checkScope(scope);
    _observeAccess(
      response,
      scope,
      resolvedHeaders.containsKey('Authorization'),
    );
    return decodeOrThrow(response);
  }

  Future<http.Response> _send(
    Future<http.Response> Function() request, {
    Object? scope,
    bool authenticated = false,
  }) async {
    try {
      final response = await request().timeout(timeout);
      _checkScope(scope);
      _observeAccess(response, scope, authenticated);
      return response;
    } on TimeoutException {
      throw ApiException.timeout();
    } on http.ClientException {
      throw ApiException.network();
    }
  }

  // TODO(DP-102): use a structured backend code if the contract adds one.
  void _observeAccess(
    http.Response response,
    Object? scope,
    bool authenticated,
  ) {
    if (authenticated &&
        response.statusCode == 403 &&
        extractErrorMessage(response) == 'account deactivated') {
      onAccountDeactivated?.call(scope);
    }
  }

  /// Descodifica el cos JSON en UTF-8 o llança [ApiException] si l'estat no és 2xx.
  static Object? decodeOrThrow(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decodeBody(response);
    }
    throw ApiException(
      extractErrorMessage(response),
      statusCode: response.statusCode,
    );
  }

  /// Descodifica el cos d'una resposta en UTF-8 com a JSON. Retorna `null` si és buit.
  static Object? decodeBody(http.Response response) {
    if (response.bodyBytes.isEmpty) return null;
    final text = utf8.decode(response.bodyBytes).trim();
    if (text.isEmpty) return null;
    return jsonDecode(text);
  }

  /// Extreu el camp `"error"` d'una resposta d'error del backend, o un missatge per defecte.
  static String extractErrorMessage(http.Response response) {
    try {
      final decoded = decodeBody(response);
      if (decoded is Map<String, Object?>) {
        final error = decoded['error'];
        if (error is String && error.trim().isNotEmpty) {
          return error.trim();
        }
      }
    } on FormatException {
      // Si la resposta no és JSON vàlid, fem servir el codi d'estat HTTP.
    }
    return 'Error HTTP ${response.statusCode}';
  }

  void close() => _client.close();
}
