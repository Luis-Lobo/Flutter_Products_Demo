import 'dart:convert';

import 'package:equatable/equatable.dart';

/// Tokens returned by `POST /auth/signin` and `POST /auth/refresh`.
class AuthSession extends Equatable {
  final String accessToken;
  final String refreshToken;

  const AuthSession({
    required this.accessToken,
    required this.refreshToken,
  });

  /// Builds a session from the API response (`{accessToken, refreshToken}`).
  factory AuthSession.fromApi(Map<String, dynamic> json) => AuthSession(
        accessToken: json['accessToken'] as String,
        refreshToken: json['refreshToken'] as String,
      );

  /// Builds a session from the value persisted in the secure storage.
  static AuthSession? fromStorage(String? encoded) {
    if (encoded == null || encoded.isEmpty) return null;
    try {
      final json = jsonDecode(encoded) as Map<String, dynamic>;
      final accessToken = json['access_token'];
      final refreshToken = json['refresh_token'];
      if (accessToken is! String || refreshToken is! String) return null;
      return AuthSession(accessToken: accessToken, refreshToken: refreshToken);
    } catch (_) {
      return null;
    }
  }

  String toStorage() => jsonEncode({
        'access_token': accessToken,
        'refresh_token': refreshToken,
      });

  /// Claims of the access token: `id`, `name`, `email`, `role`, `iat`, `exp`.
  ///
  /// The signature is not verified here: the API verifies it on every request.
  Map<String, dynamic> get claims {
    final parts = accessToken.split('.');
    if (parts.length != 3) return const {};
    try {
      final payload = utf8.decode(base64Url.decode(base64Url.normalize(parts[1])));
      return jsonDecode(payload) as Map<String, dynamic>;
    } catch (_) {
      return const {};
    }
  }

  int? get userId => (claims['id'] as num?)?.toInt();

  String? get role => claims['role'] as String?;

  @override
  List<Object?> get props => [accessToken, refreshToken];
}
