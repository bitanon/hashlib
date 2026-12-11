// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:convert';
import 'dart:typed_data';

import 'package:hashlib/hashlib.dart';
import 'package:test/test.dart';

import 'utils.dart';

/// The counter as 8 big-endian bytes.
Uint8List counterBytes(int c) {
  final out = Uint8List(8);
  for (int i = 7; i >= 0; --i, c >>>= 8) {
    out[i] = c & 0xFF;
  }
  return out;
}

void main() {
  final secret = utf8.encode('12345678901234567890');
  group('HOTP properties', () {
    test('uri', () {
      final hotp = HOTP(
        secret,
        counter: counterBytes(5),
        label: 'alice@example.com',
        issuer: 'Example',
      );
      expect(
        hotp.uri,
        'otpauth://hotp/Example:alice@example.com'
        '?secret=GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ'
        '&issuer=Example&algorithm=SHA1&digits=6&counter=5',
      );
    });

    test('uri with an empty counter', () {
      final hotp = HOTP([0xff], counter: [], label: 'x');
      expect(hotp.uri, endsWith('&counter=0'));
    });

    // Python: base64.b32encode(bytes([255])) -> '74======', 2**64,
    // urllib.parse.quote('a:b c é', safe="!'()*@") -> 'a%3Ab%20c%20%C3%A9'.
    test('uri escapes the label separator and reads a long counter', () {
      final hotp = HOTP(
        [0xff],
        counter: [1, 0, 0, 0, 0, 0, 0, 0, 0],
        label: 'a:b c é',
      );
      expect(
        hotp.uri,
        'otpauth://hotp/a%3Ab%20c%20%C3%A9'
        '?secret=74&algorithm=SHA1&digits=6&counter=18446744073709551616',
      );
    });
  });

  group('HOTP known answers', () {
    // RFC 4226, Appendix D: secret "12345678901234567890", HMAC-SHA-1.
    test('RFC 4226 test values', () {
      const codes = [
        755224, 287082, 359152, 969429, 338314, //
        254676, 287922, 162583, 399871, 520489,
      ];
      for (int c = 0; c < codes.length; ++c) {
        final hotp = HOTP(secret, counter: counterBytes(c));
        expect(hotp.value(), codes[c], reason: 'counter: $c');
      }
    });

    test('a 10-digit code keeps the whole 31-bit value', () {
      // RFC 4226, Appendix D: counter 0 has the truncated value 1284755224.
      final hotp = HOTP(secret, digits: 10, counter: counterBytes(0));
      expect(hotp.valueString(), '1284755224');
    });
  });

  group('HOTP rejection', () {
    test('a hash shorter than 19 bytes throws', () {
      // The code reads 4 bytes from an offset of up to 15.
      for (final algo in [md4, md5, ripemd128]) {
        expect(
            () => HOTP(secret, algo: algo, counter: counterBytes(0)),
            throwsWith<ArgumentError>(
                'Invalid argument(s): The hash must give at least 19 bytes: ${algo.name}'),
            reason: algo.name);
      }
      for (final algo in [sha1, ripemd160, sha256, sha512]) {
        expect(HOTP(secret, algo: algo, counter: counterBytes(0)).value(),
            isNonNegative,
            reason: algo.name);
      }
    });

    test('digits must be between 4 and 10', () {
      for (int i = 0; i < 20; ++i) {
        String cb() =>
            HOTP(secret, digits: i, counter: counterBytes(0)).valueString();
        if (i < 4 || i > 10) {
          expect(
              cb,
              throwsWith<ArgumentError>(
                  'Invalid argument(s): The digits must be between 4 and 10'),
              reason: 'digits: $i');
        } else {
          expect(cb().length, equals(i), reason: 'digits: $i');
        }
      }
    });
  });
}
