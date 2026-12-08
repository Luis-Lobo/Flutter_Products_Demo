import 'package:flutter_products_demo/src/core/services/requests/application_request.dart';

/// `POST /auth/refresh` → a new `{accessToken, refreshToken}` pair
class RefreshTokenRequest extends ApplicationRequest {
  RefreshTokenRequest({required String refreshToken})
      : super(
          path: '/auth/refresh',
          header: {},
          body: {'refreshToken': refreshToken},
        );
}
