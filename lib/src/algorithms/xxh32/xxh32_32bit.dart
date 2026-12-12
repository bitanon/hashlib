// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:hashlib/src/core/block_hash.dart';

const int _mask16 = 0xFFFF;
const int _mask32 = 0xFFFFFFFF;

/// This implementation is derived from
/// https://github.com/easyaspi314/xxhash-clean/blob/master/xxhash32-ref.c
final class XXHash32Sink extends BlockHashSink {
  /// The seed of this hash.
  final int seed;

  @override
  final int hashLength = 4;

  /// The first 32-bit xxHash prime.
  static const int prime32_1 = 0x9E3779B1;

  /// The second 32-bit xxHash prime.
  static const int prime32_2 = 0x85EBCA77;

  /// The third 32-bit xxHash prime.
  static const int prime32_3 = 0xC2B2AE3D;

  /// The fourth 32-bit xxHash prime.
  static const int prime32_4 = 0x27D4EB2F;

  /// The fifth 32-bit xxHash prime.
  static const int prime32_5 = 0x165667B1;

  int _acc1 = 0;
  int _acc2 = 0;
  int _acc3 = 0;
  int _acc4 = 0;

  /// Creates a sink with the given [seed].
  XXHash32Sink(this.seed) : super(16) {
    reset();
  }

  @override
  void reset() {
    _acc1 = (seed & _mask32) + prime32_1 + prime32_2;
    _acc2 = (seed & _mask32) + prime32_2;
    _acc3 = (seed & _mask32) + 0;
    _acc4 = (seed & _mask32) - prime32_1;
    super.reset();
  }

  @override
  void dispose() {
    _acc1 = _acc2 = _acc3 = _acc4 = 0;
    super.dispose();
  }

  @override
  void $process(List<int> chunk, int start, int end) {
    messageLength += end - start;
    for (; start < end; start++, pos++) {
      if (pos == blockLength) {
        $update();
        pos = 0;
      }
      buffer[pos] = chunk[start];
    }
    if (pos == blockLength) {
      $update();
      pos = 0;
    }
  }

  /// Returns ([a] * [b]) within 32-bit Galois field
  static int cross32(int a, int b) {
    int ah = (a >>> 16) & _mask16;
    int al = a & _mask16;
    int bh = (b >>> 16) & _mask16;
    int bl = b & _mask16;
    a = (ah * bl + al * bh) & _mask32;
    b = (al * bl) & _mask32;
    return ((a << 16) + b) & _mask32;
  }

  /// Rotates 32-bit number [x] by [n] bits
  static int rotl32(int x, int n) =>
      ((x << n) & _mask32) | ((x & _mask32) >>> (32 - n));

  @override
  void $update([List<int>? block, int offset = 0, bool last = false]) {
    _acc1 += cross32(sbuffer[0], prime32_2);
    _acc1 = rotl32(_acc1, 13);
    _acc1 = cross32(_acc1, prime32_1);

    _acc2 += cross32(sbuffer[1], prime32_2);
    _acc2 = rotl32(_acc2, 13);
    _acc2 = cross32(_acc2, prime32_1);

    _acc3 += cross32(sbuffer[2], prime32_2);
    _acc3 = rotl32(_acc3, 13);
    _acc3 = cross32(_acc3, prime32_1);

    _acc4 += cross32(sbuffer[3], prime32_2);
    _acc4 = rotl32(_acc4, 13);
    _acc4 = cross32(_acc4, prime32_1);
  }

  @override
  Uint8List $finalize() {
    int i, t;
    int hash;

    if (messageLength < 16) {
      hash = (seed & _mask32) + prime32_5;
    } else {
      hash = rotl32(_acc1, 1);
      hash += rotl32(_acc2, 7);
      hash += rotl32(_acc3, 12);
      hash += rotl32(_acc4, 18);
    }

    hash += messageLength & _mask32;

    // process the remaining data
    for (i = t = 0; t + 4 <= pos; ++i, t += 4) {
      hash += cross32(sbuffer[i], prime32_3);
      hash = rotl32(hash, 17);
      hash = cross32(hash, prime32_4);
    }
    for (; t < pos; t++) {
      hash += cross32(buffer[t], prime32_5);
      hash = rotl32(hash, 11);
      hash = cross32(hash, prime32_1);
    }

    // avalanche
    hash &= _mask32;
    hash ^= hash >>> 15;
    hash = cross32(hash, prime32_2);
    hash ^= hash >>> 13;
    hash = cross32(hash, prime32_3);
    hash ^= hash >>> 16;

    return Uint8List.fromList([
      hash >>> 24,
      hash >>> 16,
      hash >>> 8,
      hash,
    ]);
  }
}
