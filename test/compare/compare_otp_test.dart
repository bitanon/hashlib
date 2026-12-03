// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// ignore_for_file: library_annotations

@Tags(['vm-only'])

import 'package:hashlib/codecs.dart';
import 'package:hashlib/hashlib.dart';
import 'package:hashlib/random.dart';
import 'package:otp/otp.dart' as otp;
import 'package:test/test.dart';

// Differential tests of HOTP and TOTP against package:otp. Its `isGoogle`
// mode base32-decodes the secret, so both sides use the same key bytes.
void main() {
  group('otp package comparison', () {
    final algos = <BlockHashBase, otp.Algorithm>{
      sha1: otp.Algorithm.SHA1,
      sha256: otp.Algorithm.SHA256,
      sha512: otp.Algorithm.SHA512,
    };

    test('HOTP', () {
      algos.forEach((algo, theirAlgo) {
        for (final digits in [6, 8]) {
          for (int i = 0; i < 50; ++i) {
            final key = randomBytes(20);
            final counter = i * 997 + i * i * 65537;
            final ours = HOTP(
              key,
              counter: [
                for (int s = 56; s >= 0; s -= 8) (counter >>> s) & 0xFF
              ],
              digits: digits,
              algo: algo,
            ).value();
            final theirs = otp.OTP.generateHOTPCode(
              toBase32(key, padding: false),
              counter,
              length: digits,
              algorithm: theirAlgo,
              isGoogle: true,
            );
            expect(ours, theirs,
                reason: '${algo.name}, digits: $digits, counter: $counter');
          }
        }
      });
    });

    test('TOTP', () {
      algos.forEach((algo, theirAlgo) {
        for (final period in [30, 60]) {
          for (int i = 0; i < 20; ++i) {
            final key = randomBytes(32);
            // the middle of a period, so a few ms of drift cannot cross it
            final time = (1700000000 ~/ period + i * 1013) * period * 1000 +
                period * 500;
            final totp =
                TOTP(key, algo: algo, period: Duration(seconds: period));
            totp.adjustClock(time - DateTime.now().millisecondsSinceEpoch);
            final theirs = otp.OTP.generateTOTPCode(
              toBase32(key, padding: false),
              time,
              interval: period,
              algorithm: theirAlgo,
              isGoogle: true,
            );
            expect(totp.value(), theirs,
                reason: '${algo.name}, period: $period, time: $time');
          }
        }
      });
    });
  });
}
