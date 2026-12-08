// import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_products_demo/src/core/services/application_http_client.dart';
import 'package:flutter_products_demo/src/core/services/requests/auth/sign_in_request.dart';
import 'package:flutter_products_demo/src/core/services/requests/auth/sign_up_request.dart';
import 'package:flutter_products_demo/src/core/services/requests/users/user_request.dart';
import 'package:flutter_products_demo/src/core/storage/application_storage.dart';
import 'package:flutter_products_demo/src/core/storage/auth_session.dart';
import 'package:flutter_products_demo/src/features/authentication/data/authentication_repository.dart';
import 'package:flutter_products_demo/src/features/authentication/domain/model/user_model.dart';
import 'package:go_router/go_router.dart';

class AuthenticationRepositoryImpl implements AuthenticationRepository {
  final ApplicationHttpClient _httpClient;
  final ApplicationStorage _storage;

  const AuthenticationRepositoryImpl({
    required ApplicationHttpClient httpClient,
    required ApplicationStorage storage,
  })  : _httpClient = httpClient,
        _storage = storage;

  @override
  Future<void> registerUser({
    required String name,
    required String email,
    required String password,
    // TODO: re-enable when the API has an image upload route.
    // required File? image,
  }) async {
    await _httpClient.post(
      request: SignUpRequest(name: name, email: email, password: password),
    );
    // The image used to go to Firebase Storage; send it to the API's upload
    // route here once it exists.
    // if (image != null) { ... }
    await login(email: email, password: password);
  }

  @override
  Future<UserModel?> getUser() async {
    final session = await _storage.loadSession();
    final userId = session?.userId;
    if (userId == null) return null;

    final response = await _httpClient.get(request: UserRequest(id: userId));

    return UserModel.fromJson(Map<String, dynamic>.from(response)).copyWith(role: session!.role);
  }

  @override
  Future<void> login({required String email, required String password}) async {
    final response = await _httpClient.post(
      request: SignInRequest(email: email, password: password),
    );
    await _storage.saveSession(AuthSession.fromApi(Map<String, dynamic>.from(response)));
  }

  /// The API has no sign-out route: the session ends by dropping its tokens.
  @override
  Future<void> logout(BuildContext context) async {
    await _storage.deleteAll();
    if (context.mounted) context.go('/');
  }

  @override
  Future<void> recoverPassword({required String email}) async {
    throw UnsupportedError('Password recovery is not available in the API yet.');
  }
}
