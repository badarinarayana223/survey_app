import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'dart:io' show Platform;
import 'package:kptcl_survey/screens/map_screen_leaflet.dart';
import 'screens/login_screen.dart';
import 'models/user_session.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() async {
  try {
    if (kDebugMode) {
      print('🚀 Starting app initialization...');
    }

    WidgetsFlutterBinding.ensureInitialized();
    if (kDebugMode) {
      print('✅ Widgets binding initialized');
    }

    // Only use FFI on desktop platforms (Windows, macOS, Linux)
    // Android & iOS use native SQLite automatically
    if (Platform.isWindows || Platform.isMacOS || Platform.isLinux) {
      sqfliteFfiInit();
      if (kDebugMode) {
        print('✅ SQLite FFI initialized (Desktop platform)');
      }
      databaseFactory = databaseFactoryFfi;
      if (kDebugMode) {
        print('✅ Database factory set to FFI');
      }
    } else {
      if (kDebugMode) {
        print(
            '✅ Using native SQLite (Mobile platform: ${Platform.operatingSystem})');
      }
    }

    runApp(const KarnatakaPowerApp());
    if (kDebugMode) {
      print('✅ App started successfully');
    }
  } catch (e) {
    if (kDebugMode) {
      print('❌ Error during initialization: $e');
    }
  }
}

class KarnatakaPowerApp extends StatelessWidget {
  const KarnatakaPowerApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Karnataka Power Infrastructure',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
      ),
      home: const AuthWrapper(),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/map': (context) => const MapScreenLeaflet(),
      },
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({Key? key}) : super(key: key);

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  late Future<bool> _isLoggedIn;

  @override
  void initState() {
    super.initState();
    _isLoggedIn = UserSession.instance.isLoggedIn();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _isLoggedIn,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasData && snapshot.data == true) {
          return const MapScreenLeaflet();
        }

        return const LoginScreen();
      },
    );
  }
}
