import 'package:dio/dio.dart';
import 'package:flutter_products_demo/src/core/services/application_http_exception.dart';
import 'package:flutter_products_demo/src/core/services/dio_http_client_impl.dart';
import 'package:flutter_products_demo/src/core/services/interceptors/application_interceptor_impl.dart';
import 'package:flutter_products_demo/src/core/services/requests/products_request.dart';
import 'package:flutter_products_demo/src/core/storage/auth_session.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';

import '../../mocks/in_memory_storage.dart';

void main() {
  const baseUrl = 'http://api.test/apiDemo';
  const oldSession = AuthSession(accessToken: 'old-access', refreshToken: 'old-refresh');
  const product = {
    'id': 1,
    'name': 'Pen',
    'description': null,
    'category': null,
    'image': null,
    'quantity': 3,
    'price': '2.50',
    'rating': '4.00',
  };

  late Dio dio;
  late DioAdapter api;
  late Dio authDio;
  late DioAdapter authApi;
  late InMemoryStorage storage;
  late DioHttpClientImpl client;

  setUp(() {
    dio = Dio(BaseOptions(baseUrl: baseUrl));
    api = DioAdapter(dio: dio);
    authDio = Dio(BaseOptions(baseUrl: baseUrl));
    authApi = DioAdapter(dio: authDio);
    storage = InMemoryStorage(oldSession);
    client = DioHttpClientImpl(
      client: dio,
      interceptor: ApplicationInterceptorImpl(storage: storage, authClient: authDio),
    );
  });

  test('sends the stored access token as a Bearer header', () async {
    api.onGet(
      '/products',
      (server) => server.reply(200, [product]),
      headers: {'Authorization': 'Bearer old-access'},
    );

    final response = await client.get(request: ProductsRequest());

    expect(response, [product]);
  });

  test('refreshes the session on 401 and retries the request once', () async {
    api.onGet('/products', (server) => server.reply(401, {'status': 401, 'detail': 'Access token expired.'}));
    authApi
      ..onPost(
        '/auth/refresh',
        (server) => server.reply(200, {'accessToken': 'new-access', 'refreshToken': 'new-refresh'}),
        data: {'refreshToken': 'old-refresh'},
      )
      ..onGet(
        '/products',
        (server) => server.reply(200, [product]),
        headers: {'Authorization': 'Bearer new-access'},
      );

    final response = await client.get(request: ProductsRequest());

    expect(response, [product]);
    expect(
      await storage.loadSession(),
      const AuthSession(accessToken: 'new-access', refreshToken: 'new-refresh'),
    );
  });

  test('drops the session when the refresh token is rejected', () async {
    api.onGet('/products', (server) => server.reply(401, {'status': 401, 'detail': 'Access token expired.'}));
    authApi.onPost(
      '/auth/refresh',
      (server) => server.reply(403, {'status': 403, 'detail': 'Invalid or expired refresh token. Please log in again.'}),
      data: {'refreshToken': 'old-refresh'},
    );

    await expectLater(
      client.get(request: ProductsRequest()),
      throwsA(isA<AuthenticationException>()
          .having((e) => e.code, 'code', 401)
          .having((e) => e.message, 'message', 'Access token expired.')),
    );
    expect(await storage.loadSession(), isNull);
  });

  test('does not refresh requests sent without a session', () async {
    await storage.deleteAll();
    api.onGet('/products', (server) => server.reply(401, {'status': 401, 'detail': 'Missing or invalid access token.'}));

    await expectLater(
      client.get(request: ProductsRequest()),
      throwsA(isA<AuthenticationException>()),
    );
  });
}
