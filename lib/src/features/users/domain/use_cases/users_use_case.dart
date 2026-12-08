import 'package:flutter_products_demo/src/features/authentication/domain/model/user_model.dart';

abstract class UsersUseCase {
  Future<List<UserModel>> getUsers();

  Future<UserModel> getUser({required int id});

  Future<UserModel> createUser({
    required String name,
    required String email,
    required String password,
  });

  Future<UserModel> updateUser({required int id, required Map<String, dynamic> data});

  Future<void> deleteUser({required int id});
}
