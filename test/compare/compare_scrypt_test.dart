// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// ignore_for_file: library_annotations

@Tags(['vm-only'])

import 'dart:typed_data';

import 'package:hashlib/codecs.dart';
import 'package:hashlib/hashlib.dart';
import 'package:hashlib/random.dart';
import 'package:pointycastle/key_derivators/api.dart' as pc_kdf;
import 'package:pointycastle/key_derivators/scrypt.dart' as pc_scrypt;
import 'package:test/test.dart';

String _pointyCastle(
  List<int> password,
  List<int> salt,
  int n,
  int r,
  int p,
  int dklen,
) {
  final kdf = pc_scrypt.Scrypt()
    ..init(pc_kdf.ScryptParameters(n, r, p, dklen, Uint8List.fromList(salt)));
  return toHex(kdf.process(Uint8List.fromList(password)));
}

void main() {
  group('scrypt comparison with pointycastle', () {
    test('over password and salt lengths 0..99', () {
      for (int i = 0; i < 100; ++i) {
        final password = randomBytes(i);
        final salt = randomBytes(99 - i);
        final out1 = Scrypt(
          salt: salt,
          cost: 16,
          blockSize: 2,
          parallelism: 1,
          derivedKeyLength: 32,
        ).convert(password).hex();
        final out2 = _pointyCastle(password, salt, 16, 2, 1, 32);
        expect(out1, equals(out2), reason: 'password length: $i');
      }
    });

    test('over N, r and p combinations', () {
      final password = randomBytes(16);
      final salt = randomBytes(16);
      for (final n in [2, 4, 32, 256, 1024]) {
        for (final r in [1, 2, 3, 8]) {
          for (final p in [1, 2, 3]) {
            final out1 = Scrypt(
              salt: salt,
              cost: n,
              blockSize: r,
              parallelism: p,
              derivedKeyLength: 64,
            ).convert(password).hex();
            final out2 = _pointyCastle(password, salt, n, r, p, 64);
            expect(out1, equals(out2), reason: 'N=$n, r=$r, p=$p');
          }
        }
      }
    });

    test('over derived key lengths 1..99', () {
      final password = randomBytes(16);
      final salt = randomBytes(16);
      for (int k = 1; k < 100; ++k) {
        final out1 = Scrypt(
          salt: salt,
          cost: 8,
          blockSize: 1,
          parallelism: 1,
          derivedKeyLength: k,
        ).convert(password).hex();
        final out2 = _pointyCastle(password, salt, 8, 1, 1, k);
        expect(out1, equals(out2), reason: 'key length: $k');
      }
    });

    test('ScryptSecurity.little preset', () {
      final password = randomBytes(16);
      final salt = randomBytes(16);
      const s = ScryptSecurity.little;
      final out1 = Scrypt.fromSecurity(s, salt: salt).convert(password).hex();
      final out2 = _pointyCastle(password, salt, s.N, s.r, s.p, 64);
      expect(out1, equals(out2));
    });
  });
}
