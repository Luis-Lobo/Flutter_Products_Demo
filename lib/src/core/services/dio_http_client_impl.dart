import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_products_demo/src/core/services/application_http_client.dart';
import 'package:flutter_products_demo/src/core/services/application_http_exception.dart';
import 'package:flutter_products_demo/src/core/services/application_http_messages.dart';
import 'package:flutter_products_demo/src/core/services/interceptors/application_interceptor.dart';
import 'package:flutter_products_demo/src/core/services/requests/application_request.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

class DioHttpClientImpl implements ApplicationHttpClient {
  final Dio _client;

  DioHttpClientImpl({
    required ApplicationInterceptor interceptor,
    required Dio client,
  }) : _client = client {
    _client.interceptors
      ..clear()
      ..add(interceptor);
    if (kDebugMode) {
      _client.interceptors.add(PrettyDioLogger());
    }
  }

  @override
  Future<dynamic> get({required ApplicationRequest request}) =>
      _send(request, 'GET');

  @override
  Future<dynamic> post({required ApplicationRequest request}) =>
      _send(request, 'POST');

  @override
  Future<dynamic> put({required ApplicationRequest request}) =>
      _send(request, 'PUT');

  @override
  Future<dynamic> delete({required ApplicationRequest request}) =>
      _send(request, 'DELETE');

  Future<dynamic> _send(ApplicationRequest request, String method) async {
    assert(
      request.path.startsWith('/'),
      'Path parameter must start with "/"!',
    );
    try {
      final response = await _client.request(
        request.path,
        options: Options(method: method, headers: Map.of(request.header)),
        data: method == 'GET' ? null : request.body,
        queryParameters: request.queryParameters,
      );
      return response.data;
    } on DioException catch (e) {
      throw _toApplicationException(e);
    }
  }

  ApplicationHttpException _toApplicationException(DioException dioException) {
    final response = dioException.response;
    if (response == null) {
      return ConnectionException(
        code: -1,
        message: ApplicationHttpMessages.noInternetConnectionMessage,
        cause: dioException.message,
      );
    }

    final errorCode = response.statusCode ?? -1;
    final errorMessage = _problemDetail(response.data) ?? 'Erro ao processar a requisição.';

    if (errorCode == 401 || errorCode == 403) {
      return AuthenticationException(code: errorCode, message: errorMessage);
    }
    if (errorCode < 500) {
      return BusinessException(code: errorCode, message: errorMessage);
    }
    return ServerException(code: errorCode, message: errorMessage);
  }

  String? _problemDetail(dynamic data) {
    var body = data;
    if (body is String && body.isNotEmpty) {
      try {
        body = jsonDecode(body);
      } catch (_) {
        return null;
      }
    }
    if (body is! Map) return null;
    final message = body['detail'] ?? body['message'] ?? body['title'];
    return message is String && message.isNotEmpty ? message : null;
  }
}
