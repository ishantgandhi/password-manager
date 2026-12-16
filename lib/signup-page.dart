// ignore_for_file: file_names
import 'package:flutter/material.dart';

import 'gate.dart';
import 'main.dart';
import 'store.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _first = TextEditingController();
  final _last = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _hidden = true;

  Future<void> _signUp() async {
    final email = _email.text.trim().toLowerCase();
    final problem = _first.text.trim().isEmpty
        ? 'Enter your first name'
        : !email.contains('@')
            ? 'Enter a valid email'
            : _password.text.length < 8
                ? 'Use a password of at least 8 characters'
                : _password.text != _confirm.text
                    ? 'Those passwords didn’t match'
                    : await Store.profile() != null
                        ? 'This device already has an account. Log in instead.'
                        : null;
    if (!mounted) return;
    if (problem != null) return showMessage(context, problem);
    await Store.saveProfile({
      'firstName': _first.text.trim(),
      'lastName': _last.text.trim(),
      'email': email,
      'phone': _phone.text.trim(),
      'password': Store.hashed(_password.text),
    });
    if (mounted) await enterApp(context);
  }

  Widget _field(String label, TextEditingController c,
          {bool hidden = false, TextInputType? keyboard}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: TextField(
          controller: c,
          obscureText: hidden,
          keyboardType: keyboard,
          autocorrect: false,
          decoration: InputDecoration(
              labelText: label, border: const OutlineInputBorder()),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign Up')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Sign up to PassPal',
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.w700)),
          const SizedBox(height: 20),
          _field('First Name', _first),
          _field('Last Name', _last),
          _field('Email', _email, keyboard: TextInputType.emailAddress),
          _field('Phone Number', _phone, keyboard: TextInputType.phone),
          _field('Password', _password, hidden: _hidden),
          _field('Confirm Password', _confirm, hidden: _hidden),
          CheckboxListTile(
            value: !_hidden,
            title: const Text('Show Password'),
            controlAffinity: ListTileControlAffinity.leading,
            onChanged: (v) => setState(() => _hidden = !v!),
          ),
          FilledButton(onPressed: _signUp, child: const Text('Sign Up')),
        ],
      ),
    );
  }
}
