import 'package:flutter/material.dart';

import 'change_password-page.dart';
import 'edit-profile-page.dart';
import 'edit_2fa-page.dart';
import 'gate.dart';
import 'store.dart';

class UserProfilePage extends StatefulWidget {
  const UserProfilePage({super.key});

  @override
  State<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends State<UserProfilePage> {
  Map<String, dynamic> _profile = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await Store.profile() ?? {};
    if (mounted) setState(() => _profile = p);
  }

  Widget _button(String label, IconData icon, VoidCallback onPressed) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: FilledButton.tonalIcon(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(55)),
          onPressed: onPressed,
          icon: Icon(icon),
          label: Text(label),
        ),
      );

  Future<void> _push(Widget page) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(32),
        children: [
          const CircleAvatar(
              radius: 70, backgroundImage: AssetImage('assets/paisley.jpg')),
          const SizedBox(height: 20),
          Text('${_profile['firstName'] ?? ''} ${_profile['lastName'] ?? ''}',
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          Text(_profile['email'] ?? '', textAlign: TextAlign.center),
          const SizedBox(height: 32),
          _button('Account Settings', Icons.settings,
              () => _push(const EditProfilePage())),
          if (_profile['password'] != null)
            _button('Change Password', Icons.lock,
                () => _push(const ChangePasswordPage())),
          _button('Two-Factor Authentication', Icons.verified_user,
              () => _push(const Edit2FAPage())),
          _button('Logout', Icons.logout, () => logOut(context)),
        ],
      ),
    );
  }
}
