import 'package:base32/base32.dart';
import 'package:otp/otp.dart';

const _algorithms = {
  'SHA1': Algorithm.SHA1,
  'SHA256': Algorithm.SHA256,
  'SHA512': Algorithm.SHA512,
};

/// Builds a stored code entry, or null if the secret is not usable.
Map<String, dynamic>? totpEntry(String label, String secret,
    {int digits = 6, int period = 30, String algorithm = 'SHA1'}) {
  final s = secret.replaceAll(RegExp(r'[\s=-]'), '').toUpperCase();
  try {
    if (s.isEmpty || base32.decode(s).isEmpty) return null;
  } catch (_) {
    return null;
  }
  if (digits < 6 || digits > 8 || period <= 0) return null;
  if (!_algorithms.containsKey(algorithm)) return null;
  return {
    'label': label,
    'secret': s,
    'digits': digits,
    'period': period,
    'algorithm': algorithm,
  };
}

/// Parses an otpauth://totp/... QR code.
Map<String, dynamic>? parseOtpAuth(String raw) {
  try {
    final uri = Uri.parse(raw);
    if (uri.scheme != 'otpauth' || uri.host != 'totp') return null;
    final q = uri.queryParameters;
    final name = uri.pathSegments.isEmpty ? '' : uri.pathSegments.join('/');
    final issuer = q['issuer'];
    final label = issuer == null || name.startsWith('$issuer:')
        ? name
        : '$issuer: $name';
    return totpEntry(label, q['secret'] ?? '',
        digits: int.parse(q['digits'] ?? '6'),
        period: int.parse(q['period'] ?? '30'),
        algorithm: (q['algorithm'] ?? 'SHA1').toUpperCase());
  } catch (_) {
    return null;
  }
}

String totpCode(Map<String, dynamic> e, DateTime now) =>
    OTP.generateTOTPCodeString(e['secret'], now.millisecondsSinceEpoch,
        length: e['digits'],
        interval: e['period'],
        algorithm: _algorithms[e['algorithm']]!,
        isGoogle: true);
