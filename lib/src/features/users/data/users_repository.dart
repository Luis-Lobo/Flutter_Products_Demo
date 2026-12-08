import 'package:flutter_products_demo/src/features/authentication/domain/model/user_model.dart';

/// User management routes. All of them require a signed-in user; listing,
/// creating and deleting require the `admin` role.
abstract class UsersRepository {
  Future<List<UserModel>> getUsers();

  /// Admins can read any user; other roles only their own profile.
  Future<UserModel> getUser({required int id});

  Future<UserModel> createUser({
    required String name,
    required String email,
    required String password,
  });

  Future<UserModel> updateUser({required int id, required Map<String, dynamic> data});

  Future<void> deleteUser({required int id});
}
