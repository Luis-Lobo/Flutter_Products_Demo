import 'package:dio/dio.dart';
import 'package:flutter_products_demo/src/core/services/application_http_exception.dart';
import 'package:flutter_products_demo/src/core/services/dio_http_client_impl.dart';
import 'package:flutter_products_demo/src/core/services/requests/auth/sign_in_request.dart';
import 'package:flutter_products_demo/src/core/services/requests/product_request.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';

import '../../mocks/application_interceptor_mock.dart';

void main() {
  final dio = Dio(BaseOptions());
  final api = DioAdapter(dio: dio);
  final client = DioHttpClientImpl(client: dio, interceptor: ApplicationInterceptorMock());

  Map<String, dynamic> problem(int status, String detail) =>
      {'type': 'about:blank', 'title': 'Error', 'status': status, 'detail': detail, 'instance': '/x'};

  test('uses the RFC 7807 detail as the message of a 4xx error', () async {
    api.onPost(
      '/auth/signin',
      (server) => server.reply(400, problem(400, 'Invalid username or password.')),
      data: {'email': 'a@a.com', 'password': 'x'},
    );

    await expectLater(
      client.post(request: SignInRequest(email: 'a@a.com', password: 'x')),
      throwsA(isA<BusinessException>()
          .having((e) => e.code, 'code', 400)
          .having((e) => e.message, 'message', 'Invalid username or password.')),
    );
  });

  test('maps 403 to AuthenticationException', () async {
    api.onDelete(
      '/products/1',
      (server) => server.reply(403, problem(403, 'Access denied. Insufficient privilege level.')),
    );

    await expectLater(
      client.delete(request: DeleteProductRequest(id: 1)),
      throwsA(isA<AuthenticationException>()
          .having((e) => e.message, 'message', 'Access denied. Insufficient privilege level.')),
    );
  });

  test('maps 5xx to ServerException', () async {
    api.onGet('/products/2', (server) => server.reply(500, problem(500, 'An unexpected error occurred.')));

    await expectLater(
      client.get(request: ProductRequest(id: 2)),
      throwsA(isA<ServerException>()),
    );
  });

  test('maps a network failure to ConnectionException', () async {
    api.onGet(
      '/products/3',
      (server) => server.throws(
        0,
        DioException.connectionError(
          requestOptions: RequestOptions(path: '/products/3'),
          reason: 'refused',
        ),
      ),
    );

    await expectLater(
      client.get(request: ProductRequest(id: 3)),
      throwsA(isA<ConnectionException>()),
    );
  });
}
