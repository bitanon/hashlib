// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:hashlib/src/core/block_hash.dart';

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
    final buffer = this.buffer;
    final n = blockLength;
    int p = pos, k;
    messageLength += end - start;
    while (start < end) {
      k = p + end - start;
      if (k > n) k = n;
      if (chunk is Uint8List) {
        // a memmove between typed lists
        buffer.setRange(p, k, chunk, start);
        start += k - p;
        p = k;
      } else {
        for (; p < k; p++, start++) {
          buffer[p] = chunk[start];
        }
      }
      if (p == n) {
        $update();
        p = 0;
      }
    }
    pos = p;
  }

  @override
  void $update([List<int>? block, int offset = 0, bool last = false]) {
    _acc1 = (_acc1 + sbuffer[0] * prime32_2) & _mask32;
    _acc1 = (_acc1 << 13) | (_acc1 >>> 19);
    _acc1 = (_acc1 * prime32_1) & _mask32;

    _acc2 = (_acc2 + sbuffer[1] * prime32_2) & _mask32;
    _acc2 = (_acc2 << 13) | (_acc2 >>> 19);
    _acc2 = (_acc2 * prime32_1) & _mask32;

    _acc3 = (_acc3 + sbuffer[2] * prime32_2) & _mask32;
    _acc3 = (_acc3 << 13) | (_acc3 >>> 19);
    _acc3 = (_acc3 * prime32_1) & _mask32;

    _acc4 = (_acc4 + sbuffer[3] * prime32_2) & _mask32;
    _acc4 = (_acc4 << 13) | (_acc4 >>> 19);
    _acc4 = (_acc4 * prime32_1) & _mask32;
  }

  @override
  Uint8List $finalize() {
    int i, t;
    int hash;

    if (messageLength < 16) {
      hash = (seed & _mask32) + prime32_5;
    } else {
      hash = (_acc1 << 1) | (_acc1 >>> 31);
      hash += (_acc2 << 7) | (_acc2 >>> 25);
      hash += (_acc3 << 12) | (_acc3 >>> 20);
      hash += (_acc4 << 18) | (_acc4 >>> 14);
    }

    hash = (hash + messageLength) & _mask32;

    // process the remaining data
    for (i = t = 0; t + 4 <= pos; ++i, t += 4) {
      hash = (hash + sbuffer[i] * prime32_3) & _mask32;
      hash = (hash << 17) | (hash >>> 15);
      hash = (hash * prime32_4) & _mask32;
    }
    for (; t < pos; t++) {
      hash = (hash + buffer[t] * prime32_5) & _mask32;
      hash = (hash << 11) | (hash >>> 21);
      hash = (hash * prime32_1) & _mask32;
    }

    // avalanche
    hash ^= hash >>> 15;
    hash = (hash * prime32_2) & _mask32;
    hash ^= hash >>> 13;
    hash = (hash * prime32_3) & _mask32;
    hash ^= hash >>> 16;

    final out = Uint8List(4);
    out[0] = hash >>> 24;
    out[1] = hash >>> 16;
    out[2] = hash >>> 8;
    out[3] = hash;
    return out;
  }
}
