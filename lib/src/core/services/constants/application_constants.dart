import 'package:flutter/foundation.dart';

class ApplicationConstants {
  /// Base URL of the Flutter API Products Demo backend.
  ///
  /// Override at build/run time with:
  /// `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3430/apiDemo`
  ///
  /// Without an override, Android uses `10.0.2.2` (the emulator's alias for
  /// the host machine); other platforms use `localhost`.
  static String get apiBaseUrl {
    const override = String.fromEnvironment('API_BASE_URL');
    if (override.isNotEmpty) return override;
    final host = !kIsWeb && defaultTargetPlatform == TargetPlatform.android
        ? '10.0.2.2'
        : 'localhost';
    return 'http://$host:3430/apiDemo';
  }

  static const authorizationHeader = 'Authorization';
  static const unknownValue = '?';
  static const contentType = "Content-Type";
  static const contentTypeJson = "application/json";
  static const authenticatedUser = 'authenticatedUser';
  static const storageAuthenticationError = 'Unable authenticate with stored data';
}
