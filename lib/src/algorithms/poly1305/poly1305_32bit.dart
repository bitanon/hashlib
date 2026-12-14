// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:hashlib/src/core/block_hash.dart';
import 'package:hashlib/src/core/wipe.dart';
import 'package:hashlib/src/core/mac_base.dart';

const int _mask13 = 0x1FFF;
const int _mask16 = 0xFFFF;

const List<int> _clamp = <int>[
  0xff, 0xff, 0xff, 0x0f, 0xfc, 0xff, 0xff, 0x0f, //
  0xfc, 0xff, 0xff, 0x0f, 0xfc, 0xff, 0xff, 0x0f,
];

/// This implementation is derived from the [The Poly1305 Algorithms][pdf]
/// described in the [ChaCha20 and Poly1305 for IETF Protocols][rfc] document.
///
/// It is designed for platforms without 64-bit integers (the web), following
/// the 16-bit layout of [poly1305-donna][donna]: the 130-bit values `r` and
/// the accumulator `h` are held as ten 13-bit limbs. Every partial product is
/// below `2^30` and every column sum below `2^35`, so all arithmetic stays
/// exact within the 53-bit integer range of JavaScript. Carries out of those
/// sums use `~/` because they can exceed 32 bits.
///
/// [rfc]: https://www.ietf.org/rfc/rfc8439.html
/// [pdf]: https://cr.yp.to/mac/poly1305-20050329.pdf
/// [donna]: https://github.com/floodyberry/poly1305-donna
///
/// {@category Message authentication}
final class Poly1305Sink extends BlockHashSink implements MACSinkBase {
  // secret key: r (10 x 13-bit limbs)
  int _r0 = 0, _r1 = 0, _r2 = 0, _r3 = 0, _r4 = 0;
  int _r5 = 0, _r6 = 0, _r7 = 0, _r8 = 0, _r9 = 0;
  // g = 5 * r, for the limbs that wrap around 2^130
  int _g1 = 0, _g2 = 0, _g3 = 0, _g4 = 0, _g5 = 0;
  int _g6 = 0, _g7 = 0, _g8 = 0, _g9 = 0;
  // accumulator: h (10 x 13-bit limbs)
  int _h0 = 0, _h1 = 0, _h2 = 0, _h3 = 0, _h4 = 0;
  int _h5 = 0, _h6 = 0, _h7 = 0, _h8 = 0, _h9 = 0;
  // authentication key: s (8 x 16-bit words)
  final Uint16List _s = Uint16List(8);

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

    // r = clamp(key[15..0]), as eight 16-bit words
    int t0 = (key[0] & _clamp[0]) | ((key[1] & _clamp[1]) << 8);
    int t1 = (key[2] & _clamp[2]) | ((key[3] & _clamp[3]) << 8);
    int t2 = (key[4] & _clamp[4]) | ((key[5] & _clamp[5]) << 8);
    int t3 = (key[6] & _clamp[6]) | ((key[7] & _clamp[7]) << 8);
    int t4 = (key[8] & _clamp[8]) | ((key[9] & _clamp[9]) << 8);
    int t5 = (key[10] & _clamp[10]) | ((key[11] & _clamp[11]) << 8);
    int t6 = (key[12] & _clamp[12]) | ((key[13] & _clamp[13]) << 8);
    int t7 = (key[14] & _clamp[14]) | ((key[15] & _clamp[15]) << 8);

    // split into 13-bit limbs: limb i holds bits [13i, 13i + 13)
    _r0 = t0 & _mask13;
    _r1 = ((t0 >>> 13) | (t1 << 3)) & _mask13;
    _r2 = ((t1 >>> 10) | (t2 << 6)) & _mask13;
    _r3 = ((t2 >>> 7) | (t3 << 9)) & _mask13;
    _r4 = ((t3 >>> 4) | (t4 << 12)) & _mask13;
    _r5 = (t4 >>> 1) & _mask13;
    _r6 = ((t4 >>> 14) | (t5 << 2)) & _mask13;
    _r7 = ((t5 >>> 11) | (t6 << 5)) & _mask13;
    _r8 = ((t6 >>> 8) | (t7 << 8)) & _mask13;
    _r9 = t7 >>> 5;

    _g1 = 5 * _r1;
    _g2 = 5 * _r2;
    _g3 = 5 * _r3;
    _g4 = 5 * _r4;
    _g5 = 5 * _r5;
    _g6 = 5 * _r6;
    _g7 = 5 * _r7;
    _g8 = 5 * _r8;
    _g9 = 5 * _r9;

