import 'package:flutter_products_demo/src/features/products/domain/models/product_model.dart';

abstract class ProductsRepository {
  Future<List<ProductModel>> getProducts();

  Future<ProductModel> getProduct({required int id});

  Future<ProductModel> createProduct({required Map<String, dynamic> data});

  Future<ProductModel> updateProduct({required int id, required Map<String, dynamic> data});

  Future<void> deleteProduct({required int id});
}
