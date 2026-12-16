import 'dart:async';

import 'package:flutter/material.dart';

import 'gate.dart';
import 'login-page.dart';
import 'store.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 2), () async {
      final stay = await Store.remembered() && await Store.profile() != null;
      if (!mounted) return;
      if (stay) {
        await enterApp(context);
      } else {
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (_) => const Login()));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFBCBCE0),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset('assets/icon.png', width: 240, height: 230),
            const Text('PassPal',
                style: TextStyle(fontSize: 40, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}
