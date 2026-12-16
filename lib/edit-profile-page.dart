import 'package:flutter/material.dart';

import 'main.dart';
import 'store.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _fields = {
    'firstName': TextEditingController(),
    'lastName': TextEditingController(),
    'email': TextEditingController(),
    'phone': TextEditingController(),
  };
  static const _labels = ['First Name', 'Last Name', 'Email', 'Phone Number'];

  @override
  void initState() {
    super.initState();
    Store.profile().then((p) {
      _fields.forEach((k, c) => c.text = p?[k] ?? '');
    });
  }

  Future<void> _save() async {
    final email = _fields['email']!.text.trim().toLowerCase();
    if (!email.contains('@')) {
      showMessage(context, 'Enter a valid email');
      return;
    }
    final p = await Store.profile() ?? {};
    _fields.forEach((k, c) => p[k] = c.text.trim());
    p['email'] = email;
    await Store.saveProfile(p);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Account Settings'),
        actions: [TextButton(onPressed: _save, child: const Text('Save'))],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          for (final (i, c) in _fields.values.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: TextField(
                controller: c,
                autocorrect: false,
                decoration: InputDecoration(
                    labelText: _labels[i], border: const OutlineInputBorder()),
              ),
            ),
        ],
      ),
    );
  }
}
