import 'package:flutter_products_demo/src/core/services/application_http_client.dart';
import 'package:flutter_products_demo/src/core/services/requests/product_request.dart';
import 'package:flutter_products_demo/src/core/services/requests/products_request.dart';
import 'package:flutter_products_demo/src/features/products/data/products_repository.dart';
import 'package:flutter_products_demo/src/features/products/domain/models/product_model.dart';

class ProductsRepositoryImpl implements ProductsRepository {
  final ApplicationHttpClient _httpClient;

  const ProductsRepositoryImpl({
    required ApplicationHttpClient httpClient,
  }) : _httpClient = httpClient;

  @override
  Future<List<ProductModel>> getProducts() async {
    final response = await _httpClient.get(request: ProductsRequest());
    return List<ProductModel>.from(
      response.map(
        (data) => ProductModel.fromJson(data),
      ),
    );
  }

  @override
  Future<ProductModel> getProduct({required int id}) async {
    final response = await _httpClient.get(request: ProductRequest(id: id));
    return ProductModel.fromJson(response);
  }

  @override
  Future<ProductModel> createProduct({required Map<String, dynamic> data}) async {
    final response = await _httpClient.post(request: CreateProductRequest(data: data));
    return ProductModel.fromJson(response);
  }

  @override
  Future<ProductModel> updateProduct({required int id, required Map<String, dynamic> data}) async {
    final response = await _httpClient.put(request: UpdateProductRequest(id: id, data: data));
    return ProductModel.fromJson(response);
  }

  @override
  Future<void> deleteProduct({required int id}) async {
    await _httpClient.delete(request: DeleteProductRequest(id: id));
  }
}
