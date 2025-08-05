import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyCjzC1gFSs9AvJWlJ8tGEOvtnGLabXsFoA",
        authDomain: "weather-app-5346.firebaseapp.com",
        projectId: "weather-app-5346",
        storageBucket: "weather-app-5346.appspot.com",
        messagingSenderId: "213660279748",
        appId: "1:213660279748:android:e656bda483fbee2d52fa91",
      ),
    );
  } else {
    await Firebase.initializeApp();
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weather App',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          print(
            "Auth state: ${snapshot.connectionState}, User: ${snapshot.data}",
          );

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (snapshot.hasData) {
            return const HomeScreen(); // or HomeScreen() if needed
          } else {
            return const LoginScreen();
          }
        },
      ),
    );
  }
}
