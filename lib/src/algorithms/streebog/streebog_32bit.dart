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
/// It uses 32-bit integers to accommodate 64-bit integer operations, designed
/// specially to be supported by Web VM. It is albeit slower than the native
/// implementation.
///
/// A 512-bit value is held as sixteen 32-bit words, least significant first,
/// so word `i` is the little-endian word at bytes `4i .. 4i + 3` of the
/// message block or digest: 64-bit lane `i` is the pair `(2i, 2i + 1)`.
///
/// [rfc]: https://www.rfc-editor.org/rfc/rfc6986.html
///
/// {@category Hash functions}
final class StreebogHash extends BlockHashSink {
  final Uint32List _h = Uint32List(16);
  final Uint32List _sigma = Uint32List(16);
  final Uint32List _k = Uint32List(16);
  final Uint32List _s = Uint32List(16);
  final Uint32List _t = Uint32List(16);

  final Uint32List _m = Uint32List(16);

  /// The number of message bits hashed so far: the counter `N`. It is exact
  /// up to 2^53 bits (1 PiB of input), where JavaScript numbers stop being
  /// exact integers.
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
    _h.fillRange(0, 16, hashLength == 64 ? 0 : 0x01010101);
    _sigma.fillRange(0, 16, 0);
    _n = 0;
    super.reset();
  }

  @override
  void dispose() {
    wipe(_h);
    wipe(_sigma);
    wipe(_k);
    wipe(_s);
    wipe(_t);
    wipe(_m);
    _n = 0;
    super.dispose();
  }

  /// `out = LPS(x)`; [out] and [x] must be different lists.
  static void _lps(Uint32List x, Uint32List out) {
    int b0, b1, b2, b3, b4, b5, b6, b7, s, w;
    for (int i = 0; i < 8; i++) {
      // byte i of every input lane: in the low word for i < 4
      w = i < 4 ? 0 : 1;
      s = (i & 3) << 3;
      b0 = (x[w] >>> s) & 0xFF;
      b1 = (x[w + 2] >>> s) & 0xFF;
      b2 = (x[w + 4] >>> s) & 0xFF;
      b3 = (x[w + 6] >>> s) & 0xFF;
      b4 = (x[w + 8] >>> s) & 0xFF;
      b5 = (x[w + 10] >>> s) & 0xFF;
      b6 = (x[w + 12] >>> s) & 0xFF;
      b7 = (x[w + 14] >>> s) & 0xFF;
      out[i << 1] = _a0l[b0] ^
          _a1l[b1] ^
          _a2l[b2] ^
          _a3l[b3] ^
          _a4l[b4] ^
          _a5l[b5] ^
          _a6l[b6] ^
          _a7l[b7];
      out[(i << 1) + 1] = _a0h[b0] ^
          _a1h[b1] ^
          _a2h[b2] ^
          _a3h[b3] ^
          _a4h[b4] ^
          _a5h[b5] ^
          _a6h[b6] ^
          _a7h[b7];
    }
  }

  /// The compression function: `h = g_N(h, m)` with `m` in [_m] and
  /// ([nlo], [nhi]) the lowest lane of `N`.
  void _compress(int nlo, int nhi) {
    final h = _h, m = _m, k = _k, s = _s, t = _t;
    int i, j;

    // K = LPS(h ^ N)
    for (i = 0; i < 16; i++) {
      t[i] = h[i];
    }
    t[0] ^= nlo;
    t[1] ^= nhi;
    _lps(t, k);

    // E(K, m): 12 rounds of s = LPS(s ^ K[i]), K[i + 1] = LPS(K[i] ^ C[i])
    for (i = 0; i < 16; i++) {
      t[i] = m[i] ^ k[i];
    }
    _lps(t, s);
    for (j = 0; j < 96; j += 8) {
      for (i = 0; i < 8; i++) {
        t[i << 1] = k[i << 1] ^ _cl[j + i];
        t[(i << 1) + 1] = k[(i << 1) + 1] ^ _ch[j + i];
      }
      _lps(t, k);
      if (j < 88) {
        for (i = 0; i < 16; i++) {
          t[i] = s[i] ^ k[i];
        }
        _lps(t, s);
      }
    }

    // h = E(K, m) ^ h ^ m, where the last round of E is X[K[13]]
    for (i = 0; i < 16; i++) {
      h[i] ^= s[i] ^ k[i] ^ m[i];
    }
  }

  /// `Sigma = Sigma + m (mod 2^512)`.
  void _addSigma() {
    final sigma = _sigma, m = _m;
    int t, c = 0;
    for (int i = 0; i < 16; i++) {
      t = sigma[i] + m[i] + c;
      c = t > 0xFFFFFFFF ? 1 : 0;
      sigma[i] = t;
    }
  }

  /// Reads the 64 bytes at [offset] of [block] as little-endian 32-bit words
  /// into the message block.
  void _load(List<int> block, int offset) {
    final m = _m;
    for (int i = 0, j = offset; i < 16; i++, j += 4) {
      m[i] = (block[j] & 0xFF) |
          ((block[j + 1] & 0xFF) << 8) |
          ((block[j + 2] & 0xFF) << 16) |
          ((block[j + 3] & 0xFF) << 24);
    }
  }

  @override
  void $update(List<int> block, [int offset = 0, bool last = false]) {
    // the same check as the VM copy, which reads [block] without bounds
    // checks
    if (offset < 0 || offset > block.length - 64) {
      throw RangeError.range(offset, 0, block.length - 64, 'offset');
    }
    _load(block, offset);
    _compress(_n & 0xFFFFFFFF, _n ~/ 0x100000000);
    _n += 512;
    _addSigma();
  }

  @override
  Uint8List $finalize() {
    final m = _m;

    // m = 0^(511 - |M|) || 1 || M
    buffer[pos] = 1;
    for (int i = pos + 1; i < 64; i++) {
      buffer[i] = 0;
    }
    _load(buffer, 0);
    _compress(_n & 0xFFFFFFFF, _n ~/ 0x100000000);
    _n += pos << 3;
    _addSigma();

    // h = g_0(h, N)
    m.fillRange(2, 16, 0);
    m[0] = _n & 0xFFFFFFFF;
    m[1] = _n ~/ 0x100000000;
    _compress(0, 0);

    // h = g_0(h, Sigma)
    m.setAll(0, _sigma);
    _compress(0, 0);

    // Streebog-256 is the most significant half of the 512-bit value
    final bytes = Uint8List(hashLength);
    for (int i = 0, j = 16 - (hashLength >>> 2); i < hashLength; j++) {
      final w = _h[j];
      bytes[i++] = w;
      bytes[i++] = w >>> 8;
      bytes[i++] = w >>> 16;
      bytes[i++] = w >>> 24;
    }
    return bytes;
  }
}
