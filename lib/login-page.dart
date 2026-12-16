// ignore_for_file: file_names
import 'package:flutter/material.dart';

import '3rd_party_signin.dart';
import 'gate.dart';
import 'main.dart';
import 'signup-page.dart';
import 'store.dart';

const _fieldBorder = OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(12)));

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _remember = false;
  bool _hidden = true;
  bool _error = false;

  Future<void> _logIn() async {
    final ok = await Store.checkPassword(_email.text, _password.text);
    if (!mounted) return;
    setState(() => _error = !ok);
    if (!ok) return;
    await Store.setRemember(_remember);
    if (mounted) await enterApp(context);
  }

  Future<void> _social(Future<Map<String, String>?> Function() signIn) async {
    try {
      final who = await signIn();
      if (who == null) return; // cancelled
      final p = await Store.profile();
      // Only the identity that owns this vault may open it.
      if (p == null) {
        await Store.saveProfile(who);
      } else if (p['providerId'] != who['providerId']) {
        if (mounted) {
          showMessage(context, 'This device already has a different account');
        }
        return;
      }
      await Store.setRemember(_remember);
      if (mounted) await enterApp(context);
    } catch (e) {
      debugPrint('Sign-in failed: $e');
      if (mounted) showMessage(context, 'That sign-in is not set up yet');
    }
  }

  Future<void> _forgot() async {
    final erase = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Forgot password?'),
        content: const Text(
            'Your vault is stored only on this device, so the password cannot be recovered. You can erase the account and every saved password and code, then start again.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Erase everything')),
        ],
      ),
    );
    if (erase != true) return;
    await Store.eraseAll();
    if (mounted) showMessage(context, 'Erased. Sign up to start again.');
  }

  Widget _socialButton(String asset, double size, VoidCallback onPressed) =>
      IconButton(
          onPressed: onPressed,
          icon: Image.asset(asset, width: size, height: size));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(31),
                child: Image.asset('assets/paisley.jpg',
                    width: 170, height: 170, fit: BoxFit.cover),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Welcome!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 40, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            TextField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              decoration: const InputDecoration(
                  border: _fieldBorder, hintText: 'Email'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _password,
              obscureText: _hidden,
              decoration: InputDecoration(
                border: _fieldBorder,
                hintText: 'Password',
                suffixIcon: IconButton(
                  icon: Icon(
                      _hidden ? Icons.visibility : Icons.visibility_off),
                  onPressed: () => setState(() => _hidden = !_hidden),
                ),
              ),
            ),
            if (_error)
              const Text('Email or password is invalid',
                  style: TextStyle(color: Colors.red)),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(mainAxisSize: MainAxisSize.min, children: [
                  Checkbox(
                      value: _remember,
                      onChanged: (v) => setState(() => _remember = v!)),
                  const Text('Remember Me'),
                ]),
                TextButton(
                    onPressed: _forgot, child: const Text('Forgot Password?')),
              ],
            ),
            FilledButton(
                style: primaryButton,
                onPressed: _logIn,
                child: const Text('Sign In')),
            const SizedBox(height: 12),
            const Center(child: Text('or')),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _socialButton(
                    'assets/apple.png', 40, () => _social(appleSignIn)),
                _socialButton(
                    'assets/google.png', 54, () => _social(googleSignIn)),
                _socialButton('assets/facebook.png', 36,
                    () => showMessage(context, 'Facebook is not set up yet')),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("Don't have an account?"),
                TextButton(
                  onPressed: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const SignUpPage())),
                  child: const Text('Sign up'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
