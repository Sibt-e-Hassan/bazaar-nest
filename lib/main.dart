import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:bazaarnest/app.dart';
import 'firebase_options.dart';

Future<void> main() async {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  // Keep splash visible until initialization completes.
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e, st) {
    debugPrint('Firebase init error: $e\n$st');
    // Continue — AuthGate will handle the unauthenticated state gracefully.
  }

  // Dismiss the native splash; AuthGate handles routing to Home or SignIn.
  FlutterNativeSplash.remove();

  runApp(const BazaarNestApp());
}
