// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:hashlib/codecs.dart';
import 'package:test/test.dart';

import 'utils.dart';
import 'package:hashlib/hashlib.dart';

void main() {
  final secret = Uint8List.fromList([
    0x1,
    0x2,
    0x3,
    0x4,
    0x5,
    0x6,
    0x7,
    0x8,
  ]);
  group('TOTP properties', () {
    test('algorithm name', () {
      expect(TOTP(secret).name, 'SHA1/HMAC');
      expect(TOTP(secret, algo: sha256).name, 'SHA-256/HMAC');
    });

    test('secret, label and issuer values', () {
      var totp = TOTP(secret, label: 'test label', issuer: 'test issuer');
      expect(totp.secret, equals(secret));
      expect(totp.label, equals('test label'));
      expect(totp.issuer, equals('test issuer'));

      var totp2 = TOTP(secret);
      expect(totp2.secret, equals(secret));
      expect(totp2.label, null);
      expect(totp2.issuer, null);
    });

    // Google Authenticator Key Uri Format, "Examples" section.
    test('uri matches the Key Uri Format example', () {
      final totp = TOTP(
        fromBase32('HXDMVJECJJWSRB3HWIZR4IFUGFTMXBOZ'),
        label: 'john.doe@email.com',
        issuer: 'ACME Co',
      );
      expect(
        totp.uri,
        'otpauth://totp/ACME%20Co:john.doe@email.com'
        '?secret=HXDMVJECJJWSRB3HWIZR4IFUGFTMXBOZ&issuer=ACME%20Co'
        '&algorithm=SHA1&digits=6&period=30',
      );
    });

    test('uri with other parameters and no issuer', () {
      final totp = TOTP(
        [0xff],
        algo: sha256,
        digits: 8,
        period: Duration(seconds: 60),
        label: 'bob',
      );
      expect(
        totp.uri,
        'otpauth://totp/bob?secret=74&algorithm=SHA256&digits=8&period=60',
      );
    });
  });

  group('TOTP known answers', () {
    test('should generate OTP of correct length', () {
      expect(TOTP(secret).valueString().length, equals(6));
    });

    // RFC 6238, Appendix B: 8 digits, 30-second period; the seed is the
    // ASCII string "1234567890" repeated to 20, 32 and 64 bytes.
    test('RFC 6238 test values', () {
      final seed = '1234567890' * 7;
      final algos = [sha1, sha256, sha512];
      final keys = [20, 32, 64];
      const vectors = {
        59: [94287082, 46119246, 90693936],
        1111111109: [7081804, 68084774, 25091201],
        1111111111: [14050471, 67062674, 99943326],
        1234567890: [89005924, 91819424, 93441116],
        2000000000: [69279037, 90698825, 38618901],
        20000000000: [65353130, 77737706, 47863826],
      };
      vectors.forEach((time, codes) {
        for (int i = 0; i < 3; ++i) {
          final totp = TOTP(
            utf8.encode(seed.substring(0, keys[i])),
            algo: algos[i],
            digits: 8,
          );
          totp.adjustClock(
              time * 1000 + 500 - DateTime.now().millisecondsSinceEpoch);
          expect(totp.value(), codes[i], reason: 'T=$time, ${algos[i].name}');
        }
      });
    });

    test('should generate different OTPs over time', () {
      var totp = TOTP(secret);
      int time = 30000 - totp.currentTime % 30000;
      totp.adjustClock(time);
      int otp1 = totp.value();
      totp.adjustClock(time + 30000);
      int otp2 = totp.value();
      expect(otp1, isNot(equals(otp2)));
      totp.adjustClock(time + 1);
      int otp3 = totp.value();
      expect(otp1, equals(otp3));
      totp.adjustClock(time - 100);
      int otp4 = totp.value();
      expect(otp1, isNot(equals(otp4)));
    });

    test('should adjust the clock correctly', () {
      var totp1 = TOTP(secret);
      var totp2 = TOTP(secret);
      totp2.adjustClock(30030);

      int otp1 = totp1.value();
      int otp2 = totp2.value();

      expect(otp1, isNot(equals(otp2)));
    });
  });

  group('TOTP verify', () {
    // RFC 6238, Appendix B: T = 1111111111 gives 14050471 with SHA-1.
    final key = utf8.encode('12345678901234567890');
    TOTP at(int seconds) {
      final totp = TOTP(key, digits: 8);
      totp.adjustClock(
          seconds * 1000 + 500 - DateTime.now().millisecondsSinceEpoch);
      return totp;
    }

    test('accepts the current code', () {
      expect(at(1111111111).verify(14050471), isTrue);
      expect(at(1111111111).verify(14050471, window: 0), isTrue);
    });

    test('rejects a wrong code', () {
      expect(at(1111111111).verify(14050472), isFalse);
    });

    test('accepts a code within the window', () {
      // The same code, one and two periods later.
      expect(at(1111111111 + 30).verify(14050471), isTrue);
      expect(at(1111111111 + 30).verify(14050471, window: 0), isFalse);
      expect(at(1111111111 + 60).verify(14050471), isFalse);
      expect(at(1111111111 + 60).verify(14050471, window: 2), isTrue);
      expect(at(1111111111 - 30).verify(14050471), isTrue);
    });

    test('a negative window throws', () {
      expect(
          () => at(0).verify(0, window: -1),
          throwsWith<ArgumentError>(
              'Invalid argument(s): The window must not be negative'));
    });

    test('value is unchanged after verify', () {
      final totp = at(1111111111);
      totp.verify(0, window: 3);
      expect(totp.value(), 14050471);
    });
  });

  group('TOTP paths agree', () {
    test('the counter is exact on every platform, past 2^32 periods', () {
      // A 1 ms period gives about 1.7e12 periods since 1970: more than 32
      // bits, which `>>>` on the web dropped.
      final totp = TOTP(secret, period: const Duration(milliseconds: 1));
      final before = totp.currentTime;
      totp.value();
      final after = totp.currentTime;
      final t = totp.counter.fold<int>(0, (n, b) => n * 256 + b);
      expect(t, inInclusiveRange(before, after));
    });

    test('stream should emit OTPs periodically', () async {
      int ms = 80;
      var totp = TOTP(secret, period: Duration(milliseconds: ms));
      totp.adjustClock(ms - totp.currentTime % ms);
      final otps = <int>{};
      var subscription = totp.stream.listen((otp) {
        otps.add(otp);
      });
      await Future.delayed(
        Duration(milliseconds: 4 * ms),
        subscription.cancel,
      );
      expect(otps.length, inInclusiveRange(2, 6));
    });

    test('stream should emit OTP string periodically', () async {
      int ms = 80;
      var totp = TOTP(secret, period: Duration(milliseconds: ms));
      totp.adjustClock(ms - totp.currentTime % ms);
      final otps = <String>{};
      var subscription = totp.streamString.listen((otp) {
        otps.add(otp);
      });
      await Future.delayed(
        Duration(milliseconds: 4 * ms),
        subscription.cancel,
      );
      expect(otps.length, inInclusiveRange(2, 6));
    });
  });

  group('TOTP rejection', () {
    test('a period under 1 millisecond throws', () {
      for (final period in [
        Duration.zero,
        const Duration(microseconds: 999),
        const Duration(seconds: -30),
      ]) {
        expect(
            () => TOTP(secret, period: period),
            throwsWith<ArgumentError>(
                'Invalid argument(s): The period must be at least 1 millisecond: $period'),
            reason: '$period');
      }
      expect(TOTP(secret, period: const Duration(milliseconds: 1)).value(),
          isNonNegative);
    });

    test('a hash shorter than 19 bytes throws', () {
      for (final algo in [md5, ripemd128]) {
        expect(
            () => TOTP(secret, algo: algo),
            throwsWith<ArgumentError>(
                'Invalid argument(s): The hash must give at least 19 bytes: ${algo.name}'),
            reason: algo.name);
      }
    });

    test('number of digits must be between 4 and 10', () {
      for (int i = 0; i < 20; ++i) {
        int cb() => TOTP(secret, digits: i).valueString().length;
        if (i < 4 || i > 10) {
          expect(
              cb,
              throwsWith<ArgumentError>(
                  'Invalid argument(s): The digits must be between 4 and 10'),
              reason: 'digits: $i');
        } else {
          expect(cb(), equals(i), reason: 'digits: $i');
        }
      }
    });
  });
}
