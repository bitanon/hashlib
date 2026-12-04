// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// ignore: library_annotations
@Tags(['vm-only'])

import 'dart:math';

import 'package:hashlib/src/algorithms/argon2/argon2_32bit.dart' as web;
import 'package:hashlib/src/algorithms/argon2/argon2_64bit.dart' as native;
import 'package:hashlib/src/algorithms/argon2/common.dart';
import 'package:test/test.dart';

// The 32-bit Argon2 implementation (`argon2_32bit.dart`) is what the web
// runs. It only uses 32-bit operations, so it also runs on the VM, where it
// can be compared directly against the 64-bit implementation.

List<int> _bytes(Random random, int n) =>
    List<int>.generate(n, (_) => random.nextInt(256));

void main() {
  final random = Random(42);

  group('32-bit Argon2 matches the 64-bit implementation', () {
    for (final type in Argon2Type.values) {
      for (final version in Argon2Version.values) {
        test('${type.name} v${version.value.toRadixString(16)}', () {
          for (int i = 0; i < 12; i++) {
            final lanes = random.nextInt(4) + 1;
            final ctx = Argon2Context(
              type: type,
              version: version,
              iterations: random.nextInt(3) + 1,
              parallelism: lanes,
              memorySizeKB: 8 * lanes + random.nextInt(64),
              salt: _bytes(random, random.nextInt(24) + 8),
              key: random.nextBool() ? _bytes(random, 16) : null,
              personalization: random.nextBool() ? _bytes(random, 12) : null,
              // past 64 bytes the tag uses the variable-length hash H'
              hashLength: [4, 16, 32, 64, 65, 100][random.nextInt(6)],
            );
            final password = _bytes(random, random.nextInt(64));
            expect(
              web.Argon2Internal(ctx).convert(password),
              native.Argon2Internal(ctx).convert(password),
              reason: 'lanes: $lanes, memory: ${ctx.memorySizeKB}, '
                  'passes: ${ctx.passes}, tag: ${ctx.hashLength}',
            );
          }
        });
      }
    }
  });
}
