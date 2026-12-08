import 'package:dio/dio.dart';
import 'package:flutter_products_demo/src/core/services/constants/application_constants.dart';
import 'package:flutter_products_demo/src/core/services/interceptors/application_interceptor.dart';
import 'package:flutter_products_demo/src/core/services/requests/auth/refresh_token_request.dart';
import 'package:flutter_products_demo/src/core/storage/application_storage.dart';
import 'package:flutter_products_demo/src/core/storage/auth_session.dart';

/// Adds the access token to authenticated requests and, when the API answers
/// 401, renews the session through `POST /auth/refresh` and retries once.
///
/// A request is authenticated when its `Authorization` header holds the
/// [ApplicationConstants.unknownValue] placeholder.
class ApplicationInterceptorImpl extends ApplicationInterceptor {
  static const _retriedKey = 'authRetried';

  final ApplicationStorage _storage;
  final Dio? _authClient;

  /// Shared by concurrent 401s: the API rotates the refresh token, so a second
  /// parallel refresh with the old token would fail.
  Future<AuthSession?>? _pendingRefresh;

  ApplicationInterceptorImpl({
    required ApplicationStorage storage,
    Dio? authClient,
  })  : _storage = storage,
        _authClient = authClient;

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (_isAuthenticated(options)) {
      final session = await _storage.loadSession();
      if (session == null) {
        options.headers.remove(ApplicationConstants.authorizationHeader);
      } else {
        options.headers[ApplicationConstants.authorizationHeader] =
            'Bearer ${session.accessToken}';
      }
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final options = err.requestOptions;
    final shouldRefresh = err.response?.statusCode == 401 &&
        options.headers.containsKey(ApplicationConstants.authorizationHeader) &&
        options.extra[_retriedKey] != true;

    if (!shouldRefresh) return handler.next(err);

    final session = await _refreshSession(options.baseUrl);
    if (session == null) return handler.next(err);

    options.headers[ApplicationConstants.authorizationHeader] =
        'Bearer ${session.accessToken}';
    options.extra[_retriedKey] = true;

    try {
      handler.resolve(await _client(options.baseUrl).fetch(options));
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  bool _isAuthenticated(RequestOptions options) =>
      options.headers[ApplicationConstants.authorizationHeader] ==
      ApplicationConstants.unknownValue;

  Future<AuthSession?> _refreshSession(String baseUrl) {
    return _pendingRefresh ??= _doRefresh(baseUrl).whenComplete(() {
      _pendingRefresh = null;
    });
  }

  Future<AuthSession?> _doRefresh(String baseUrl) async {
    final current = await _storage.loadSession();
    if (current == null) return null;

    try {
      final request = RefreshTokenRequest(refreshToken: current.refreshToken);
      final response = await _client(baseUrl).post(request.path, data: request.body);
      final session = AuthSession.fromApi(Map<String, dynamic>.from(response.data));
      await _storage.saveSession(session);
      return session;
    } on DioException catch (e) {
      // 401/403: the refresh token is invalid or expired. Log the user out.
      final status = e.response?.statusCode;
      if (status == 401 || status == 403) await _storage.deleteAll();
      return null;
    } catch (_) {
      return null;
    }
  }

  /// A client without this interceptor, so refresh and retry cannot loop.
  Dio _client(String baseUrl) => _authClient ?? Dio(BaseOptions(baseUrl: baseUrl));
}
