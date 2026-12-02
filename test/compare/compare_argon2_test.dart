// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// ignore_for_file: library_annotations

@Tags(['vm-only'])

import 'dart:typed_data';

import 'package:argon2/argon2.dart' as ref;
import 'package:hashlib/codecs.dart';
import 'package:hashlib/hashlib.dart';
import 'package:hashlib/random.dart';
import 'package:pointycastle/key_derivators/api.dart' as pc_kdf;
import 'package:pointycastle/key_derivators/argon2.dart' as pc_argon2;
import 'package:test/test.dart';

const _types = {
  Argon2Type.argon2d: 0,
  Argon2Type.argon2i: 1,
  Argon2Type.argon2id: 2,
};

const _versions = {
  Argon2Version.v10: 0x10,
  Argon2Version.v13: 0x13,
};

class _Case {
  final Argon2Type type;
  final Argon2Version version;
  final int t, m, p, length;
  final List<int> password, salt;
  final List<int>? key, ad;

  _Case({
    required this.type,
    required this.version,
    required this.t,
    required this.m,
    required this.p,
    required this.length,
    required this.password,
    required this.salt,
    this.key,
    this.ad,
  });

  @override
  String toString() => '${type.name} v=${version.value} t=$t m=$m p=$p '
      'out=$length pw=${password.length} salt=${salt.length} '
      'key=${key?.length} ad=${ad?.length}';

  String hashlib() => Argon2(
        type: type,
        version: version,
        iterations: t,
        memorySizeKB: m,
        parallelism: p,
        hashLength: length,
        salt: salt,
        key: key,
        personalization: ad,
      ).convert(password).hex();

  String pointyCastle() {
    final kdf = pc_argon2.Argon2BytesGenerator()
      ..init(pc_kdf.Argon2Parameters(
        _types[type]!,
        Uint8List.fromList(salt),
        desiredKeyLength: length,
        secret: key == null ? null : Uint8List.fromList(key!),
        additional: ad == null ? null : Uint8List.fromList(ad!),
        iterations: t,
        memory: m,
        lanes: p,
        version: _versions[version]!,
      ));
    return toHex(kdf.process(Uint8List.fromList(password)));
  }

  String argon2Package() {
    final kdf = ref.Argon2BytesGenerator()
      ..init(ref.Argon2Parameters(
        _types[type]!,
        Uint8List.fromList(salt),
        secret: key == null ? null : Uint8List.fromList(key!),
        additional: ad == null ? null : Uint8List.fromList(ad!),
        iterations: t,
        memory: m,
        lanes: p,
        version: _versions[version]!,
      ));
    final out = Uint8List(length);
    kdf.generateBytes(Uint8List.fromList(password), out);
    return toHex(out);
  }
}

List<_Case> _cases() {
  final cases = <_Case>[];
  for (final type in Argon2Type.values) {
    for (final version in Argon2Version.values) {
      // Parameter grid: lanes, odd memory (rounded down to 4 * p blocks),
      // several passes, and output lengths below, at and above 64 bytes
      // (the H' variable-length hash switches strategy at 64).
      for (final p in [1, 2, 3]) {
        for (final m in [8 * p, 8 * p + 5, 64]) {
          for (final t in [1, 2, 3]) {
            final length = [4, 32, 64, 65, 100][(p + m + t) % 5];
            cases.add(_Case(
              type: type,
              version: version,
              t: t,
              m: m,
              p: p,
              length: length,
              password: randomBytes((m + t) % 40),
              salt: randomBytes(8 + (m * t) % 24),
            ));
          }
        }
      }
      // Secret key and associated data.
      cases.add(_Case(
        type: type,
        version: version,
        t: 2,
        m: 32,
        p: 2,
        length: 32,
        password: randomBytes(16),
        salt: randomBytes(16),
        key: randomBytes(32),
        ad: randomBytes(12),
      ));
    }
  }
  return cases;
}

void main() {
  group('Argon2 comparison', () {
    test('with pointycastle', () {
      for (final c in _cases()) {
        expect(c.hashlib(), equals(c.pointyCastle()), reason: '$c');
      }
    });

    test('with argon2 package', () {
      for (final c in _cases()) {
        expect(c.hashlib(), equals(c.argon2Package()), reason: '$c');
      }
    });

    test('argon2i/d/id top-level functions with Argon2Security.test', () {
      const s = Argon2Security.test;
      final password = randomBytes(16);
      final salt = randomBytes(16);
      final results = {
        Argon2Type.argon2d: argon2d(password, salt, security: s).hex(),
        Argon2Type.argon2i: argon2i(password, salt, security: s).hex(),
        Argon2Type.argon2id: argon2id(password, salt, security: s).hex(),
      };
      results.forEach((type, out1) {
        final c = _Case(
          type: type,
          version: Argon2Version.v13,
          t: s.t,
          m: s.m,
          p: s.p,
          length: 32,
          password: password,
          salt: salt,
        );
        expect(out1, equals(c.pointyCastle()), reason: '$c');
      });
    });
  });
}
