import 'package:flutter_products_demo/src/core/services/application_http_client.dart';
import 'package:flutter_products_demo/src/core/services/requests/users/user_request.dart';
import 'package:flutter_products_demo/src/core/services/requests/users/users_request.dart';
import 'package:flutter_products_demo/src/features/authentication/domain/model/user_model.dart';
import 'package:flutter_products_demo/src/features/users/data/users_repository.dart';

class UsersRepositoryImpl implements UsersRepository {
  final ApplicationHttpClient _httpClient;

  const UsersRepositoryImpl({
    required ApplicationHttpClient httpClient,
  }) : _httpClient = httpClient;

  @override
  Future<List<UserModel>> getUsers() async {
    final response = await _httpClient.get(request: UsersRequest());
    return List<UserModel>.from(
      response.map((data) => UserModel.fromJson(Map<String, dynamic>.from(data))),
    );
  }

  @override
  Future<UserModel> getUser({required int id}) async {
    final response = await _httpClient.get(request: UserRequest(id: id));
    return UserModel.fromJson(Map<String, dynamic>.from(response));
  }

  @override
  Future<UserModel> createUser({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await _httpClient.post(
      request: CreateUserRequest(name: name, email: email, password: password),
    );
    return UserModel.fromJson(Map<String, dynamic>.from(response));
  }

  @override
  Future<UserModel> updateUser({required int id, required Map<String, dynamic> data}) async {
    final response = await _httpClient.put(request: UpdateUserRequest(id: id, data: data));
    return UserModel.fromJson(Map<String, dynamic>.from(response['data']));
  }

  @override
  Future<void> deleteUser({required int id}) async {
    await _httpClient.delete(request: DeleteUserRequest(id: id));
  }
}
