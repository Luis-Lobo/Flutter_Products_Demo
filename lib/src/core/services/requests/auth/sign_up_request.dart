import 'package:flutter_products_demo/src/core/services/requests/application_request.dart';

/// `POST /auth/signup` → the created user (`id, name, email, created_at, updated_at`)
class SignUpRequest extends ApplicationRequest {
  SignUpRequest({
    required String name,
    required String email,
    required String password,
  }) : super(
          path: '/auth/signup',
          header: {},
          body: {'name': name, 'email': email, 'password': password},
        );
}
