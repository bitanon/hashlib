import 'dart:typed_data';

import 'package:hashlib/codecs.dart';
import 'package:hashlib/hashlib.dart';

import 'common.dart';

void otp() {
  section('One-time passwords');
  // RFC 4226, appendix D
  final secret = '12345678901234567890'.codeUnits;
  final zero = Uint8List(8);
  check('HOTP counter=0', HOTP(secret, counter: zero).value(), 755224);
  check('HOTP counter=9',
      HOTP(secret, counter: fromHex('0000000000000009')).value(), 520489);
  check('HOTP 8 digits', HOTP(secret, counter: zero, digits: 8).valueString(),
      '84755224');

  final totp = TOTP(iv, label: 'alice@example.com', issuer: 'Example');
  show('TOTP', totp.valueString());
  show('TOTP/SHA-256 8 digits', TOTP(iv, algo: sha256, digits: 8).value());
  show('TOTP uri', totp.uri);
  check('TOTP verify', totp.verify(totp.value()), true);
}
