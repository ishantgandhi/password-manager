// ignore_for_file: file_names
import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';

import 'gate.dart';
import 'main.dart';
import 'six-digit-passcode.dart';
import 'sms-passcode.dart';
import 'store.dart';

class Edit2FAPage extends StatefulWidget {
  const Edit2FAPage({super.key});

  @override
  State<Edit2FAPage> createState() => _Edit2FAPageState();
}

class _Edit2FAPageState extends State<Edit2FAPage> {
  String? _method;

  @override
  void initState() {
    super.initState();
    Store.profile().then((p) {
      if (mounted) setState(() => _method = p?['twoFA']);
    });
  }

  Future<void> _choose(String? method) async {
    if (method == 'faceid') {
      var ok = false;
      try {
        ok = await LocalAuthentication().isDeviceSupported() && await faceId();
      } catch (_) {}
      if (!ok) {
        if (mounted) showMessage(context, 'Face ID is not set up here');
        return;
      }
    }
    if (method == 'pin') {
      final set = await Navigator.push<bool>(
          context,
          MaterialPageRoute(
              builder: (_) => const SixDigitPasscodePage(create: true)));
      if (set != true) return;
    }
    final p = await Store.profile() ?? {};
    p['twoFA'] = method;
    await Store.saveProfile(p);
    if (!mounted) return;
    setState(() => _method = method);
    showMessage(context, 'Two-factor method updated');
  }

  Widget _option(String? value, String label, IconData icon) => ListTile(
        leading: Icon(icon),
        title: Text(label),
        trailing: _method == value ? const Icon(Icons.check) : null,
        onTap: () => _choose(value),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('2FA Preference')),
      body: ListView(
        children: [
          _option(null, 'Off', Icons.lock_open),
          _option('faceid', 'Face ID', Icons.face),
          _option('pin', '6-Digit Passcode', Icons.dialpad),
          ListTile(
            leading: const Icon(Icons.textsms),
            title: const Text('SMS Passcode'),
            subtitle: const Text('Not set up yet'),
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const SMSPasscodePage())),
          ),
        ],
      ),
    );
  }
}
