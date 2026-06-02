import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:shop_pandaa/app.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const ShoppandaApp());
  _verifyFirestoreConnection();
}

Future<void> _verifyFirestoreConnection() async {
  try {
    await FirebaseFirestore.instance
        .collection('_connection_tests')
        .doc('startup')
        .set({
          'message': 'Firebase Connection Successful!',
          'timestamp': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true))
        .timeout(const Duration(seconds: 8));
    debugPrint('Firebase Connection Successful!');
  } catch (e) {
    debugPrint('Firebase connection test failed: $e');
  }
}
