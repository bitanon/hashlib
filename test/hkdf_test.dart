// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:hashlib/codecs.dart';
import 'package:hashlib/hashlib.dart';
import 'package:test/test.dart';

import 'utils.dart';

import 'fixtures/hkdf_vectors.dart';

// Vectors: RFC 5869 Appendix A and Project Wycheproof. Sources and file
// hashes are listed in test/fixtures/hkdf_vectors.dart.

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
  group('HKDF known answers', () {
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
      final v = hkdfRfc5869Vectors[4];
      expect(v.$1, 'SHA-256');
      final okm = hkdf(
        fromHex(v.$2),
        salt: fromHex(v.$3),
        info: fromHex(v.$4),
        keyLength: v.$5,
      );
      expect(okm.hex(), v.$7);
      expect(hkdf([1, 2, 3]).bytes.length, 32);
    });
  });

  group('HKDF RFC 5869 Appendix A', () {
    for (int i = 0; i < hkdfRfc5869Vectors.length; i++) {
      final v = hkdfRfc5869Vectors[i];
      final algo = _hashOf(v.$1);
      final ikm = fromHex(v.$2);
      final salt = fromHex(v.$3);
      final info = fromHex(v.$4);
      final length = v.$5;
      final kdf = algo.hkdf(salt: salt, info: info, keyLength: length);
      test('case ${i + 1} (${v.$1}) PRK', () {
        expect(kdf.extract(ikm).hex(), v.$6);
      });
      test('case ${i + 1} (${v.$1}) OKM', () {
        expect(kdf.convert(ikm).hex(), v.$7);
      });
      test('case ${i + 1} (${v.$1}) expand from PRK', () {
        expect(kdf.expand(fromHex(v.$6)).hex(), v.$7);
      });
    }
  });

  group('HKDF Wycheproof', () {
    for (final v in hkdfWycheproofVectors) {
      final algo = _hashOf(v.$1);
      final ikm = fromHex(v.$3);
      final salt = fromHex(v.$4);
      final info = fromHex(v.$5);
      final size = v.$6;
      final valid = v.$8;
      test('${v.$1} tcId ${v.$2}', () {
        if (valid) {
          final kdf = algo.hkdf(salt: salt, info: info, keyLength: size);
          expect(kdf.convert(ikm).hex(), v.$7);
        } else {
          expect(
            () => algo.hkdf(salt: salt, info: info, keyLength: size),
            throwsWith<ArgumentError>('Invalid argument (keyLength): '
                'must be between 1 and ${255 * algo.createSink().hashLength}: $size'),
          );
        }
      });
    }
  });

  group('HKDF rejection', () {
    test('keyLength bounds', () {
      for (final algo in [sha1, sha256, sha384, sha512]) {
        final max = 255 * algo.createSink().hashLength;
        expect(algo.hkdf(keyLength: 1).convert([1]).bytes.length, 1);
        expect(algo.hkdf(keyLength: max).convert([1]).bytes.length, max);
        for (final bad in [0, -1, max + 1]) {
          expect(
              () => algo.hkdf(keyLength: bad),
              throwsWith<ArgumentError>(
                  'Invalid argument (keyLength): must be between 1 and $max: $bad'),
              reason: '${algo.name} keyLength: $bad');
        }
      }
    });

    // Poly1305 is a one-time MAC: HKDF signs many blocks under one key.
    test('Poly1305 is refused as the MAC', () {
      final refused = throwsWith<ArgumentError>(
          'Invalid argument(s): Poly1305 is a one-time MAC; use HMAC instead');
      expect(() => HKDF(poly1305), refused);
      expect(() => poly1305.hkdf(keyLength: 16), refused);
    });
  });
}
