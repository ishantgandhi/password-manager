import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'main.dart';
import 'new-account.dart';
import 'store.dart';

class AccountsPage extends StatefulWidget {
  const AccountsPage({super.key});

  @override
  State<AccountsPage> createState() => _AccountsPageState();
}

class _AccountsPageState extends State<AccountsPage> {
  static const _sorts = ['Recently Added', 'Most Used', 'Least Used'];
  List<Map<String, dynamic>> _entries = [];
  String _query = '';
  String _sort = _sorts.first;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final entries = await Store.list('entries');
    if (mounted) setState(() => _entries = entries);
  }

  Future<void> _open([Map<String, dynamic>? entry]) async {
    if (entry != null) await _used(entry);
    if (!mounted) return;
    await Navigator.push(context,
        MaterialPageRoute(builder: (_) => NewAccount(entry: entry)));
    await _load();
  }

  Future<void> _used(Map<String, dynamic> entry) async {
    entry['uses'] = (entry['uses'] ?? 0) + 1;
    await Store.put('entries', entry);
  }

  Future<void> _copy(Map<String, dynamic> entry) async {
    await Clipboard.setData(ClipboardData(text: entry['password']));
    await _used(entry);
    if (!mounted) return;
    showMessage(context, 'Password copied');
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final q = _query.toLowerCase();
    final shown = _entries
        .where((e) => '${e['app']} ${e['user']}'.toLowerCase().contains(q))
        .toList()
      ..sort((a, b) => switch (_sort) {
            'Most Used' => (b['uses'] ?? 0).compareTo(a['uses'] ?? 0),
            'Least Used' => (a['uses'] ?? 0).compareTo(b['uses'] ?? 0),
            _ => b['created'].compareTo(a['created']),
          });
    return Scaffold(
      appBar: AppBar(title: const Text('Passwords')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add-password',
        onPressed: _open,
        icon: const Icon(Icons.add),
        label: const Text('Add Password'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SearchBar(
              leading: const Icon(Icons.search),
              hintText: 'Search passwords...',
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                for (final s in _sorts)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(s),
                      selected: _sort == s,
                      onSelected: (_) => setState(() => _sort = s),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: shown.isEmpty
                ? Center(
                    child: Text(_entries.isEmpty
                        ? 'No passwords saved yet'
                        : 'No matches'))
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 88),
                    itemCount: shown.length,
                    itemBuilder: (_, i) {
                      final e = shown[i];
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundImage: e['icon'] == null
                              ? null
                              : MemoryImage(base64Decode(e['icon'])),
                          child: e['icon'] == null
                              ? Text(e['app'][0].toUpperCase())
                              : null,
                        ),
                        title: Text(e['app']),
                        subtitle: Text(e['user']),
                        trailing: IconButton(
                          tooltip: 'Copy password',
                          icon: const Icon(Icons.copy),
                          onPressed: () => _copy(e),
                        ),
                        onTap: () => _open(e),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
