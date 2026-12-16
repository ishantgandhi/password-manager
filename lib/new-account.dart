import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import 'main.dart';
import 'qrscanner-page.dart';
import 'store.dart';
import 'totp.dart';

/// Add a password, or view and edit an existing one.
class NewAccount extends StatefulWidget {
  final Map<String, dynamic>? entry;
  const NewAccount({super.key, this.entry});

  @override
  State<NewAccount> createState() => _NewAccountState();
}

class _NewAccountState extends State<NewAccount> {
  late final _app = TextEditingController(text: widget.entry?['app']);
  late final _user = TextEditingController(text: widget.entry?['user']);
  late final _password = TextEditingController(text: widget.entry?['password']);
  late final _notes = TextEditingController(text: widget.entry?['notes']);
  late String? _icon = widget.entry?['icon'];
  bool _hidden = true;
  late Map<String, dynamic>? _totp = widget.entry?['totp'];
  late bool _useTotp = _totp != null;
  final _setupKey = TextEditingController();
  late final Timer _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_totp != null) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  Future<void> _scan() async {
    final found = await Navigator.push<Map<String, dynamic>>(
        context,
        MaterialPageRoute(
            builder: (c) => QRScannerPage(
                onScanned: (e) async => Navigator.pop(c, e))));
    if (found != null && mounted) setState(() => _totp = found);
  }

  Future<void> _pickIcon() async {
    try {
      final file = await ImagePicker()
          .pickImage(source: ImageSource.gallery, maxWidth: 200);
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (mounted) setState(() => _icon = base64Encode(bytes));
    } catch (_) {
      if (mounted) showMessage(context, 'Could not open that photo');
    }
  }

  Future<void> _save() async {
    if (_app.text.trim().isEmpty || _password.text.isEmpty) {
      showMessage(context, 'Application name and password are required');
      return;
    }
    var totp = _useTotp ? _totp : null;
    if (_useTotp && _setupKey.text.trim().isNotEmpty) {
      totp = totpEntry(_app.text.trim(), _setupKey.text);
      if (totp == null) {
        showMessage(context, 'That setup key is not valid');
        return;
      }
    }
    await Store.put('entries', {
      'totp': totp,
      'id': widget.entry?['id'],
      'app': _app.text.trim(),
      'user': _user.text.trim(),
      'password': _password.text,
      'notes': _notes.text,
      'icon': _icon,
      'uses': widget.entry?['uses'] ?? 0,
      'created':
          widget.entry?['created'] ?? DateTime.now().millisecondsSinceEpoch,
    });
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Delete this entry?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Delete')),
        ],
      ),
    );
    if (yes != true) return;
    await Store.remove('entries', widget.entry!['id']);
    if (mounted) Navigator.pop(context);
  }

  Widget _field(String label, TextEditingController c,
          {bool hidden = false, int lines = 1, Widget? suffix}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: TextField(
          controller: c,
          obscureText: hidden,
          autocorrect: false,
          maxLines: lines,
          decoration: InputDecoration(
              labelText: label,
              suffixIcon: suffix,
              border: const OutlineInputBorder()),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title:
              Text(widget.entry == null ? 'Add Password' : 'Edit Password')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: GestureDetector(
              onTap: _pickIcon,
              child: CircleAvatar(
                radius: 44,
                backgroundImage:
                    _icon == null ? null : MemoryImage(base64Decode(_icon!)),
                child: _icon == null
                    ? const Icon(Icons.add_photo_alternate, size: 32)
                    : null,
              ),
            ),
          ),
          const SizedBox(height: 24),
          _field('Application Name', _app),
          _field('Username', _user),
          _field('Password', _password,
              hidden: _hidden,
              suffix: Row(mainAxisSize: MainAxisSize.min, children: [
                IconButton(
                  icon: Icon(
                      _hidden ? Icons.visibility : Icons.visibility_off),
                  onPressed: () => setState(() => _hidden = !_hidden),
                ),
                IconButton(
                  icon: const Icon(Icons.copy),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: _password.text));
                    showMessage(context, 'Password copied');
                  },
                ),
              ])),
          _field('Additional Notes', _notes, lines: 4),
          SwitchListTile(
            title: const Text('Enable Timed One-Time Password?'),
            value: _useTotp,
            onChanged: (v) => setState(() => _useTotp = v),
          ),
          if (_useTotp) ...[
            if (_totp != null)
              ListTile(
                title: Text(totpCode(_totp!, DateTime.now()),
                    style: const TextStyle(
                        fontSize: 28, fontWeight: FontWeight.bold)),
                trailing: const Icon(Icons.copy),
                onTap: () {
                  Clipboard.setData(ClipboardData(
                      text: totpCode(_totp!, DateTime.now())));
                  showMessage(context, 'Code copied');
                },
              ),
            _field(_totp == null ? 'Setup key' : 'Replace setup key',
                _setupKey),
            OutlinedButton.icon(
                onPressed: _scan,
                icon: const Icon(Icons.qr_code),
                label: const Text('Scan QR code')),
            const SizedBox(height: 16),
          ],
          FilledButton(onPressed: _save, child: const Text('Save')),
          if (widget.entry != null)
            TextButton(onPressed: _delete, child: const Text('Delete Entry')),
        ],
      ),
    );
  }
}
