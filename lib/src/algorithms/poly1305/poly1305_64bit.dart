// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:hashlib/src/core/block_hash.dart';
import 'package:hashlib/src/core/mac_base.dart';

const int _mask32 = 0xFFFFFFFF;
const int _mask26 = 0x03FFFFFF;

/// This implementation is derived from the [The Poly1305 Algorithms][pdf]
/// described in the [ChaCha20 and Poly1305 for IETF Protocols][rfc] document.
///
/// The Reference implementation used for optimization:
/// https://github.com/floodyberry/poly1305-opt
///
/// [rfc]: https://www.ietf.org/rfc/rfc8439.html
/// [pdf]: https://cr.yp.to/mac/poly1305-20050329.pdf
///
/// {@category Message authentication}
final class Poly1305Sink extends BlockHashSink implements MACSinkBase {
  // secret key: r
  int _r0 = 0;
  int _r1 = 0;
  int _r2 = 0;
  int _r3 = 0;
  int _r4 = 0;
  // authentication key: s
  int _s0 = 0;
  int _s1 = 0;
  int _s2 = 0;
  int _s3 = 0;
  // accumulator: a
  int _h0 = 0;
  int _h1 = 0;
  int _h2 = 0;
  int _h3 = 0;
  int _h4 = 0;
  // g = 5 * r
  int _g1 = 0;
  int _g2 = 0;
  int _g3 = 0;
  int _g4 = 0;

  /// The 16 message bytes of the buffer as two little-endian words.
  late final Uint64List _words = Uint64List.view(buffer.buffer, 0, 2);

  @override
  final int hashLength = 16;

  @override
  final int derivedKeyLength = 16;

  /// Creates a new instance to process 16-bytes blocks with 17-bytes buffer
  ///
  /// Parameters:
  /// - [key] : The key-pair (`r`, `s`) - 32 bytes.
  Poly1305Sink(Uint8List key) : super(16, bufferLength: 17) {
    if (key.length != 32) {
      throw ArgumentError('The key length must be 32 bytes');
    }

    // r = key[15..0]
    _r0 = key[0] | (key[1] << 8) | (key[2] << 16) | (key[3] << 24);
    _r1 = (key[3] >>> 2) | (key[4] << 6) | (key[5] << 14) | (key[6] << 22);
    _r2 = (key[6] >>> 4) | (key[7] << 4) | (key[8] << 12) | (key[9] << 20);
    _r3 = (key[9] >>> 6) | (key[10] << 2) | (key[11] << 10) | (key[12] << 18);
    _r4 = key[13] | (key[14] << 8) | (key[15] << 16);

    // clamp(r): r &= 0x0ffffffc0ffffffc0ffffffc0fffffff
    _r0 &= 0x03ffffff;
    _r1 &= 0x03ffff03;
    _r2 &= 0x03ffc0ff;
    _r3 &= 0x03f03fff;
    _r4 &= 0x000fffff;

    _g1 = 5 * _r1;
    _g2 = 5 * _r2;
    _g3 = 5 * _r3;
    _g4 = 5 * _r4;

    // s = key[31..16]
    _s0 = key[16] | (key[17] << 8) | (key[18] << 16) | (key[19] << 24);
    _s1 = key[20] | (key[21] << 8) | (key[22] << 16) | (key[23] << 24);
    _s2 = key[24] | (key[25] << 8) | (key[26] << 16) | (key[27] << 24);
    _s3 = key[28] | (key[29] << 8) | (key[30] << 16) | (key[31] << 24);
  }

  @override
  void reset() {
    _h0 = 0;
    _h1 = 0;
    _h2 = 0;
    _h3 = 0;
    _h4 = 0;
    super.reset();
  }

  @override
  void dispose() {
    _r0 = _r1 = _r2 = _r3 = _r4 = 0;
    _s0 = _s1 = _s2 = _s3 = 0;
    _h0 = _h1 = _h2 = _h3 = _h4 = 0;
    _g1 = _g2 = _g3 = _g4 = 0;
    super.dispose();
  }

