import 'package:dio/dio.dart';
import 'package:flutter_products_demo/src/core/services/dio_http_client_impl.dart';
import 'package:flutter_products_demo/src/features/products/data/products_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';

import '../../../mocks/application_interceptor_mock.dart';

void main() {
  final dio = Dio(BaseOptions());
  final api = DioAdapter(dio: dio);
  final repository = ProductsRepositoryImpl(
    httpClient: DioHttpClientImpl(client: dio, interceptor: ApplicationInterceptorMock()),
  );

  const product = {
    'id': 1,
    'name': 'Pen',
    'description': 'Blue pen',
    'category': 'office',
    'image': null,
    'quantity': 3,
    'price': '2.50',
    'rating': '4.00',
    'created_at': '2026-01-01T00:00:00.000Z',
    'updated_at': '2026-01-01T00:00:00.000Z',
  };

  test('getProducts lists /products', () async {
    api.onGet('/products', (server) => server.reply(200, [product, product]));

    final products = await repository.getProducts();

    expect(products, hasLength(2));
    expect(products.first.name, 'Pen');
    expect(products.first.image, '');
  });

  test('getProduct reads /products/:id', () async {
    api.onGet('/products/1', (server) => server.reply(200, product));

    final result = await repository.getProduct(id: 1);

    expect(result.id, 1);
    expect(result.price, '2.50');
  });

  test('createProduct posts to /products', () async {
    const data = {'name': 'Pen', 'price': 2.5, 'rating': 4};
    api.onPost('/products', (server) => server.reply(201, product), data: data);

    final result = await repository.createProduct(data: data);

    expect(result.id, 1);
  });

  test('updateProduct puts to /products/:id', () async {
    const data = {'quantity': 3};
    api.onPut('/products/1', (server) => server.reply(200, product), data: data);

    final result = await repository.updateProduct(id: 1, data: data);

    expect(result.quantity, 3);
  });

  test('deleteProduct deletes /products/:id', () async {
    api.onDelete('/products/1', (server) => server.reply(204, null));

    await expectLater(repository.deleteProduct(id: 1), completes);
  });
}
