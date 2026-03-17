
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
// import '../services/keycloak_service.dart';
import '../services/keycloak_auth.dart';

class UserSession {
  static final UserSession _instance = UserSession._internal();
  late SharedPreferences _preferences;

  factory UserSession() {
    return _instance;
  }

  UserSession._internal();

  static UserSession get instance {
    return _instance;
  }

  Future<void> initialize() async {
    _preferences = await SharedPreferences.getInstance();
  }

  final _keycloakService = KeycloakAuth();

  String? _accessToken;
  String? _idToken;
  List<String> _roles = [];
  String? _username;

  String? get accessToken => _accessToken;
  String? get idToken => _idToken;
  List<String> get roles => _roles;
  String? get username => _username;

  bool get isAuthenticated => _accessToken != null;


  // Check if user has specific role
  bool hasRole(String role) => _roles.contains(role);

  // Check if user has any of the given roles
  bool hasAnyRole(List<String> roles) {
    return roles.any((role) => _roles.contains(role));
  }

  // Keycloak SSO Login
  Future<bool> loginWithKeycloak() async {
    //final result = await _keycloakService.login();

    try {
      var result =  await _keycloakService.login(); // opens Keycloak
      if(result) {
        if (kDebugMode) {
          print('Login successful. Roles:');
        }
      } else {
        if (kDebugMode) {
          print('Login Failed. ');
        }
      }
      return result;

    } catch (e) {

        if (kDebugMode) {
          print('Login Failed. ');
        }
        return false;
    }


    // if (result != null) {
    //   _accessToken = result.accessToken;
    //   _idToken = result.idToken;
    //   _roles = result.roles;
    //   _username = result.username;
    //   print('Login successful. Roles: $_roles');
    // }
  }



  Future<void> login({
    required String userId,
    required String password,
  }) async {
    // Validate credentials (replace with actual authentication)
    if (userId=="admin" && password=="admin123") {
      await _preferences.setString('user_id', userId);
      await _preferences.setBool('is_logged_in', true);
      await _preferences.setString(
        'login_time',
        DateTime.now().toIso8601String(),
      );
    } else {
      throw Exception('Invalid credentials');
    }
  }

  Future<bool> isLoggedIn() async {
    await initialize();
    return _preferences.getBool('is_logged_in') ?? false;
  }

  Future<String?> getUserId() async {
    return _preferences.getString('user_id');
  }

  Future<void> logout() async {
    _accessToken = null;
    _idToken = null;
    _roles = [];
    _username = null;
    await _preferences.clear();
  }
}

