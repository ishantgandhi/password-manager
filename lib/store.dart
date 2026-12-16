import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Everything the app saves, in the iOS Keychain / Android Keystore.
/// This is the only place that touches storage: swap it out to add a backend.
// ponytail: one account per device, lists stored as one JSON value each;
// move to an encrypted database if vaults reach thousands of entries.
class Store {
  static const _s = FlutterSecureStorage();

  static Future<Map<String, dynamic>?> profile() async {
    final v = await _s.read(key: 'profile');
    return v == null ? null : jsonDecode(v) as Map<String, dynamic>;
  }

  static Future<void> saveProfile(Map<String, dynamic> p) =>
      _s.write(key: 'profile', value: jsonEncode(p));

  static String _hash(String secret, String salt) {
    List<int> bytes = utf8.encode('$salt:$secret');
    for (var i = 0; i < 20000; i++) {
      bytes = sha256.convert(bytes).bytes;
    }
    return base64.encode(bytes);
  }

  static Map<String, String> hashed(String secret) {
    final r = Random.secure();
    final salt = base64.encode(List.generate(16, (_) => r.nextInt(256)));
    return {'salt': salt, 'hash': _hash(secret, salt)};
  }

  static bool matches(String secret, Object? stored) =>
      stored is Map && _hash(secret, stored['salt']) == stored['hash'];

  static Future<bool> checkPassword(String email, String password) async {
    final p = await profile();
    return p != null &&
        p['email'] == email.trim().toLowerCase() &&
        matches(password, p['password']);
  }

  static Future<List<Map<String, dynamic>>> list(String key) async {
    final v = await _s.read(key: key);
    if (v == null) return [];
    return (jsonDecode(v) as List).cast<Map<String, dynamic>>();
  }

  /// Adds the item, or replaces the one with the same id.
  static Future<void> put(String key, Map<String, dynamic> item) async {
    item['id'] ??= DateTime.now().microsecondsSinceEpoch.toString();
    final items = await list(key);
    final i = items.indexWhere((e) => e['id'] == item['id']);
    i < 0 ? items.add(item) : items[i] = item;
    await _s.write(key: key, value: jsonEncode(items));
  }

  static Future<void> remove(String key, String id) async {
    final items = await list(key);
    items.removeWhere((e) => e['id'] == id);
    await _s.write(key: key, value: jsonEncode(items));
  }

  static Future<bool> remembered() async =>
      await _s.read(key: 'remember') == 'true';

  static Future<void> setRemember(bool v) =>
      _s.write(key: 'remember', value: '$v');

  static Future<void> eraseAll() => _s.deleteAll();
}
