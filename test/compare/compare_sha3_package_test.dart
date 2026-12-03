// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// ignore_for_file: library_annotations

@Tags(['vm-only'])

import 'package:hashlib/codecs.dart';
import 'package:hashlib/hashlib.dart';
import 'package:hashlib/random.dart';
import 'package:sha3/sha3.dart' as sha3pkg;
import 'package:test/test.dart';

// Differential tests of SHA3, Keccak and SHAKE against package:sha3.
void main() {
  group('sha3 package comparison', () {
    List<int> theirs(int bits, List<int> padding, int out, List<int> data) =>
        sha3pkg.SHA3(bits, padding, out).update(data).digest();

    final fixed = <String, List<dynamic>>{
      'SHA3-224': [sha3_224, 224, sha3pkg.SHA3_PADDING],
      'SHA3-256': [sha3_256, 256, sha3pkg.SHA3_PADDING],
      'SHA3-384': [sha3_384, 384, sha3pkg.SHA3_PADDING],
      'SHA3-512': [sha3_512, 512, sha3pkg.SHA3_PADDING],
      'Keccak-224': [keccak224, 224, sha3pkg.KECCAK_PADDING],
      'Keccak-256': [keccak256, 256, sha3pkg.KECCAK_PADDING],
      'Keccak-384': [keccak384, 384, sha3pkg.KECCAK_PADDING],
      'Keccak-512': [keccak512, 512, sha3pkg.KECCAK_PADDING],
    };
    fixed.forEach((name, p) {
      test('$name with random inputs of length 0..299', () {
        final algo = p[0] as HashBase;
        final bits = p[1] as int;
        final padding = p[2] as List<int>;
        for (int i = 0; i < 300; ++i) {
          final data = randomBytes(i);
          expect(toHex(algo.convert(data).bytes),
              toHex(theirs(bits, padding, bits, data)),
              reason: 'Message length: $i');
        }
      });
    });

    test('SHAKE-128 and SHAKE-256 with several output lengths', () {
      for (final out in [128, 256, 512, 1344, 2048]) {
        for (int i = 0; i < 200; i += 7) {
          final data = randomBytes(i);
          expect(toHex(Shake128(out >>> 3).convert(data).bytes),
              toHex(theirs(128, sha3pkg.SHAKE_PADDING, out, data)),
              reason: 'SHAKE-128, output bits: $out, message length: $i');
          expect(toHex(Shake256(out >>> 3).convert(data).bytes),
              toHex(theirs(256, sha3pkg.SHAKE_PADDING, out, data)),
              reason: 'SHAKE-256, output bits: $out, message length: $i');
        }
      }
    });
  });
}
