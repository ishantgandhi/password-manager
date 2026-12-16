// ignore_for_file: file_names
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'store.dart';

/// Creates a passcode (entered twice) or checks it. Pops true on success.
class SixDigitPasscodePage extends StatefulWidget {
  final bool create;
  const SixDigitPasscodePage({super.key, this.create = false});

  @override
  State<SixDigitPasscodePage> createState() => _SixDigitPasscodePageState();
}

class _SixDigitPasscodePageState extends State<SixDigitPasscodePage> {
  final _controller = TextEditingController();
  String? _first;
  String _error = '';
  int _tries = 0;

  Future<void> _submit(String pin) async {
    if (pin.length < 6) return;
    _controller.clear();
    final p = await Store.profile() ?? {};
    if (!mounted) return;
    if (!widget.create) {
      if (Store.matches(pin, p['pin'])) return Navigator.pop(context, true);
      if (++_tries >= 5) return Navigator.pop(context, false);
      setState(() => _error = 'Wrong passcode, ${5 - _tries} tries left');
    } else if (_first == null) {
      setState(() {
        _first = pin;
        _error = '';
      });
    } else if (_first == pin) {
      p['pin'] = Store.hashed(pin);
      await Store.saveProfile(p);
      if (mounted) Navigator.pop(context, true);
    } else {
      setState(() {
        _first = null;
        _error = 'Passcodes didn’t match, start again';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.all(32),
        children: [
          Text(
              !widget.create
                  ? 'Enter your passcode'
                  : _first == null
                      ? 'Create a six digit passcode'
                      : 'Enter it again',
              style:
                  const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          TextField(
            controller: _controller,
            autofocus: true,
            obscureText: true,
            maxLength: 6,
            textAlign: TextAlign.center,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: const TextStyle(fontSize: 28, letterSpacing: 12),
            onChanged: _submit,
          ),
          Text(_error, style: const TextStyle(color: Colors.red)),
        ],
      ),
    );
  }
}
