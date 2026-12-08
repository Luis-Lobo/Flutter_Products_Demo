import 'package:flutter/material.dart';
import 'package:flutter_products_demo/src/core/services/application_http_client.dart';
import 'package:flutter_products_demo/src/core/services/application_http_exception.dart';
import 'package:flutter_products_demo/src/core/services/requests/auth/sign_in_request.dart';
import 'package:flutter_products_demo/src/core/services/requests/auth/sign_up_request.dart';
import 'package:flutter_products_demo/src/core/services/requests/users/user_request.dart';
import 'package:flutter_products_demo/src/core/storage/auth_session.dart';
import 'package:flutter_products_demo/src/features/authentication/data/authentication_repository_impl.dart';
import 'package:flutter_products_demo/src/features/authentication/domain/model/user_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import '../../../fixtures/token_fixture.dart';
import '../../../mocks/in_memory_storage.dart';
import 'authentication_repository_impl_test.mocks.dart';

@GenerateMocks([], customMocks: [
  MockSpec<ApplicationHttpClient>(as: #ApplicationHttpClientMock),
])
void main() {
  late ApplicationHttpClientMock httpClient;
  late InMemoryStorage storage;
  late AuthenticationRepositoryImpl repository;

  final accessToken = fakeJwt({'id': 7, 'name': 'Ana', 'email': 'ana@mail.com', 'role': 'manager'});
  final tokens = {'accessToken': accessToken, 'refreshToken': 'refresh-1'};

  setUp(() {
    httpClient = ApplicationHttpClientMock();
    storage = InMemoryStorage();
    repository = AuthenticationRepositoryImpl(httpClient: httpClient, storage: storage);
  });

  group('login', () {
    test('posts the credentials to /auth/signin and stores the tokens', () async {
      when(httpClient.post(request: anyNamed('request'))).thenAnswer((_) async => tokens);

      await repository.login(email: 'ana@mail.com', password: '123456');

      final request = verify(httpClient.post(request: captureAnyNamed('request'))).captured.single;
      expect(request, isA<SignInRequest>());
      expect(request.path, '/auth/signin');
      expect(request.body, {'email': 'ana@mail.com', 'password': '123456'});
      expect(await storage.loadSession(), AuthSession(accessToken: accessToken, refreshToken: 'refresh-1'));
      expect(await storage.loadSession(), isNotNull);
    });

    test('stores nothing when the API rejects the credentials', () async {
      when(httpClient.post(request: anyNamed('request')))
          .thenThrow(const BusinessException(code: 400, message: 'Invalid username or password.'));

      await expectLater(
        repository.login(email: 'ana@mail.com', password: 'wrong'),
        throwsA(isA<BusinessException>()),
      );
      expect(await storage.loadSession(), isNull);
    });
  });

  group('registerUser', () {
    test('signs up and then signs in with the same credentials', () async {
      when(httpClient.post(request: argThat(isA<SignUpRequest>(), named: 'request')))
          .thenAnswer((_) async => {'id': 7, 'name': 'Ana', 'email': 'ana@mail.com'});
      when(httpClient.post(request: argThat(isA<SignInRequest>(), named: 'request')))
          .thenAnswer((_) async => tokens);

      await repository.registerUser(name: 'Ana', email: 'ana@mail.com', password: '123456');

      final requests = verify(httpClient.post(request: captureAnyNamed('request'))).captured;
      expect(requests.map((r) => r.path), ['/auth/signup', '/auth/signin']);
      expect(requests.first.body, {'name': 'Ana', 'email': 'ana@mail.com', 'password': '123456'});
      expect(await storage.loadSession(), isNotNull);
    });
  });

  group('getUser', () {
    test('returns null without a session', () async {
      expect(await repository.getUser(), isNull);
      verifyZeroInteractions(httpClient);
    });

    test('loads /user/:id with the id from the token and keeps its role', () async {
      await storage.saveSession(AuthSession.fromApi(tokens));
      when(httpClient.get(request: anyNamed('request'))).thenAnswer((_) async => {
            'id': 7,
            'name': 'Ana',
            'email': 'ana@mail.com',
            'created_at': '2026-01-01T00:00:00.000Z',
            'updated_at': '2026-01-01T00:00:00.000Z',
          });

      final user = await repository.getUser();

      final request = verify(httpClient.get(request: captureAnyNamed('request'))).captured.single;
      expect(request, isA<UserRequest>());
      expect(request.path, '/user/7');
      expect(user, const UserModel(id: 7, name: 'Ana', email: 'ana@mail.com', role: 'manager'));
    });
  });

  testWidgets('logout clears the session and goes back to the login route', (tester) async {
    await storage.saveSession(AuthSession.fromApi(tokens));
    final router = GoRouter(
      initialLocation: '/productsPage',
      routes: [
        GoRoute(path: '/', builder: (_, __) => const Text('login')),
        GoRoute(path: '/productsPage', builder: (_, __) => const Text('products')),
      ],
    );
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));

    await tester.runAsync(() => repository.logout(tester.element(find.text('products'))));
    await tester.pumpAndSettle();

    expect(await storage.loadSession(), isNull);
    expect(find.text('login'), findsOneWidget);
  });

  test('recoverPassword is not supported by the API', () {
    expect(repository.recoverPassword(email: 'ana@mail.com'), throwsUnsupportedError);
  });
}
