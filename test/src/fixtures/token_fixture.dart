import 'dart:convert';

/// An unsigned JWT with the given claims. The app never verifies signatures.
String fakeJwt(Map<String, dynamic> claims) {
  String encode(Map<String, dynamic> json) =>
      base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
  return '${encode({'alg': 'HS256', 'typ': 'JWT'})}.${encode(claims)}.signature';
}
