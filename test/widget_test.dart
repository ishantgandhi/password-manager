import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:password_manager/store.dart';
import 'package:password_manager/totp.dart';

void main() {
  test('account password and vault entries', () async {
    FlutterSecureStorage.setMockInitialValues({});
    await Store.saveProfile(
        {'email': 'a@b.test', 'password': Store.hashed('test-only-pass')});
    expect(await Store.checkPassword('A@b.test ', 'test-only-pass'), isTrue);
    expect(await Store.checkPassword('a@b.test', 'wrong'), isFalse);

    final entry = <String, dynamic>{'app': 'x'};
    await Store.put('entries', entry);
    await Store.put('entries', entry..['app'] = 'y');
    expect((await Store.list('entries')).single['app'], 'y');
    await Store.remove('entries', entry['id']);
    expect(await Store.list('entries'), isEmpty);
  });

  test('TOTP matches the RFC 6238 vector', () {
    final e = parseOtpAuth(
        'otpauth://totp/Acme:me?secret=GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ&issuer=Acme')!;
    expect(e['label'], 'Acme:me');
    expect(
        totpCode(e, DateTime.fromMillisecondsSinceEpoch(59000, isUtc: true)),
        '287082');
    expect(parseOtpAuth('https://example.com'), isNull);
    expect(totpEntry('bad', '!!!'), isNull);
  });
}
