import 'package:flutter/material.dart';
import 'package:kptcl_survey/services/api_service.dart';
import 'package:kptcl_survey/services/config_service.dart';
import '../models/user_session.dart';
import '../widgets/gradient_button.dart';
import '../utils/validators.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _apiUrlController = TextEditingController();
  final _userIdController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _isPasswordVisible = false;

  @override
  void initState() {
    super.initState();
    _loadSavedApiUrl();
  }

  Future<void> _loadSavedApiUrl() async {
    final savedUrl = await ConfigService.getApiUrl();
    if (savedUrl.isNotEmpty) {
      setState(() {
        _apiUrlController.text = savedUrl;
      });
    } else {
      // Set a default URL if none is saved
      setState(() {
        _apiUrlController.text =
            'https://ktpcapp.hexagon.com/KptclMobileApi/Api'; // ✅ Default text
      });
    }
  }

  @override
  void dispose() {
    _apiUrlController.dispose();
    _userIdController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleKeycloakLogin() async {
    setState(() => _isLoading = true);

    try {
      // ✅ Save API URL before Keycloak login
      if (_apiUrlController.text.isNotEmpty) {
        await ConfigService.setApiUrl(_apiUrlController.text);
      }

      // ✅ Initialize ApiService
      await ApiService.initializeAsync();

      var result = await UserSession.instance.loginWithKeycloak();

      if (mounted && result) {
        Navigator.of(context).pushReplacementNamed('/map');
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Login Failed'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Login failed: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _handleLogin() async {
    if (_apiUrlController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter API URL')),
      );
      return;
    }

    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      try {
        // ✅ IMPORTANT: Save API URL FIRST
        await ConfigService.setApiUrl(_apiUrlController.text);

        // ✅ THEN initialize ApiService with the saved URL
        await ApiService.initializeAsync();

        // ✅ Perform login
        if (_userIdController.text.isNotEmpty &&
            _passwordController.text.isNotEmpty) {
          await UserSession.instance.login(
            userId: _userIdController.text,
            password: _passwordController.text,
          );

          if (mounted) {
            Navigator.of(context).pushReplacementNamed('/map');
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Login failed: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.blue.shade100,
              Colors.blue.shade400,
              Colors.blue.shade400,
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(height: MediaQuery.of(context).size.height * 0.1),
                    // Header Icon
                    Image.asset(
                      'assets/images/company_logo.png',
                      width: 150,
                      height: 150,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        // Fallback if image not found
                        return Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.2),
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: const Icon(
                            Icons.location_on,
                            size: 40,
                            color: Colors.white,
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 30),
                    // Title
                    const Text(
                      'KPTCL',
                      style: TextStyle(
                        fontSize: 35,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    // const Text(
                    //   'Corporation',
                    //   style: TextStyle(
                    //     fontSize: 25,
                    //     fontWeight: FontWeight.bold,
                    //     color: Colors.white,
                    //   ),
                    // ),
                    const Text(
                      'Survey App',
                      style: TextStyle(
                        fontSize: 20,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 50),
                    // User ID Field
                    TextFormField(
                      controller: _userIdController,
                      validator: Validators.validateUserId,
                      style: const TextStyle(color: Colors.black),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        hintText: 'User ID',
                        hintStyle: const TextStyle(color: Colors.grey),
                        prefixIcon: const Icon(Icons.person),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Password Field
                    TextFormField(
                      controller: _passwordController,
                      obscureText: !_isPasswordVisible,
                      validator: Validators.validatePassword,
                      style: const TextStyle(color: Colors.black),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        hintText: 'Password',
                        prefixIcon: const Icon(Icons.lock),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _isPasswordVisible
                                ? Icons.visibility
                                : Icons.visibility_off,
                          ),
                          onPressed: () {
                            setState(() {
                              _isPasswordVisible = !_isPasswordVisible;
                            });
                          },
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    // API URL Input
                    TextField(
                      controller: _apiUrlController,
                      style: const TextStyle(color: Colors.black),
                      decoration: const InputDecoration(
                        labelText: 'API URL',
                        labelStyle: TextStyle(color: Colors.black),
                        hintText: 'https://api.example.com',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Login Button
                    GradientButton(
                      onPressed: _isLoading ? null : _handleLogin,
                      isLoading: _isLoading,
                      label: 'LOGIN',
                    ),
                    const SizedBox(height: 16),

                    GradientButton(
                      onPressed: _isLoading ? null : _handleKeycloakLogin,
                      isLoading: _isLoading,
                      label: 'LOGIN WITH KEYCLOAK',
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: Colors.white30,
                        ),
                      ),
                      child: const Text(
                        'Secure login via Keycloak SSO',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