    // s = key[31..16]
    for (int i = 0; i < 8; i++) {
      _s[i] = key[16 + (i << 1)] | (key[17 + (i << 1)] << 8);
    }
  }

  @override
  void reset() {
    _h0 = _h1 = _h2 = _h3 = _h4 = 0;
    _h5 = _h6 = _h7 = _h8 = _h9 = 0;
    super.reset();
  }

  @override
  void dispose() {
    _r0 = _r1 = _r2 = _r3 = _r4 = _r5 = _r6 = _r7 = _r8 = _r9 = 0;
    _g1 = _g2 = _g3 = _g4 = _g5 = _g6 = _g7 = _g8 = _g9 = 0;
    _h0 = _h1 = _h2 = _h3 = _h4 = _h5 = _h6 = _h7 = _h8 = _h9 = 0;
    wipe(_s);
    super.dispose();
  }

  @override
  void $process(List<int> chunk, int start, int end) {
    buffer[16] = 1;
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

  @override
  void $update([List<int>? block, int offset = 0, bool last = false]) {
    int t0, t1, t2, t3, t4, t5, t6, t7, c;
    int d0, d1, d2, d3, d4, d5, d6, d7, d8, d9;
    int h0, h1, h2, h3, h4, h5, h6, h7, h8, h9;
    final r0 = _r0, r1 = _r1, r2 = _r2, r3 = _r3, r4 = _r4;
    final r5 = _r5, r6 = _r6, r7 = _r7, r8 = _r8, r9 = _r9;
    final g1 = _g1, g2 = _g2, g3 = _g3, g4 = _g4, g5 = _g5;
    final g6 = _g6, g7 = _g7, g8 = _g8, g9 = _g9;
    final b = buffer;

    // h += n, where n = block | (buffer[16] << 128)
    t0 = b[0] | (b[1] << 8);
    t1 = b[2] | (b[3] << 8);
    t2 = b[4] | (b[5] << 8);
    t3 = b[6] | (b[7] << 8);
    t4 = b[8] | (b[9] << 8);
    t5 = b[10] | (b[11] << 8);
    t6 = b[12] | (b[13] << 8);
    t7 = b[14] | (b[15] << 8);

    h0 = _h0 + (t0 & _mask13);
    h1 = _h1 + (((t0 >>> 13) | (t1 << 3)) & _mask13);
    h2 = _h2 + (((t1 >>> 10) | (t2 << 6)) & _mask13);
    h3 = _h3 + (((t2 >>> 7) | (t3 << 9)) & _mask13);
    h4 = _h4 + (((t3 >>> 4) | (t4 << 12)) & _mask13);
    h5 = _h5 + ((t4 >>> 1) & _mask13);
    h6 = _h6 + (((t4 >>> 14) | (t5 << 2)) & _mask13);
    h7 = _h7 + (((t5 >>> 11) | (t6 << 5)) & _mask13);
    h8 = _h8 + (((t6 >>> 8) | (t7 << 8)) & _mask13);
    h9 = _h9 + ((t7 >>> 5) | (b[16] << 11));

    // h *= r (mod 2^130 - 5), using 2^130 = 5 for the wrapped limbs
    d0 = h0 * r0 +
        h1 * g9 +
        h2 * g8 +
        h3 * g7 +
        h4 * g6 +
        h5 * g5 +
        h6 * g4 +
        h7 * g3 +
        h8 * g2 +
        h9 * g1;
    c = d0 ~/ 0x2000;
    d0 &= _mask13;

    d1 = c +
        h0 * r1 +
        h1 * r0 +
        h2 * g9 +
        h3 * g8 +
        h4 * g7 +
        h5 * g6 +
        h6 * g5 +
        h7 * g4 +
        h8 * g3 +
        h9 * g2;
    c = d1 ~/ 0x2000;
    d1 &= _mask13;

    d2 = c +
        h0 * r2 +
        h1 * r1 +
        h2 * r0 +
        h3 * g9 +
        h4 * g8 +
        h5 * g7 +
        h6 * g6 +
        h7 * g5 +
        h8 * g4 +
        h9 * g3;
    c = d2 ~/ 0x2000;
    d2 &= _mask13;

    d3 = c +
        h0 * r3 +
        h1 * r2 +
        h2 * r1 +
        h3 * r0 +
        h4 * g9 +
        h5 * g8 +
        h6 * g7 +
        h7 * g6 +
        h8 * g5 +
        h9 * g4;
    c = d3 ~/ 0x2000;
    d3 &= _mask13;

    d4 = c +
        h0 * r4 +
        h1 * r3 +
        h2 * r2 +
        h3 * r1 +
        h4 * r0 +
        h5 * g9 +
        h6 * g8 +
        h7 * g7 +
        h8 * g6 +
        h9 * g5;
    c = d4 ~/ 0x2000;
    d4 &= _mask13;

    d5 = c +
        h0 * r5 +
        h1 * r4 +
        h2 * r3 +
        h3 * r2 +
        h4 * r1 +
        h5 * r0 +
        h6 * g9 +
        h7 * g8 +
        h8 * g7 +
        h9 * g6;
    c = d5 ~/ 0x2000;
    d5 &= _mask13;

    d6 = c +
        h0 * r6 +
        h1 * r5 +
        h2 * r4 +
        h3 * r3 +
        h4 * r2 +
        h5 * r1 +
        h6 * r0 +
        h7 * g9 +
        h8 * g8 +
        h9 * g7;
    c = d6 ~/ 0x2000;
    d6 &= _mask13;

    d7 = c +
        h0 * r7 +
        h1 * r6 +
        h2 * r5 +
        h3 * r4 +
        h4 * r3 +
        h5 * r2 +
        h6 * r1 +
        h7 * r0 +
        h8 * g9 +
        h9 * g8;
    c = d7 ~/ 0x2000;
    d7 &= _mask13;

    d8 = c +
        h0 * r8 +
        h1 * r7 +
        h2 * r6 +
        h3 * r5 +
        h4 * r4 +
        h5 * r3 +
        h6 * r2 +
        h7 * r1 +
        h8 * r0 +
        h9 * g9;
    c = d8 ~/ 0x2000;
    d8 &= _mask13;

    d9 = c +
        h0 * r9 +
        h1 * r8 +
        h2 * r7 +
        h3 * r6 +
        h4 * r5 +
        h5 * r4 +
        h6 * r3 +
        h7 * r2 +
        h8 * r1 +
        h9 * r0;
    c = d9 ~/ 0x2000;
    d9 &= _mask13;

    // fold the carry out of limb 9 back in: c * 2^130 = c * 5
    c = c * 5 + d0;
    d0 = c & _mask13;
    d1 += c >>> 13;

    _h0 = d0;
    _h1 = d1;
    _h2 = d2;
    _h3 = d3;
    _h4 = d4;
    _h5 = d5;
    _h6 = d6;
    _h7 = d7;
    _h8 = d8;
    _h9 = d9;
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

    int c, m, i;
    final h = <int>[_h0, _h1, _h2, _h3, _h4, _h5, _h6, _h7, _h8, _h9];
    final g = List<int>.filled(10, 0);

    // fully carry h
    c = h[1] >>> 13;
    h[1] &= _mask13;
    for (i = 2; i < 10; i++) {
      h[i] += c;
      c = h[i] >>> 13;
      h[i] &= _mask13;
    }
    h[0] += c * 5;
    c = h[0] >>> 13;
    h[0] &= _mask13;
    h[1] += c;
    c = h[1] >>> 13;
    h[1] &= _mask13;
    h[2] += c;

    // compute g = h + 5; it overflows 2^130 exactly when h >= p
    g[0] = h[0] + 5;
    c = g[0] >>> 13;
    g[0] &= _mask13;
    for (i = 1; i < 10; i++) {
      g[i] = h[i] + c;
      c = g[i] >>> 13;
      g[i] &= _mask13;
    }

    // select h mod p without branching: g (mod 2^130) if h >= p, else h
    m = (0 - c) & _mask13;
    for (i = 0; i < 10; i++) {
      h[i] = (h[i] & (~m & _mask13)) | (g[i] & m);
    }

    // h mod 2^128, as eight 16-bit words
    final w = <int>[
      (h[0] | (h[1] << 13)) & _mask16,
      ((h[1] >>> 3) | (h[2] << 10)) & _mask16,
      ((h[2] >>> 6) | (h[3] << 7)) & _mask16,
      ((h[3] >>> 9) | (h[4] << 4)) & _mask16,
      ((h[4] >>> 12) | (h[5] << 1) | (h[6] << 14)) & _mask16,
      ((h[6] >>> 2) | (h[7] << 11)) & _mask16,
      ((h[7] >>> 5) | (h[8] << 8)) & _mask16,
      ((h[8] >>> 8) | (h[9] << 5)) & _mask16,
    ];

    // tag = (h + s) mod 2^128, little-endian
    final result = Uint8List(16);
    c = 0;
    for (i = 0; i < 8; i++) {
      c += w[i] + _s[i];
      result[i << 1] = c;
      result[(i << 1) + 1] = c >>> 8;
      c >>>= 16;
    }
    return result;
  }
}
