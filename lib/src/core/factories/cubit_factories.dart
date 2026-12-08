import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_products_demo/src/core/config/app_config_cubit.dart';
import 'package:flutter_products_demo/src/core/services/application_http_client.dart';
import 'package:flutter_products_demo/src/core/services/constants/application_constants.dart';
import 'package:flutter_products_demo/src/core/services/dio_http_client_impl.dart';
import 'package:flutter_products_demo/src/core/services/interceptors/application_interceptor_impl.dart';
import 'package:flutter_products_demo/src/core/storage/application_storage.dart';
import 'package:flutter_products_demo/src/core/storage/application_storage_impl.dart';
import 'package:flutter_products_demo/src/features/authentication/data/authentication_repository_impl.dart';
import 'package:flutter_products_demo/src/features/authentication/domain/use_cases/authentication_use_case_impl.dart';
import 'package:flutter_products_demo/src/features/authentication/presentations/components/business_components/authentication_cubit.dart';
import 'package:flutter_products_demo/src/features/products/data/products_repository_impl.dart';
import 'package:flutter_products_demo/src/features/products/domain/use_cases/use_cases_products_impl.dart';
import 'package:flutter_products_demo/src/features/products/presentations/bussiness_components/products_cubit.dart';
import 'package:flutter_products_demo/src/features/users/data/users_repository_impl.dart';
import 'package:flutter_products_demo/src/features/users/domain/use_cases/users_use_case_impl.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class CubitFactories {
  static const ApplicationStorage storage = ApplicationStorageImpl(
    securedStorage: FlutterSecureStorage(),
  );

  static final ApplicationHttpClient httpClient = _getClient();

  static ProductsCubit get productsCubit => ProductsCubit(
        useCase: ProductsUseCaseImpl(
          repository: ProductsRepositoryImpl(
            httpClient: httpClient,
          ),
        ),
      );

  static AuthenticationCubit get authenticationCubit => AuthenticationCubit(
        useCase: AuthenticationUseCaseImpl(
          repository: AuthenticationRepositoryImpl(
            httpClient: httpClient,
            storage: storage,
          ),
        ),
      );

  static UsersUseCaseImpl get usersUseCase => UsersUseCaseImpl(
        repository: UsersRepositoryImpl(httpClient: httpClient),
      );

  static AppConfigCubit get appConfigCubit => AppConfigCubit();

  static ApplicationHttpClient _getClient() {
    final options = BaseOptions(
      baseUrl: ApplicationConstants.apiBaseUrl,
      connectTimeout: const Duration(milliseconds: 30000),
      receiveTimeout: const Duration(milliseconds: 30000),
      sendTimeout: const Duration(milliseconds: 30000),
    );

    return DioHttpClientImpl(
      interceptor: ApplicationInterceptorImpl(
        storage: storage,
        authClient: _configure(Dio(options)),
      ),
      client: _configure(Dio(options)),
    );
  }

  static Dio _configure(Dio dio) {
    if (kDebugMode) {
      // Accepts self-signed certificates on development servers only.
      dio.httpClientAdapter = IOHttpClientAdapter(
        createHttpClient: () {
          final client = HttpClient();
          client.badCertificateCallback =
              (X509Certificate cert, String host, int port) => true;
          return client;
        },
      );
    }
    return dio;
  }
}
