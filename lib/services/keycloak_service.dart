import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

class KeycloakService {
  static const FlutterAppAuth _appAuth = FlutterAppAuth();

  // Configure these with your Keycloak details
  static const String _clientId = 'flutterapp'; // Change this
 // static const String _redirectUrl = 'com.survey.survey_app/oauthredirect';
  static const String _redirectUrl = 'http://10.0.2.2:3000/callback';

  static const String _keycloakUrl = 'http://10.0.2.2:8080/realms/newTest';

  Future<KeycloakAuthResult?> authenticateWithKeycloak() async {
    try {
      final result = await _appAuth.authorizeAndExchangeCode(
        AuthorizationTokenRequest(
          _clientId,
          _redirectUrl,
          discoveryUrl: '$_keycloakUrl/.well-known/openid-configuration',
          scopes: ['openid', 'profile', 'email', 'roles'],
        ),
      );

      if (result != null) {
        final roles = _extractRoles(result.idToken ?? '');

        return KeycloakAuthResult(
          accessToken: result.accessToken ?? '',
          idToken: result.idToken ?? '',
          refreshToken: result.refreshToken ?? '',
          roles: roles,
          username: _extractUsername(result.idToken ?? ''),
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('Keycloak authentication error: $e');
      }
      rethrow;
    }
    return null;
  }

  List<String> _extractRoles(String token) {
    try {
      final decodedToken = JwtDecoder.decode(token);
      List<String> roles = [];

      // Extract realm roles
      if (decodedToken['realm_access'] != null) {
        final realmAccess = decodedToken['realm_access'] as Map<String, dynamic>;
        if (realmAccess['roles'] != null) {
          roles.addAll(List<String>.from(realmAccess['roles']));
        }
      }

      // Extract client roles
      if (decodedToken['resource_access'] != null) {
        final resourceAccess = decodedToken['resource_access'] as Map<String, dynamic>;
        final clientRoles = resourceAccess[_clientId];
        if (clientRoles != null && clientRoles['roles'] != null) {
          roles.addAll(List<String>.from(clientRoles['roles']));
        }
      }

      return roles;
    } catch (e) {
      if (kDebugMode) {
        print('Error extracting roles: $e');
      }
      return [];
    }
  }

  String _extractUsername(String token) {
    try {
      final decodedToken = JwtDecoder.decode(token);
      return decodedToken['preferred_username'] ?? 'User';
    } catch (e) {
      return 'User';
    }
  }
}

class KeycloakAuthResult {
  final String accessToken;
  final String idToken;
  final String refreshToken;
  final List<String> roles;
  final String username;

  KeycloakAuthResult({
    required this.accessToken,
    required this.idToken,
    required this.refreshToken,
    required this.roles,
    required this.username,
  });
}