  @override
  void $process(List<int> chunk, int start, int end) {
    final buffer = this.buffer;
    final n = blockLength;
    int p = pos, k;
    buffer[16] = 1;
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
    int d0, d1, d2, d3, d4;
    final lo = _words[0], hi = _words[1];

    // a += n, in 26-bit limbs; buffer[16] is the bit above the 16 bytes
    _h0 += lo & 0x3FFFFFF;
    _h1 += (lo >>> 26) & 0x3FFFFFF;
    _h2 += ((lo >>> 52) | (hi << 12)) & 0x3FFFFFF;
    _h3 += (hi >>> 14) & 0x3FFFFFF;
    _h4 += (hi >>> 40) | ((buffer[16] & 0x03) << 24);

    // a *= r
    d0 = _h0 * _r0 + _h1 * _g4 + _h2 * _g3 + _h3 * _g2 + _h4 * _g1;
    d1 = _h0 * _r1 + _h1 * _r0 + _h2 * _g4 + _h3 * _g3 + _h4 * _g2;
    d2 = _h0 * _r2 + _h1 * _r1 + _h2 * _r0 + _h3 * _g4 + _h4 * _g3;
    d3 = _h0 * _r3 + _h1 * _r2 + _h2 * _r1 + _h3 * _r0 + _h4 * _g4;
    d4 = _h0 * _r4 + _h1 * _r3 + _h2 * _r2 + _h3 * _r1 + _h4 * _r0;

    // a %= 2^130 - 5;
    d1 += d0 >>> 26;
    d2 += d1 >>> 26;
    d3 += d2 >>> 26;
    d4 += d3 >>> 26;
    _h0 = d0 & _mask26;
    _h1 = d1 & _mask26;
    _h2 = d2 & _mask26;
    _h3 = d3 & _mask26;
    _h4 = d4 & _mask26;
    _h0 += 5 * (d4 >>> 26);
    _h1 += _h0 >>> 26;
    _h0 &= _mask26;
  }

  @override
  Uint8List $finalize() {
    if (pos > 0) {
      buffer[pos] = 1;
      for (pos++; pos <= 16; pos++) {
        buffer[pos] = 0;
      }
      $update();
    }

    int d0, d1, d2, d3, d4, m;

    // fully carry
    _h1 += _h0 >>> 26;
    _h2 += _h1 >>> 26;
    _h3 += _h2 >>> 26;
    _h4 += _h3 >>> 26;
    _h0 &= _mask26;
    _h1 &= _mask26;
    _h2 &= _mask26;
    _h3 &= _mask26;

    // compute d = h - p
    d0 = _h0 + 5;
    d1 = _h1 + (d0 >>> 26);
    d2 = _h2 + (d1 >>> 26);
    d3 = _h3 + (d2 >>> 26);
    d4 = _h4 + (d3 >>> 26) - (1 << 26);
    d4 &= _mask32;

    // if h < p, take h; else, take d -- selected with a mask instead of a
    // branch, so the timing does not depend on the accumulated value
    m = (0 - ((d4 >>> 31) ^ 1)) & _mask26;
    _h0 = ((_h0 & ~m) | (d0 & m)) & _mask26;
    _h1 = ((_h1 & ~m) | (d1 & m)) & _mask26;
    _h2 = ((_h2 & ~m) | (d2 & m)) & _mask26;
    _h3 = ((_h3 & ~m) | (d3 & m)) & _mask26;
    _h4 = ((_h4 & ~m) | (d4 & m)) & _mask26;

    // modulus 2^128
    _h0 = ((_h0) | (_h1 << 26)) & _mask32;
    _h1 = ((_h1 >>> 6) | (_h2 << 20)) & _mask32;
    _h2 = ((_h2 >>> 12) | (_h3 << 14)) & _mask32;
    _h3 = ((_h3 >>> 18) | (_h4 << 8)) & _mask32;

    // h += s
    _h0 += _s0;
    _h1 += _s1 + (_h0 >>> 32);
    _h2 += _s2 + (_h1 >>> 32);
    _h3 += _s3 + (_h2 >>> 32);

    var result = Uint32List.fromList([
      _h0,
      _h1,
      _h2,
      _h3,
    ]);
    return Uint8List.view(result.buffer);
  }
}
