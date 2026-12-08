import 'package:flutter_products_demo/src/core/storage/application_storage.dart';
import 'package:flutter_products_demo/src/core/storage/auth_session.dart';

class InMemoryStorage implements ApplicationStorage {
  String? value;

  InMemoryStorage([AuthSession? session]) : value = session?.toStorage();

  @override
  Future<String?> loadUser() async => value;

  @override
  Future<void> saveUser(String value) async => this.value = value;

  @override
  Future<void> deleteAll() async => value = null;

  @override
  Future<void> saveSession(AuthSession session) => saveUser(session.toStorage());

  @override
  Future<AuthSession?> loadSession() async => AuthSession.fromStorage(value);
}
