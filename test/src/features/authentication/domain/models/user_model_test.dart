import 'package:flutter_products_demo/src/features/authentication/domain/model/user_model.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../../../fixtures/model_mock.dart';

void main() {
  final userModel = ModelMock.userModel;
  test('Test User Model', () {
    expect(userModel, isA<UserModel>());
    expect(userModel.name, "name");
    expect(userModel.email,"email");
    expect(userModel.photoUrl, "photoUrl");
    expect(userModel.props.length, 5);
  });

  test('Test User Model fromJson method', () {
    final userModel = UserModel.fromJson(const {
      'id': 1,
      'name': 'name',
      'email': 'email',
      'role': 'admin',
      'photoUrl': 'photoUrl',
      'created_at': '2026-01-01T00:00:00.000Z',
    });
    expect(userModel, isA<UserModel>());
    expect(userModel.name, "name");
    expect(userModel.email,"email");
    expect(userModel.photoUrl, "photoUrl");
    expect(userModel.id, 1);
    expect(userModel.role, 'admin');
    expect(userModel.props.length, 5);
  });

  test('Test User Model fromJson without optional fields', () {
    final userModel = UserModel.fromJson(const {'name': 'name', 'email': 'email'});
    expect(userModel.id, isNull);
    expect(userModel.role, isNull);
    expect(userModel.photoUrl, isNull);
  });

  test('Test User Model toJson method', () {
    final json = userModel.toJson();
    expect(json, isA<Map<String, dynamic>>());
    expect(json, isNotNull);
    expect(json, isNotEmpty);
  });
}
