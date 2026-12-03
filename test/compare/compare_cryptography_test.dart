// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// ignore_for_file: library_annotations

@Tags(['vm-only'])

import 'package:cryptography/cryptography.dart' as cg;
import 'package:cryptography/dart.dart' as cg;
import 'package:hashlib/codecs.dart';
import 'package:hashlib/hashlib.dart';
import 'package:hashlib/random.dart';
import 'package:test/test.dart';

// Differential tests against package:cryptography (its pure Dart classes).
void main() {
  // [cg.DartArgon2id] names its memory parameter `memorySize` in the versions
  // that still support Dart 2.19, and `memory` since.
  cg.DartArgon2id argon2id(List<int> p) {
    final named = {#parallelism: p[0], #iterations: p[2], #hashLength: p[3]};
    try {
      return Function.apply(cg.DartArgon2id.new, [], {...named, #memory: p[1]})
          as cg.DartArgon2id;
    } on NoSuchMethodError {
      return Function.apply(
              cg.DartArgon2id.new, [], {...named, #memorySize: p[1]})
          as cg.DartArgon2id;
    }
  }

  // cryptography 2.5.0, the last release for Dart 2.19, has no Argon2 and
  // its BLAKE2b is wrong from 64 bytes up; those checks need a later one.
  late final bool legacy;
  setUpAll(() async {
    try {
      await argon2id([1, 8, 1, 16])
          .deriveKey(secretKey: cg.SecretKey([1]), nonce: List.filled(8, 0));
      legacy = false;
    } on UnimplementedError {
      legacy = true;
    }
  });

  group('cryptography comparison', () {
    final hashes = <String, List<dynamic>>{
      'SHA-1': [sha1, const cg.DartSha1()],
      'SHA-224': [sha224, const cg.DartSha224()],
      'SHA-256': [sha256, const cg.DartSha256()],
      'SHA-384': [sha384, const cg.DartSha384()],
      'SHA-512': [sha512, const cg.DartSha512()],
      'BLAKE2b': [blake2b512, cg.DartBlake2b()],
      'BLAKE2s': [blake2s256, cg.DartBlake2s()],
    };
    hashes.forEach((name, pair) {
      test('$name with random inputs of length 0..299', () async {
        if (legacy && name == 'BLAKE2b') {
          markTestSkipped('needs cryptography 2.6.0 or later');
          return;
        }
        final ours = pair[0] as HashBase;
        final theirs = pair[1] as cg.HashAlgorithm;
        for (int i = 0; i < 300; ++i) {
          final data = randomBytes(i);
          final expected = (await theirs.hash(data)).bytes;
          expect(toHex(ours.convert(data).bytes), toHex(expected),
              reason: 'Message length: $i');
        }
      });
    });

    final macs = <String, List<dynamic>>{
      'HMAC-SHA1': [sha1, cg.Hmac(const cg.DartSha1())],
      'HMAC-SHA256': [sha256, cg.Hmac(const cg.DartSha256())],
      'HMAC-SHA512': [sha512, cg.Hmac(const cg.DartSha512())],
    };
    macs.forEach((name, pair) {
      test('$name with random keys and inputs', () async {
        final ours = pair[0] as BlockHashBase;
        final theirs = pair[1] as cg.Hmac;
        // key lengths around and above the block size (64 and 128 bytes)
        for (final k in [1, 20, 63, 64, 65, 127, 128, 129, 200]) {
          final key = randomBytes(k);
          for (final n in [0, 1, 55, 64, 100, 1000]) {
            final data = randomBytes(n);
            final mac = await theirs.calculateMac(data,
                secretKey: cg.SecretKey(key), nonce: const []);
            expect(
                toHex(ours.hmac.by(key).convert(data).bytes), toHex(mac.bytes),
                reason: 'Key length: $k, message length: $n');
          }
        }
      });
    });

    test('Poly1305 with random keys and inputs', () async {
      // From length 1: for an empty message cryptography does not return
      // the key's `s` half, which RFC 8439 gives as the tag.
      for (int i = 1; i <= 200; ++i) {
        final key = randomBytes(32);
        final data = randomBytes(i * 3);
        final mac = await cg.DartPoly1305()
            .calculateMac(data, secretKey: cg.SecretKey(key), nonce: const []);
        expect(toHex(poly1305auth(data, key).bytes), toHex(mac.bytes),
            reason: 'Message length: ${data.length}');
      }
    });

    test('PBKDF2-HMAC-SHA256', () async {
      for (final c in [1, 2, 10, 1000]) {
        for (final len in [8, 32, 33, 64, 100]) {
          final password = randomBytes(c % 50 + 1);
          final salt = randomBytes(16);
          final key = await cg.Pbkdf2(
            macAlgorithm: cg.Hmac(const cg.DartSha256()),
            iterations: c,
            bits: len * 8,
          ).deriveKey(secretKey: cg.SecretKey(password), nonce: salt);
          final ours = sha256.hmac
              .pbkdf2(salt, iterations: c, keyLength: len)
              .convert(password);
          expect(toHex(ours.bytes), toHex(await key.extractBytes()),
              reason: 'Iterations: $c, key length: $len');
        }
      }
    });

    test('Argon2id', () async {
      if (legacy) {
        markTestSkipped('needs cryptography 2.6.0 or later');
        return;
      }
      for (final p in [
        [1, 8, 1, 16],
        [1, 64, 2, 32],
        [2, 64, 3, 32],
        [4, 128, 2, 64],
        [1, 32, 1, 100],
      ]) {
        final password = randomBytes(10);
        final salt = randomBytes(16);
        final key = await argon2id(p)
            .deriveKey(secretKey: cg.SecretKey(password), nonce: salt);
        final ours = Argon2(
          type: Argon2Type.argon2id,
          parallelism: p[0],
          memorySizeKB: p[1],
          iterations: p[2],
          hashLength: p[3],
          salt: salt,
        ).convert(password);
        expect(toHex(ours.bytes), toHex(await key.extractBytes()),
            reason: 'Parameters: $p');
      }
    });
  });
}
