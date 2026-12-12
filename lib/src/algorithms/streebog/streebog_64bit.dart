// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:hashlib/src/core/block_hash.dart';
import 'package:hashlib/src/core/wipe.dart';

import 'streebog_tables.dart';

const List<int> _a0h = streebogA0h;
const List<int> _a0l = streebogA0l;
const List<int> _a1h = streebogA1h;
const List<int> _a1l = streebogA1l;
const List<int> _a2h = streebogA2h;
const List<int> _a2l = streebogA2l;
const List<int> _a3h = streebogA3h;
const List<int> _a3l = streebogA3l;
const List<int> _a4h = streebogA4h;
const List<int> _a4l = streebogA4l;
const List<int> _a5h = streebogA5h;
const List<int> _a5l = streebogA5l;
const List<int> _a6h = streebogA6h;
const List<int> _a6l = streebogA6l;
const List<int> _a7h = streebogA7h;
const List<int> _a7l = streebogA7l;
const List<int> _ch = streebogCh;
const List<int> _cl = streebogCl;

/// Implementation of the Streebog hash function (GOST R 34.11-2012), as
/// described in [RFC 6986][rfc].
///
/// It uses 64-bit integer operations internally which is not supported by
/// Web VM, but a lot faster.
///
/// A 512-bit value is held as eight 64-bit lanes, least significant first,
/// so lane `i` is the little-endian word at bytes `8i .. 8i + 7` of the
/// message block or digest.
///
/// [rfc]: https://www.rfc-editor.org/rfc/rfc6986.html
final class StreebogHash extends BlockHashSink {
  final Uint64List _h = Uint64List(8);
  final Uint64List _sigma = Uint64List(8);
  final Uint64List _m = Uint64List(8);
  final Uint64List _k = Uint64List(8);
  final Uint64List _s = Uint64List(8);

  /// The number of message bits hashed so far: the counter `N`, of which
  /// only the lowest 64 bits can ever be nonzero.
  int _n = 0;

  @override
  final int hashLength;

  /// Creates a new Streebog sink.
  ///
  /// Parameters:
  /// - [hashLength] is the digest length in bytes: 32 or 64.
  ///
  /// Throws:
  /// - [ArgumentError] if [hashLength] is neither 32 nor 64.
  StreebogHash(this.hashLength) : super(64) {
    if (hashLength != 32 && hashLength != 64) {
      throw ArgumentError.value(
          hashLength, 'hashLength', 'The digest length must be 32 or 64');
    }
    reset();
  }

  @override
  void reset() {
    // IV: 0^512 for Streebog-512, (00000001)^64 for Streebog-256
    _h.fillRange(0, 8, hashLength == 64 ? 0 : 0x0101010101010101);
    _sigma.fillRange(0, 8, 0);
    _n = 0;
    super.reset();
  }

  @override
  void dispose() {
    wipe(_h);
    wipe(_sigma);
    wipe(_m);
    wipe(_k);
    wipe(_s);
    _n = 0;
    super.dispose();
  }

  /// `out = LPS(r)` for the 512-bit value whose lanes are [r0] .. [r7].
  @pragma('vm:prefer-inline')
  static void _lps(
    Uint64List out,
    int r0,
    int r1,
    int r2,
    int r3,
    int r4,
    int r5,
    int r6,
    int r7,
  ) {
    int b0, b1, b2, b3, b4, b5, b6, b7;
    for (int i = 0; i < 8; i++) {
      b0 = r0 & 0xFF;
      b1 = r1 & 0xFF;
      b2 = r2 & 0xFF;
      b3 = r3 & 0xFF;
      b4 = r4 & 0xFF;
      b5 = r5 & 0xFF;
      b6 = r6 & 0xFF;
      b7 = r7 & 0xFF;
      out[i] = ((_a0h[b0] ^
                  _a1h[b1] ^
                  _a2h[b2] ^
                  _a3h[b3] ^
                  _a4h[b4] ^
                  _a5h[b5] ^
                  _a6h[b6] ^
                  _a7h[b7]) <<
              32) |
          (_a0l[b0] ^
              _a1l[b1] ^
              _a2l[b2] ^
              _a3l[b3] ^
              _a4l[b4] ^
              _a5l[b5] ^
              _a6l[b6] ^
              _a7l[b7]);
      r0 >>>= 8;
      r1 >>>= 8;
      r2 >>>= 8;
      r3 >>>= 8;
      r4 >>>= 8;
      r5 >>>= 8;
      r6 >>>= 8;
      r7 >>>= 8;
    }
  }

