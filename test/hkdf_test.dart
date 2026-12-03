// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:hashlib/codecs.dart';
import 'package:hashlib/hashlib.dart';
import 'package:test/test.dart';

import 'fixures/hkdf_vectors.dart';

// Vectors: RFC 5869 Appendix A and Project Wycheproof. Sources and file
// hashes are listed in test/fixures/hkdf_vectors.dart.

BlockHashBase _hashOf(String name) {
  switch (name) {
    case 'SHA-1':
      return sha1;
    case 'SHA-256':
      return sha256;
    case 'SHA-384':
      return sha384;
    case 'SHA-512':
      return sha512;
  }
  throw ArgumentError.value(name, 'name');
}

void main() {
  group('HKDF', () {
    group('RFC 5869 Appendix A', () {
      for (int i = 0; i < rfc5869Vectors.length; i++) {
        final v = rfc5869Vectors[i];
        final algo = _hashOf(v[0] as String);
        final ikm = fromHex(v[1] as String);
        final salt = fromHex(v[2] as String);
        final info = fromHex(v[3] as String);
        final length = v[4] as int;
        final kdf = algo.hkdf(salt: salt, info: info, keyLength: length);
        test('case ${i + 1} (${v[0]}) PRK', () {
          expect(kdf.extract(ikm).hex(), v[5]);
        });
        test('case ${i + 1} (${v[0]}) OKM', () {
          expect(kdf.convert(ikm).hex(), v[6]);
        });
        test('case ${i + 1} (${v[0]}) expand from PRK', () {
          expect(kdf.expand(fromHex(v[5] as String)).hex(), v[6]);
        });
      }
    });

    group('Wycheproof', () {
      for (final v in wycheproofVectors) {
        final algo = _hashOf(v[0] as String);
        final ikm = fromHex(v[2] as String);
        final salt = fromHex(v[3] as String);
        final info = fromHex(v[4] as String);
        final size = v[5] as int;
        final valid = v[7] as bool;
        test('${v[0]} tcId ${v[1]}', () {
          if (valid) {
            final kdf = algo.hkdf(salt: salt, info: info, keyLength: size);
            expect(kdf.convert(ikm).hex(), v[6]);
          } else {
            expect(
              () => algo.hkdf(salt: salt, info: info, keyLength: size),
              throwsArgumentError,
            );
          }
        });
      }
    });

    test('a missing salt equals hashLength zero bytes', () {
      final ikm = List<int>.generate(22, (i) => 0x0b);
      for (final algo in [sha1, sha256, sha384, sha512]) {
        final zeros = List<int>.filled(algo.createSink().hashLength, 0);
        expect(
          algo.hkdf(keyLength: 80).convert(ikm).hex(),
          algo.hkdf(salt: zeros, keyLength: 80).convert(ikm).hex(),
          reason: algo.name,
        );
      }
    });

    test('defaults: empty info and hashLength output', () {
      final ikm = [1, 2, 3];
      final kdf = sha384.hkdf();
      expect(kdf.derivedKeyLength, 48);
      expect(kdf.hashLength, 48);
      expect(kdf.info, isEmpty);
      expect(kdf.salt, isNull);
      expect(kdf.convert(ikm).hex(), sha384.hkdf(info: []).convert(ikm).hex());
    });

    test('keyLength bounds', () {
      for (final algo in [sha1, sha256, sha384, sha512]) {
        final max = 255 * algo.createSink().hashLength;
        expect(algo.hkdf(keyLength: 1).convert([1]).bytes.length, 1);
        expect(algo.hkdf(keyLength: max).convert([1]).bytes.length, max);
        for (final bad in [0, -1, max + 1]) {
          expect(() => algo.hkdf(keyLength: bad), throwsArgumentError,
              reason: '${algo.name} keyLength: $bad');
        }
      }
    });

    test('MAC extension, name, verify and string', () {
      final kdf = sha256.hmac.hkdf(salt: [1], info: [2], keyLength: 40);
      expect(kdf.name, 'SHA-256/HMAC/HKDF');
      expect(
        kdf.convert('key'.codeUnits).hex(),
        sha256.hkdf(salt: [1], info: [2], keyLength: 40).string('key').hex(),
      );
      final okm = kdf.convert([9, 9]).bytes;
      expect(kdf.verify(okm, [9, 9]), isTrue);
      expect(kdf.verify(okm, [9, 8]), isFalse);
    });

    test('top-level hkdf uses HMAC-SHA256', () {
      final v = rfc5869Vectors[4];
      expect(v[0], 'SHA-256');
      final okm = hkdf(
        fromHex(v[1] as String),
        salt: fromHex(v[2] as String),
        info: fromHex(v[3] as String),
        keyLength: v[4] as int,
      );
      expect(okm.hex(), v[6]);
      expect(hkdf([1, 2, 3]).bytes.length, 32);
    });
  });
}
