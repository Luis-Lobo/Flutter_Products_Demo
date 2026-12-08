import 'package:flutter_products_demo/src/core/services/constants/application_constants.dart';
import 'package:flutter_products_demo/src/core/services/requests/application_request.dart';

class UsersRequest extends ApplicationRequest {
  UsersRequest()
      : super(
          path: '/users',
          header: {ApplicationConstants.authorizationHeader: ApplicationConstants.unknownValue},
        );
}
class CreateUserRequest extends ApplicationRequest {
  CreateUserRequest({
    required String name,
    required String email,
    required String password,
  }) : super(
          path: '/users',
          header: {ApplicationConstants.authorizationHeader: ApplicationConstants.unknownValue},
          body: {'name': name, 'email': email, 'password': password},
        );
}
