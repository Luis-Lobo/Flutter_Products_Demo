import 'package:flutter_products_demo/src/core/storage/auth_session.dart';

abstract class ApplicationStorage {
  Future<void> saveUser(String value);

  Future<String?> loadUser();

  Future<void> deleteAll();

  Future<void> saveSession(AuthSession session);

  Future<AuthSession?> loadSession();
}
