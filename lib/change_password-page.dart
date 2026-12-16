// ignore_for_file: file_names
import 'package:flutter/material.dart';

import 'main.dart';
import 'store.dart';

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();
  bool _hidden = true;

  Future<void> _save() async {
    final p = await Store.profile();
    if (!mounted || p == null) return;
    if (!Store.matches(_current.text, p['password'])) {
      showMessage(context, 'Current password is wrong');
    } else if (_next.text.length < 8) {
      showMessage(context, 'Use at least 8 characters');
    } else if (_next.text != _confirm.text) {
      showMessage(context, 'Those passwords don’t match');
    } else {
      p['password'] = Store.hashed(_next.text);
      await Store.saveProfile(p);
      if (!mounted) return;
      showMessage(context, 'Password changed');
      Navigator.pop(context);
    }
  }

  Widget _field(String label, TextEditingController c) => Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: TextField(
          controller: c,
          obscureText: _hidden,
          decoration: InputDecoration(
              labelText: label, border: const OutlineInputBorder()),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Change Password')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _field('Current Password', _current),
          _field('New Password', _next),
          _field('Confirm Password', _confirm),
          SwitchListTile(
              title: const Text('Show passwords'),
              value: !_hidden,
              onChanged: (v) => setState(() => _hidden = !v)),
          FilledButton(onPressed: _save, child: const Text('Save')),
        ],
      ),
    );
  }
}
