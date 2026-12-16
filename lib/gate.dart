import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';

import 'home.dart';
import 'login-page.dart';
import 'six-digit-passcode.dart';
import 'store.dart';

Future<bool> faceId() async {
  try {
    return await LocalAuthentication()
        .authenticate(localizedReason: 'Unlock PassPal');
  } catch (_) {
    return false;
  }
}

/// Runs the chosen second factor, then opens the app. Every sign-in goes here.
Future<void> enterApp(BuildContext context) async {
  final method = (await Store.profile())?['twoFA'];
  if (!context.mounted) return;
  var ok = true;
  if (method == 'faceid') ok = await faceId();
  if (method == 'pin') {
    ok = await Navigator.push<bool>(context,
            MaterialPageRoute(builder: (_) => const SixDigitPasscodePage())) ==
        true;
  }
  if (!ok) await Store.setRemember(false);
  if (!context.mounted) return;
  Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
          builder: (_) => ok ? const HomePage() : const Login()),
      (_) => false);
}

Future<void> logOut(BuildContext context) async {
  await Store.setRemember(false);
  if (!context.mounted) return;
  Navigator.pushAndRemoveUntil(context,
      MaterialPageRoute(builder: (_) => const Login()), (_) => false);
}
