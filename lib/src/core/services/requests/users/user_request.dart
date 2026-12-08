import 'package:flutter_products_demo/src/core/services/constants/application_constants.dart';
import 'package:flutter_products_demo/src/core/services/requests/application_request.dart';

class UserRequest extends ApplicationRequest {
  UserRequest({required int id})
      : super(
          path: '/user/$id',
          header: {
            ApplicationConstants.authorizationHeader:
                ApplicationConstants.unknownValue
          },
        );
}

class UpdateUserRequest extends ApplicationRequest {
  UpdateUserRequest({required int id, required Map<String, dynamic> data})
      : super(
          path: '/user/$id',
          header: {
            ApplicationConstants.authorizationHeader:
                ApplicationConstants.unknownValue
          },
          body: data,
        );
}

class DeleteUserRequest extends ApplicationRequest {
  DeleteUserRequest({required int id})
      : super(
          path: '/user/$id',
          header: {
            ApplicationConstants.authorizationHeader:
                ApplicationConstants.unknownValue
          },
        );
}
