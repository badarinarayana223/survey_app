import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class KeycloakAuth {
  // Fixed: Removed asterisks (*) and corrected variable declarations
  static const String _issuer = 'http://10.0.2.2:8080/realms/newTest';
  static const String _discoveryUrl = 'http://10.0.2.2:8080/realms/newTest/.well-known/openid-configuration';
  static const String _clientId = 'flutterapp';
  static const String _redirectUrl = 'http://10.0.2.2:3000/callback';
 //s static const String _redirectUrl = 'com.survey.survey_app//oauthredirect';// Fixed: Added proper scheme separator
  static const String _postLogoutRedirectUrl = _redirectUrl;
  static const List<String> _scopes = ['openid', 'profile', 'email', 'offline_access']; // Fixed: underscore instead of asterisk

  final FlutterAppAuth _appAuth = const FlutterAppAuth();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  // Singleton pattern for better instance management
  static final KeycloakAuth _instance = KeycloakAuth._internal();
  factory KeycloakAuth() => _instance;
  KeycloakAuth._internal();

  Future<bool> login() async {
    try {

      if (kDebugMode) {
        print('=== KEYCLOAK DEBUG INFO ===');
      }
      if (kDebugMode) {
        print('Client ID: $_clientId');
      }
      if (kDebugMode) {
        print('Redirect URL: $_redirectUrl');
      }
      if (kDebugMode) {
        print('Discovery URL: $_discoveryUrl');
      }
      if (kDebugMode) {
        print('==========================');
      }



      final result = await _appAuth.authorizeAndExchangeCode(
        AuthorizationTokenRequest(
          _clientId,
          _redirectUrl,
          discoveryUrl: _discoveryUrl,
          scopes: _scopes,
          preferEphemeralSession: true,
          promptValues: const ['login', 'consent'],
          allowInsecureConnections: true,
        ),
      );
      if (kDebugMode) {
        print('Login succesfull from keycloak $result');
      }
      if (result != null) {
        await _storage.write(key: 'access_token', value: result.accessToken);
        await _storage.write(key: 'refresh_token', value: result.refreshToken);
        await _storage.write(key: 'id_token', value: result.idToken);
        return true;
      }
      return false;
    } catch (e) {
      if (kDebugMode) {
        print('Login error: $e');
      }
      return false;
    }
  }

  Future<bool> logout() async {
    try {
      final idToken = await _storage.read(key: 'id_token');

      if (idToken != null) {
        await _appAuth.endSession(EndSessionRequest(
          idTokenHint: idToken,
          discoveryUrl: _discoveryUrl,
          postLogoutRedirectUrl: _postLogoutRedirectUrl,
        ));
      }

      await _storage.deleteAll();
      return true;
    } catch (e) {
      if (kDebugMode) {
        print('Logout error: $e');
      }
      // Still clear local storage even if logout request fails
      await _storage.deleteAll();
      return false;
    }
  }

  Future<Map<String, dynamic>?> idClaims() async {
    try {
      final idToken = await _storage.read(key: 'id_token');
      if (idToken == null) return null;

      // Check if token is expired before decoding
      if (JwtDecoder.isExpired(idToken)) {
        return null;
      }

      return JwtDecoder.decode(idToken);
    } catch (e) {
      if (kDebugMode) {
        print('Error getting ID claims: $e');
      }
      return null;
    }
  }

  Future<bool> isLoggedIn() async {
    try {
      final accessToken = await _storage.read(key: 'access_token');
      if (accessToken == null) return false;

      return !JwtDecoder.isExpired(accessToken);
    } catch (e) {
      if (kDebugMode) {
        print('Error checking login status: $e');
      }
      return false;
    }
  }

  Future<String?> getAccessToken() async {
    await _refreshIfNeeded();
    return await _storage.read(key: 'access_token');
  }

  Future<void> _refreshIfNeeded() async {
    try {
      final accessToken = await _storage.read(key: 'access_token');

      // If no access token exists, user needs to login
      if (accessToken == null) return;

      // If access token is not expired, no refresh needed
      if (!JwtDecoder.isExpired(accessToken)) return;

      final refreshToken = await _storage.read(key: 'refresh_token');
      if (refreshToken == null) {
        // No refresh token available, user needs to login again
        await _storage.deleteAll();
        return;
      }

      // Check if refresh token is expired
      if (JwtDecoder.isExpired(refreshToken)) {
        // Refresh token expired, user needs to login again
        await _storage.deleteAll();
        return;
      }

      final tokenResponse = await _appAuth.token(TokenRequest(
        _clientId,
        _redirectUrl,
        discoveryUrl: _discoveryUrl,
        refreshToken: refreshToken,
        scopes: _scopes,
        allowInsecureConnections: true,
      ));

      if (tokenResponse != null) {
        if (tokenResponse.accessToken != null) {
          await _storage.write(key: 'access_token', value: tokenResponse.accessToken);
        }
        if (tokenResponse.refreshToken != null) {
          await _storage.write(key: 'refresh_token', value: tokenResponse.refreshToken);
        }
        if (tokenResponse.idToken != null) {
          await _storage.write(key: 'id_token', value: tokenResponse.idToken);
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Token refresh error: $e');
      }
      // Clear tokens if refresh fails
      await _storage.deleteAll();
    }
  }

  /// Make authenticated HTTP GET request
  Future<http.Response?> get(String url) async {
    try {
      await _refreshIfNeeded();
      final token = await _storage.read(key: 'access_token');

      if (token == null) {
        throw Exception('No access token available');
      }

      return await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );
    } catch (e) {
      if (kDebugMode) {
        print('HTTP GET error: $e');
      }
      return null;
    }
  }

  /// Make authenticated HTTP POST request
  Future<http.Response?> post(String url, {Map<String, dynamic>? body}) async {
    try {
      await _refreshIfNeeded();
      final token = await _storage.read(key: 'access_token');

      if (token == null) {
        throw Exception('No access token available');
      }

      return await http.post(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: body != null ? jsonEncode(body) : null,
      );
    } catch (e) {
      if (kDebugMode) {
        print('HTTP POST error: $e');
      }
      return null;
    }
  }

  /// Make authenticated HTTP PUT request
  Future<http.Response?> put(String url, {Map<String, dynamic>? body}) async {
    try {
      await _refreshIfNeeded();
      final token = await _storage.read(key: 'access_token');

      if (token == null) {
        throw Exception('No access token available');
      }

      return await http.put(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: body != null ? jsonEncode(body) : null,
      );
    } catch (e) {
      if (kDebugMode) {
        print('HTTP PUT error: $e');
      }
      return null;
    }
  }

  /// Make authenticated HTTP DELETE request
  Future<http.Response?> delete(String url) async {
    try {
      await _refreshIfNeeded();
      final token = await _storage.read(key: 'access_token');

      if (token == null) {
        throw Exception('No access token available');
      }

      return await http.delete(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );
    } catch (e) {
      if (kDebugMode) {
        print('HTTP DELETE error: $e');
      }
      return null;
    }
  }
}

// Add this import at the top if not already present
