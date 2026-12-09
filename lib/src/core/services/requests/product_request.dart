import 'package:flutter_products_demo/src/core/services/constants/application_constants.dart';
import 'package:flutter_products_demo/src/core/services/requests/application_request.dart';

class ProductRequest extends ApplicationRequest {
  ProductRequest({required int id})
      : super(
          path: '/products/$id',
          header: {ApplicationConstants.authorizationHeader: ApplicationConstants.unknownValue},
        );
}

class UpdateProductRequest extends ApplicationRequest {
  UpdateProductRequest({required int id, required Map<String, dynamic> data})
      : super(
          path: '/products/$id',
          header: {ApplicationConstants.authorizationHeader: ApplicationConstants.unknownValue},
          body: data,
        );
}

class DeleteProductRequest extends ApplicationRequest {
  DeleteProductRequest({required int id})
      : super(
          path: '/products/$id',
          header: {ApplicationConstants.authorizationHeader: ApplicationConstants.unknownValue},
        );
}
