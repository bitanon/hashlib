// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// ignore_for_file: library_annotations

@Tags(['vm-only'])

import 'dart:typed_data';

import 'package:hashlib/codecs.dart';
import 'package:hashlib/hashlib.dart';
import 'package:hashlib/random.dart';
import 'package:pointycastle/digests/sha1.dart' as pc;
import 'package:pointycastle/digests/sha256.dart' as pc;
import 'package:pointycastle/digests/sha384.dart' as pc;
import 'package:pointycastle/digests/sha512.dart' as pc;
import 'package:pointycastle/export.dart' as pc show Digest, HkdfParameters;
import 'package:pointycastle/key_derivators/hkdf.dart' as pc;
import 'package:test/test.dart';

Uint8List _pointycastle(
  pc.Digest digest,
  List<int> ikm,
  List<int> salt,
  List<int> info,
  int length,
) {
  final kdf = pc.HKDFKeyDerivator(digest)
    ..init(pc.HkdfParameters(
      Uint8List.fromList(ikm),
      length,
      Uint8List.fromList(salt),
      Uint8List.fromList(info),
    ));
  return kdf.process(Uint8List(0));
}

void main() {
  group('HKDF comparison with pointycastle', () {
    final cases = <BlockHashBase, pc.Digest Function()>{
      sha1: () => pc.SHA1Digest(),
      sha256: () => pc.SHA256Digest(),
      sha384: () => pc.SHA384Digest(),
      sha512: () => pc.SHA512Digest(),
    };
    cases.forEach((algo, digest) {
      test(algo.name, () {
        for (int i = 0; i < 100; ++i) {
          final ikm = randomBytes(i);
          final salt = randomBytes((i * 7) % 150);
          final info = randomBytes((i * 3) % 90);
          final length = 1 + (i * 37) % 600;
          expect(
            toHex(algo
                .hkdf(salt: salt, info: info, keyLength: length)
                .convert(ikm)
                .bytes),
            toHex(_pointycastle(digest(), ikm, salt, info, length)),
            reason: 'ikm: ${ikm.length}, salt: ${salt.length}, '
                'info: ${info.length}, length: $length',
          );
        }
      });
    });
  });
}
