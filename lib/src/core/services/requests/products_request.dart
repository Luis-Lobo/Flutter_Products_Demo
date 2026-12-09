import 'package:flutter_products_demo/src/core/services/constants/application_constants.dart';
import 'package:flutter_products_demo/src/core/services/requests/application_request.dart';

class ProductsRequest extends ApplicationRequest {
  ProductsRequest()
      : super(
          path: '/products',
          header: {ApplicationConstants.authorizationHeader: ApplicationConstants.unknownValue},
        );
}

class CreateProductRequest extends ApplicationRequest {
  CreateProductRequest({required Map<String, dynamic> data})
      : super(
          path: '/products',
          header: {ApplicationConstants.authorizationHeader: ApplicationConstants.unknownValue},
          body: data,
        );
}
