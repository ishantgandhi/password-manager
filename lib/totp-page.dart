import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'main.dart';
import 'store.dart';
import 'totp.dart';

class AuthenticatorPage extends StatefulWidget {
  final bool active;
  const AuthenticatorPage({super.key, required this.active});

  @override
  State<AuthenticatorPage> createState() => _AuthenticatorPageState();
}

class _AuthenticatorPageState extends State<AuthenticatorPage> {
  List<Map<String, dynamic>> _codes = [];
  late final Timer _tick;

  @override
  void initState() {
    super.initState();
    _load();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (widget.active) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final codes = [
      ...await Store.list('codes'),
      // Codes attached to a saved password; edited from that entry.
      for (final e in await Store.list('entries'))
        if (e['totp'] != null)
          <String, dynamic>{
            ...e['totp'],
            'id': 'entry-${e['id']}',
            'label': e['app'],
            'fromEntry': true,
          },
    ];
    if (mounted) setState(() => _codes = codes);
  }

  Future<void> _addManually() async {
    final label = TextEditingController();
    final secret = TextEditingController();
    final add = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Add a setup key'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
              controller: label,
              decoration: const InputDecoration(labelText: 'Account name')),
          TextField(
              controller: secret,
              autocorrect: false,
              decoration: const InputDecoration(labelText: 'Setup key')),
        ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Add')),
        ],
      ),
    );
    if (add != true) return;
    final entry = totpEntry(label.text.trim(), secret.text);
    if (entry == null) {
      if (mounted) showMessage(context, 'That setup key is not valid');
      return;
    }
    await Store.put('codes', entry);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return Scaffold(
      appBar: AppBar(title: const Text('Codes')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add-code',
        onPressed: _addManually,
        icon: const Icon(Icons.add),
        label: const Text('Enter Key'),
      ),
      body: _codes.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text('Scan a QR code or enter a setup key to add one',
                    textAlign: TextAlign.center),
              ),
            )
          : ListView(
              padding: const EdgeInsets.only(bottom: 88),
              children: [
                for (final e in _codes)
                  Dismissible(
                    key: ValueKey(e['id']),
                    direction: e['fromEntry'] == true
                        ? DismissDirection.none
                        : DismissDirection.endToStart,
                    background: Container(
                      color: Colors.red,
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 24),
                      child: const Icon(Icons.delete, color: Colors.white),
                    ),
                    confirmDismiss: (_) => showDialog<bool>(
                      context: context,
                      builder: (c) => AlertDialog(
                        title: const Text('Delete this code?'),
                        content: const Text(
                            'You could be locked out of that account.'),
                        actions: [
                          TextButton(
                              onPressed: () => Navigator.pop(c, false),
                              child: const Text('Cancel')),
                          TextButton(
                              onPressed: () => Navigator.pop(c, true),
                              child: const Text('Delete')),
                        ],
                      ),
                    ),
                    onDismissed: (_) {
                      setState(() => _codes.remove(e));
                      Store.remove('codes', e['id']);
                    },
                    child: ListTile(
                      title: Text(e['label']),
                      subtitle: Text(totpCode(e, now),
                          style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 4)),
                      trailing: Text(
                          '${e['period'] - (now.millisecondsSinceEpoch ~/ 1000) % e['period']}s'),
                      onTap: () {
                        Clipboard.setData(ClipboardData(
                            text: totpCode(e, DateTime.now())));
                        showMessage(context, 'Code copied');
                      },
                    ),
                  ),
              ],
            ),
    );
  }
}