  /// The compression function: `h = g_N(h, m)` with `m` in [_m] and [n] the
  /// lowest lane of `N`.
  void _compress(int n) {
    final h = _h, m = _m, k = _k, s = _s;
    int j;

    // K = LPS(h ^ N)
    _lps(k, h[0] ^ n, h[1], h[2], h[3], h[4], h[5], h[6], h[7]);

    // E(K, m): 12 rounds of s = LPS(s ^ K[i]), K[i + 1] = LPS(K[i] ^ C[i])
    _lps(s, m[0] ^ k[0], m[1] ^ k[1], m[2] ^ k[2], m[3] ^ k[3], m[4] ^ k[4],
        m[5] ^ k[5], m[6] ^ k[6], m[7] ^ k[7]);
    for (j = 0; j < 96; j += 8) {
      _lps(
        k,
        k[0] ^ ((_ch[j] << 32) | _cl[j]),
        k[1] ^ ((_ch[j + 1] << 32) | _cl[j + 1]),
        k[2] ^ ((_ch[j + 2] << 32) | _cl[j + 2]),
        k[3] ^ ((_ch[j + 3] << 32) | _cl[j + 3]),
        k[4] ^ ((_ch[j + 4] << 32) | _cl[j + 4]),
        k[5] ^ ((_ch[j + 5] << 32) | _cl[j + 5]),
        k[6] ^ ((_ch[j + 6] << 32) | _cl[j + 6]),
        k[7] ^ ((_ch[j + 7] << 32) | _cl[j + 7]),
      );
      if (j < 88) {
        _lps(s, s[0] ^ k[0], s[1] ^ k[1], s[2] ^ k[2], s[3] ^ k[3], s[4] ^ k[4],
            s[5] ^ k[5], s[6] ^ k[6], s[7] ^ k[7]);
      }
    }

    // h = E(K, m) ^ h ^ m, where the last round of E is X[K[13]]
    for (j = 0; j < 8; j++) {
      h[j] ^= s[j] ^ k[j] ^ m[j];
    }
  }

  /// `Sigma = Sigma + m (mod 2^512)`.
  void _addSigma() {
    final sigma = _sigma, m = _m;
    int a, b, t, c = 0;
    for (int i = 0; i < 8; i++) {
      a = sigma[i];
      b = m[i];
      t = a + b + c;
      // the carry out of bit 63 is the majority of the two top bits and the
      // carry into bit 63, which is the top bit of a ^ b ^ t
      c = ((a & b) | ((a | b) & ~t)) >>> 63;
      sigma[i] = t;
    }
  }

  @override
  void $update(List<int> block, [int offset = 0, bool last = false]) {
    final m = _m;
    if (block is Uint8List) {
      for (int i = 0, j = offset; i < 8; i++, j += 8) {
        m[i] = _word8(block, j);
      }
    } else {
      for (int i = 0, j = offset; i < 8; i++, j += 8) {
        m[i] = _word(block, j);
      }
    }
    _compress(_n);
    _n += 512;
    _addSigma();
  }

  /// Reads the little-endian 64-bit word at [i] of [block].
  @pragma('vm:prefer-inline')
  static int _word(List<int> block, int i) =>
      (block[i] & 0xFF) |
      ((block[i + 1] & 0xFF) << 8) |
      ((block[i + 2] & 0xFF) << 16) |
      ((block[i + 3] & 0xFF) << 24) |
      ((block[i + 4] & 0xFF) << 32) |
      ((block[i + 5] & 0xFF) << 40) |
      ((block[i + 6] & 0xFF) << 48) |
      ((block[i + 7] & 0xFF) << 56);

  /// Reads the little-endian 64-bit word at [i] of [block], whose values are
  /// bytes already.
  @pragma('vm:prefer-inline')
  static int _word8(Uint8List block, int i) =>
      block[i] |
      (block[i + 1] << 8) |
      (block[i + 2] << 16) |
      (block[i + 3] << 24) |
      (block[i + 4] << 32) |
      (block[i + 5] << 40) |
      (block[i + 6] << 48) |
      (block[i + 7] << 56);

  @override
  Uint8List $finalize() {
    final m = _m;

    // m = 0^(511 - |M|) || 1 || M
    buffer[pos] = 1;
    for (int i = pos + 1; i < 64; i++) {
      buffer[i] = 0;
    }
    for (int i = 0; i < 8; i++) {
      m[i] = _word8(buffer, i << 3);
    }
    _compress(_n);
    _n += pos << 3;
    _addSigma();

    // h = g_0(h, N)
    m.fillRange(1, 8, 0);
    m[0] = _n;
    _compress(0);

    // h = g_0(h, Sigma)
    m.setAll(0, _sigma);
    _compress(0);

    // Streebog-256 is the most significant half of the 512-bit value
    final bytes = Uint8List(hashLength);
    for (int i = 0, j = 8 - (hashLength >>> 3); i < hashLength; j++) {
      final w = _h[j];
      for (int s = 0; s < 64; s += 8, i++) {
        bytes[i] = w >>> s;
      }
    }
    return bytes;
  }
}
