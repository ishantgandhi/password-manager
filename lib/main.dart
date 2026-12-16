import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'splash-page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform);
  } catch (e) {
    // Only Google sign-in needs Firebase; the rest of the app works without it.
    debugPrint('Firebase not available: $e');
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PassPal',
      theme: ThemeData(
          useMaterial3: true, colorSchemeSeed: const Color(0xFF374375)),
      home: const WelcomeScreen(),
    );
  }
}

double getScaledSizeX(BuildContext context, double desiredSize) =>
    MediaQuery.of(context).size.width * desiredSize / 430;

void showMessage(BuildContext context, String text) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
