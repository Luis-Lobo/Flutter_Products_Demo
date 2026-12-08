import 'package:flutter_products_demo/src/core/services/requests/application_request.dart';

/// `POST /auth/signin` → `{accessToken, refreshToken}`
class SignInRequest extends ApplicationRequest {
  SignInRequest({required String email, required String password})
      : super(
          path: '/auth/signin',
          header: {},
          body: {'email': email, 'password': password},
        );
}
