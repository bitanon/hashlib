// Copyright (c) 2025, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:math' show Random;

// Dart 3.0's `dart:js_interop` has no `@staticInterop`. Both it and
// `dart:js_interop_unsafe` arrived in 3.1, so the latter picks the typed file.
import 'generator_js_legacy.dart'
    if (dart.library.js_interop_unsafe) 'generator_js_interop.dart';

const int _pow26 = 0x4000000;
const int _pow27 = 0x8000000;
const int _pow32 = 0x100000000;
const int _pow53 = 0x20000000000000;

/// For Node.js environment + dart2js compiler
final class NodeRandom extends CryptoRandom implements Random {
  @override
  int nextInt(final int max) {
    if (max < 1 || max > _pow32) {
      throw RangeError.range(max, 1, _pow32, 'max', 'max must be <= (1 << 32)');
    }
    return cryptoRandomInt(max);
  }

  @override
  double nextDouble() {
    // Multiply, not shift: dart2js shifts are 32-bit, so `1 << 53` is 0.
    final int first26Bits = nextInt(_pow26);
    final int next27Bits = nextInt(_pow27);
    final int random53Bits = first26Bits * _pow27 + next27Bits;
    return random53Bits / _pow53;
  }

  @override
  bool nextBool() => nextInt(2) == 1;
}

/// Returns a secure random generator in JS runtime
Random secureRandom() => NodeRandom();

/// Generates a random seed
int $generateSeed() => secureRandom().nextInt(_pow32);
