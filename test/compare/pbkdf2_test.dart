// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

@Tags(['vm-only'])
library;

import 'dart:typed_data';

import 'package:hashlib/codecs.dart';
import 'package:hashlib/hashlib.dart';
import 'package:hashlib/random.dart';
import 'package:pointycastle/api.dart' as pc;
import 'package:pointycastle/digests/md5.dart' as pc_md5;
import 'package:pointycastle/digests/sha1.dart' as pc_sha1;
import 'package:pointycastle/digests/sha256.dart' as pc_sha256;
import 'package:pointycastle/digests/sha3.dart' as pc_sha3;
import 'package:pointycastle/digests/sha512.dart' as pc_sha512;
import 'package:pointycastle/key_derivators/api.dart' as pc_kdf;
import 'package:pointycastle/key_derivators/pbkdf2.dart' as pc_pbkdf2;
import 'package:pointycastle/macs/hmac.dart' as pc_hmac;
import 'package:test/test.dart';

String _pointyCastle(
  pc.Digest digest,
  int blockLength,
  List<int> password,
  List<int> salt,
  int iterations,
  int keyLength,
) {
  final kdf = pc_pbkdf2.PBKDF2KeyDerivator(pc_hmac.HMac(digest, blockLength))
    ..init(pc_kdf.Pbkdf2Parameters(
      Uint8List.fromList(salt),
      iterations,
      keyLength,
    ));
  return toHex(kdf.process(Uint8List.fromList(password)));
}

void main() {
  group('PBKDF2 comparison with pointycastle', () {
    final algorithms = <String, List<dynamic>>{
      // name: [hashlib hash, pointycastle digest factory, block length]
      'MD5': [md5, () => pc_md5.MD5Digest(), 64],
      'SHA-1': [sha1, () => pc_sha1.SHA1Digest(), 64],
      'SHA-256': [sha256, () => pc_sha256.SHA256Digest(), 64],
      'SHA-512': [sha512, () => pc_sha512.SHA512Digest(), 128],
      'SHA3-256': [sha3_256, () => pc_sha3.SHA3Digest(256), 136],
    };

    algorithms.forEach((name, spec) {
      final BlockHashBase algo = spec[0];
      final pc.Digest Function() digest = spec[1];
      final int blockLength = spec[2];

      test('$name over password lengths 0..99', () {
        // Lengths cross the hash block size, so the long-key HMAC path runs.
        for (int i = 0; i < 100; ++i) {
          final password = randomBytes(i);
          final salt = randomBytes(16);
          final out1 = algo
              .pbkdf2(salt, iterations: 3, keyLength: 32)
              .convert(password)
              .hex();
          final out2 =
              _pointyCastle(digest(), blockLength, password, salt, 3, 32);
          expect(out1, equals(out2), reason: 'password length: $i');
        }
      });

      test('$name over key lengths 1..99', () {
        // Lengths past one digest exercise the multi-block counter `i`.
        final password = randomBytes(20);
        final salt = randomBytes(16);
        for (int k = 1; k < 100; ++k) {
          final out1 = algo
              .pbkdf2(salt, iterations: 2, keyLength: k)
              .convert(password)
              .hex();
          final out2 =
              _pointyCastle(digest(), blockLength, password, salt, 2, k);
          expect(out1, equals(out2), reason: 'key length: $k');
        }
      });

      test('$name over salt lengths 0..99 and iterations 1..5', () {
        final password = randomBytes(12);
        for (int s = 0; s < 100; ++s) {
          final salt = randomBytes(s);
          final c = 1 + s % 5;
          final out1 = algo
              .pbkdf2(salt, iterations: c, keyLength: 40)
              .convert(password)
              .hex();
          final out2 =
              _pointyCastle(digest(), blockLength, password, salt, c, 40);
          expect(out1, equals(out2), reason: 'salt length: $s, c: $c');
        }
      });
    });

    test('pbkdf2() is HMAC/SHA-256 with a 64-byte key by default', () {
      // A call that gives the iterations keeps the output it had when the
      // iterations had a default.
      final password = randomBytes(10);
      final salt = randomBytes(16);
      final out1 = pbkdf2(password, salt, 1000).hex();
      final out2 = _pointyCastle(
        pc_sha256.SHA256Digest(),
        64,
        password,
        salt,
        1000,
        64,
      );
      expect(out1, equals(out2));
      expect(sha256.pbkdf2(salt, iterations: 1000).hex(password), out1);
    });
  });
}
