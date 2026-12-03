// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:hashlib/src/core/hash_base.dart';

const int _adler32Mod = 65521;

// The most bytes whose sums stay below 2^32 before the modulo, from zlib:
// 255 n (n + 1) / 2 + (n + 1) (65521 - 1) <= 2^32 - 1.
const int _nmax = 5552;

/// This implementation is derived from the [ ZLIB Compressed Data Format
/// Specification version 3.3 ][rfc]
///
/// [rfc]: https://www.ietf.org/rfc/rfc1950.html
class Adler32Hash extends HashDigestSink {
  int a = 1, b = 0;

  Adler32Hash();

  @override
  final int hashLength = 4;

  @override
  void reset() {
    a = 1;
    b = 0;
    super.reset();
  }

  @override
  void $process(List<int> chunk, int start, int end) {
    int n, x = a, y = b;
    while (start < end) {
      n = end - start;
      if (n > _nmax) n = _nmax;
      for (n += start; start < n; start++) {
        x += chunk[start] & 0xFF;
        y += x;
      }
      x %= _adler32Mod;
      y %= _adler32Mod;
    }
    a = x;
    b = y;
  }

  @override
  Uint8List $finalize() {
    return Uint8List.fromList([
      b >>> 8,
      b,
      a >>> 8,
      a,
    ]);
  }
}
