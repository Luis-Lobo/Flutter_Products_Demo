import 'package:flutter_products_demo/src/features/authentication/domain/model/user_model.dart';
import 'package:flutter_products_demo/src/features/users/data/users_repository.dart';
import 'package:flutter_products_demo/src/features/users/domain/use_cases/users_use_case.dart';

class UsersUseCaseImpl implements UsersUseCase {
  final UsersRepository _repository;

  const UsersUseCaseImpl({
    required UsersRepository repository,
  }) : _repository = repository;

  @override
  Future<List<UserModel>> getUsers() => _repository.getUsers();

  @override
  Future<UserModel> getUser({required int id}) => _repository.getUser(id: id);

  @override
  Future<UserModel> createUser({
    required String name,
    required String email,
    required String password,
  }) =>
      _repository.createUser(name: name, email: email, password: password);

  @override
  Future<UserModel> updateUser({required int id, required Map<String, dynamic> data}) =>
      _repository.updateUser(id: id, data: data);

  @override
  Future<void> deleteUser({required int id}) => _repository.deleteUser(id: id);
}
