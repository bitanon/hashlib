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
final class Adler32Hash extends HashDigestSink {
  /// The two running sums: [a] of the bytes, [b] of the [a] values.
  int a = 1, b = 0;

  /// Creates an Adler-32 sink in its initial state.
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
  void dispose() {
    a = b = 0;
    super.dispose();
  }

  @override
  void $process(List<int> chunk, int start, int end) {
    // [_update] reads [chunk] without bounds checks
    RangeError.checkValidRange(start, end, chunk.length);
    final v = _update(a, b, chunk, start, end);
    a = v & 0xFFFF;
    b = v >>> 16;
  }

  @override
  Uint8List $finalize() {
    final out = Uint8List(4);
    out[0] = b >>> 8;
    out[1] = b;
    out[2] = a >>> 8;
    out[3] = a;
    return out;
  }
}

/// Gets the Adler-32 of [input], the value `number()` reads from its digest,
/// without creating a sink or a digest.
///
/// Parameters:
/// - [input] is the message
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
int adler32Code(List<int> input) => _update(1, 0, input, 0, input.length);

/// The sums ([x], [y]) after taking in `chunk[start..end)`, packed as
/// `y * 65536 + x`: the Adler-32 value, as both stay below 65521.
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
@pragma('vm:unsafe:no-bounds-checks')
int _update(int x, int y, List<int> chunk, int start, int end) {
  // In range: callers pass 0 <= [start] <= [end] <= [chunk].length, and
  // every read is below [n], which is at most [end].
  int n;
  if (chunk is Uint8List) {
    // bytes need no mask; eight per step
    while (start < end) {
      n = end - start;
      if (n > _nmax) n = _nmax;
      n += start;
      for (; start + 8 <= n; start += 8) {
        x += chunk[start];
        y += x;
        x += chunk[start + 1];
        y += x;
        x += chunk[start + 2];
        y += x;
        x += chunk[start + 3];
        y += x;
        x += chunk[start + 4];
        y += x;
        x += chunk[start + 5];
        y += x;
        x += chunk[start + 6];
        y += x;
        x += chunk[start + 7];
        y += x;
      }
      for (; start < n; start++) {
        x += chunk[start];
        y += x;
      }
      x %= _adler32Mod;
      y %= _adler32Mod;
    }
  } else {
    // eight per step, masked to bytes
    while (start < end) {
      n = end - start;
      if (n > _nmax) n = _nmax;
      n += start;
      for (; start + 8 <= n; start += 8) {
        x += chunk[start] & 0xFF;
        y += x;
        x += chunk[start + 1] & 0xFF;
        y += x;
        x += chunk[start + 2] & 0xFF;
        y += x;
        x += chunk[start + 3] & 0xFF;
        y += x;
        x += chunk[start + 4] & 0xFF;
        y += x;
        x += chunk[start + 5] & 0xFF;
        y += x;
        x += chunk[start + 6] & 0xFF;
        y += x;
        x += chunk[start + 7] & 0xFF;
        y += x;
      }
      for (; start < n; start++) {
        x += chunk[start] & 0xFF;
        y += x;
      }
      x %= _adler32Mod;
      y %= _adler32Mod;
    }
  }
  return y * 65536 + x;
}
