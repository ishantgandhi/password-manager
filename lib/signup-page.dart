// ignore_for_file: file_names
import 'package:flutter/material.dart';

import 'gate.dart';
import 'home.dart';
import 'main.dart';
import 'six-digit-passcode.dart';
import 'store.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  String? _twoFA;
  Map<String, String> _errors = {};
  bool _hidden = true;

  Future<void> _signUp() async {
    final name = _name.text.trim().split(RegExp(r'\s+'));
    final email = _email.text.trim().toLowerCase();
    setState(() => _errors = {
          if (name.first.isEmpty) 'name': 'Invalid Name',
          if (!email.contains('@')) 'email': 'Invalid Email Address',
          if (_password.text.length < 8) 'password': 'Use at least 8 characters',
          if (_password.text != _confirm.text)
            'confirm': 'Those passwords didn’t match. Try again.',
          if (_twoFA == null)
            '2fa': 'Please select a two-factor authentication method',
        });
    if (_errors.isNotEmpty) return;
    if (await Store.profile() != null) {
      if (mounted) {
        showMessage(context, 'This device already has an account. Log in.');
      }
      return;
    }
    if (!mounted) return;
    // Set up the second factor first, so backing out creates no account.
    final ready = _twoFA == 'faceid'
        ? await faceId()
        : await Navigator.push<bool>(
                context,
                MaterialPageRoute(
                    builder: (_) =>
                        const SixDigitPasscodePage(create: true))) ==
            true;
    if (!mounted) return;
    if (!ready) return showMessage(context, 'Two-factor setup did not finish');
    await Store.saveProfile({
      ...?await Store.profile(), // holds the passcode just created
      'firstName': name.first,
      'lastName': name.skip(1).join(' '),
      'email': email,
      'password': Store.hashed(_password.text),
      'twoFA': _twoFA,
    });
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(context,
        MaterialPageRoute(builder: (_) => const HomePage()), (_) => false);
  }

  Widget _field(String key, String label, String hint, TextEditingController c,
          {bool hidden = false, TextInputType? keyboard}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: TextField(
          controller: c,
          obscureText: hidden,
          keyboardType: keyboard,
          autocorrect: false,
          decoration: InputDecoration(
              labelText: label,
              hintText: hint,
              errorText: _errors[key],
              border: const OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(10)))),
        ),
      );

  Widget _factor(String? value, IconData icon, String label) => Expanded(
        child: GestureDetector(
          onTap: () => value == null
              ? showMessage(context, 'SMS codes are not set up yet')
              : setState(() => _twoFA = value),
          child: Column(children: [
            CircleAvatar(
              radius: 44,
              backgroundColor: value != null && _twoFA == value
                  ? const Color(0xFFBCBCE0)
                  : const Color(0xFFE4E4F9),
              child: Icon(icon, size: 44, color: Colors.black),
            ),
            const SizedBox(height: 8),
            Text(label, textAlign: TextAlign.center),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign Up')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Sign up to PassPal',
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
          const Text('Enter your login details to create an account'),
          const SizedBox(height: 24),
          _field('name', 'Name', 'John Doe', _name),
          _field('email', 'Email', 'johndoe@gmail.com', _email,
              keyboard: TextInputType.emailAddress),
          _field('password', 'Password', 'Enter your password', _password,
              hidden: _hidden),
          _field('confirm', 'Confirm Password', 'Re-enter your password',
              _confirm,
              hidden: _hidden),
          CheckboxListTile(
            value: !_hidden,
            title: const Text('Show Password'),
            controlAffinity: ListTileControlAffinity.leading,
            onChanged: (v) => setState(() => _hidden = !v!),
          ),
          const SizedBox(height: 16),
          const Text('Select your two-factor authentication method',
              style: TextStyle(fontWeight: FontWeight.w500)),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _factor('faceid', Icons.face_rounded, 'Face ID'),
              _factor(null, Icons.textsms_rounded, 'SMS Passcode'),
              _factor('pin', Icons.dialpad_rounded, '6-Digit\nPasscode'),
            ],
          ),
          if (_errors['2fa'] != null)
            Text(_errors['2fa']!, style: const TextStyle(color: Colors.red)),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
              style: primaryButton,
              onPressed: _signUp,
              child: const Text('Sign Up')),
        ),
      ),
    );
  }
}
