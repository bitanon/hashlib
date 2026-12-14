// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:hashlib/src/core/block_hash.dart';
import 'package:hashlib/src/core/wipe.dart';

import 'streebog_tables.dart';

/// The Streebog tables, built on first use and then kept: a top-level or
/// static `final` costs no memory before its first read, where a `const`
/// table is in memory from the start of every program that can call it.
abstract final class _Streebog {
  /// A0..A7 at `k << 8`, where `Ak[x] = l(Pi(x) << 8k)`: 16 KiB. A typed
  /// list reads each 64-bit entry in one load.
  static final tables = _buildTables();
}

/// The substitution Pi' of RFC 6986, section 6.2.
const List<int> _pi = [
  0xFC, 0xEE, 0xDD, 0x11, 0xCF, 0x6E, 0x31, 0x16, //
  0xFB, 0xC4, 0xFA, 0xDA, 0x23, 0xC5, 0x04, 0x4D,
  0xE9, 0x77, 0xF0, 0xDB, 0x93, 0x2E, 0x99, 0xBA,
  0x17, 0x36, 0xF1, 0xBB, 0x14, 0xCD, 0x5F, 0xC1,
  0xF9, 0x18, 0x65, 0x5A, 0xE2, 0x5C, 0xEF, 0x21,
  0x81, 0x1C, 0x3C, 0x42, 0x8B, 0x01, 0x8E, 0x4F,
  0x05, 0x84, 0x02, 0xAE, 0xE3, 0x6A, 0x8F, 0xA0,
  0x06, 0x0B, 0xED, 0x98, 0x7F, 0xD4, 0xD3, 0x1F,
  0xEB, 0x34, 0x2C, 0x51, 0xEA, 0xC8, 0x48, 0xAB,
  0xF2, 0x2A, 0x68, 0xA2, 0xFD, 0x3A, 0xCE, 0xCC,
  0xB5, 0x70, 0x0E, 0x56, 0x08, 0x0C, 0x76, 0x12,
  0xBF, 0x72, 0x13, 0x47, 0x9C, 0xB7, 0x5D, 0x87,
  0x15, 0xA1, 0x96, 0x29, 0x10, 0x7B, 0x9A, 0xC7,
  0xF3, 0x91, 0x78, 0x6F, 0x9D, 0x9E, 0xB2, 0xB1,
  0x32, 0x75, 0x19, 0x3D, 0xFF, 0x35, 0x8A, 0x7E,
  0x6D, 0x54, 0xC6, 0x80, 0xC3, 0xBD, 0x0D, 0x57,
  0xDF, 0xF5, 0x24, 0xA9, 0x3E, 0xA8, 0x43, 0xC9,
  0xD7, 0x79, 0xD6, 0xF6, 0x7C, 0x22, 0xB9, 0x03,
  0xE0, 0x0F, 0xEC, 0xDE, 0x7A, 0x94, 0xB0, 0xBC,
  0xDC, 0xE8, 0x28, 0x50, 0x4E, 0x33, 0x0A, 0x4A,
  0xA7, 0x97, 0x60, 0x73, 0x1E, 0x00, 0x62, 0x44,
  0x1A, 0xB8, 0x38, 0x82, 0x64, 0x9F, 0x26, 0x41,
  0xAD, 0x45, 0x46, 0x92, 0x27, 0x5E, 0x55, 0x2F,
  0x8C, 0xA3, 0xA5, 0x7D, 0x69, 0xD5, 0x95, 0x3B,
  0x07, 0x58, 0xB3, 0x40, 0x86, 0xAC, 0x1D, 0xF7,
  0x30, 0x37, 0x6B, 0xE4, 0x88, 0xD9, 0xE7, 0x89,
  0xE1, 0x1B, 0x83, 0x49, 0x4C, 0x3F, 0xF8, 0xFE,
  0x8D, 0x53, 0xAA, 0x90, 0xCA, 0xD8, 0x85, 0x61,
  0x20, 0x71, 0x67, 0xA4, 0x2D, 0x2B, 0x09, 0x5B,
  0xCB, 0x9B, 0x25, 0xD0, 0xBE, 0xE5, 0x6C, 0x52,
  0x59, 0xA6, 0x74, 0xD2, 0xE6, 0xF4, 0xB4, 0xC0,
  0xD1, 0x66, 0xAF, 0xC2, 0x39, 0x4B, 0x63, 0xB6,
];

/// Builds [_Streebog.tables] from [_pi] and the rows of the matrix A of RFC
/// 6986, section 6.4: bit j of byte k of a lane selects row 63 - 8k - j.
/// Generated; do not edit the words.
Int64List _buildTables() {
  final t = Int64List(2048);
  final l = Int64List(256);
  _table(
      t,
      l,
      0x000,
      0x641C314B2B8EE083,
      0xC83862965601DD1B,
      0x8D70C431AC02A736,
      0x07E095624504536C,
      0x0EDD37C48A08A6D8,
      0x1CA76E95091051AD,
      0x3853DC371220A247,
      0x70A6A56E2440598E);
  _table(
      t,
      l,
      0x100,
      0xA48B474F9EF5DC18,
      0x550B8E9E21F7A530,
      0xAA16012142F35760,
      0x492C024284FBAEC0,
      0x9258048415EB419D,
      0x39B008152ACB8227,
      0x727D102A548B194E,
      0xE4FA2054A80B329C);
  _table(
      t,
      l,
      0x200,
      0xF97D86D98A327728,
      0xEFFA11AF0964EE50,
      0xC3E9224312C8C1A0,
      0x9BCF4486248D9F5D,
      0x2B838811480723BA,
      0x561B0D22900E4669,
      0xAC361A443D1C8CD2,
      0x456C34887A3805B9);
  _table(
      t,
      l,
      0x300,
      0x5B068C651810A89E,
      0xB60C05CA30204D21,
      0x71180A8960409A42,
      0xE230140FC0802984,
      0xD960281E9D1D5215,
      0xAFC0503C273AA42A,
      0x439DA0784E745554,
      0x86275DF09CE8AAA8);
  _table(
      t,
      l,
      0x400,
      0x0321658CBA93C138,
      0x0642CA05693B9F70,
      0x0C84890AD27623E0,
      0x18150F14B9EC46DD,
      0x302A1E286FC58CA7,
      0x60543C50DE970553,
      0xC0A878A0A1330AA6,
      0x9D4DF05D5F661451);
  _table(
      t,
      l,
      0x500,
      0xACCC9CA9328A8950,
      0x4585254F64090FA0,
      0x8A174A9EC8121E5D,
      0x092E94218D243CBA,
      0x125C354207487869,
      0x24B86A840E90F0D2,
      0x486DD4151C3DFDB9,
      0x90DAB52A387AE76F);
  _table(
      t,
      l,
      0x600,
      0x46B60F011A83988E,
      0x8C711E02341B2D01,
      0x05E23C0468365A02,
      0x0AD97808D06CB404,
      0x14AFF010BDD87508,
      0x2843FD2067ADEA10,
      0x5086E740CE47C920,
      0xA011D380818E8F40);
  _table(
      t,
      l,
      0x700,
      0x83478B07B2468764,
      0x1B8E0B0E798C13C8,
      0x3601161CF205268D,
      0x6C022C38F90A4C07,
      0xD8045870EF14980E,
      0xAD08B0E0C3282D1C,
      0x47107DDD9B505A38,
      0x8E20FAA72BA0B470);
  return t;
}

/// Fills the table at [k] of [t]: first [l], the map l on the bytes at
/// byte k of a lane, from its values [b0]..[b7] at the 8 bits by doubling,
/// as l is linear; then each entry x as `l[Pi(x)]`.
void _table(Int64List t, Int64List l, int k, int b0, int b1, int b2, int b3,
    int b4, int b5, int b6, int b7) {
  l[1] = b0;
  _double(l, 2, b1);
  _double(l, 4, b2);
  _double(l, 8, b3);
  _double(l, 16, b4);
  _double(l, 32, b5);
  _double(l, 64, b6);
  _double(l, 128, b7);
  for (int x = 0; x < 256; x++) {
    t[k + x] = l[_pi[x]];
  }
}

/// Sets the [n] entries of [l] from [n] to the [n] entries from 0 XORed
/// with [x], the entry at [n].
@pragma('vm:prefer-inline')
void _double(Int64List l, int n, int x) {
  for (int i = 0; i < n; i++) {
    l[i + n] = l[i] ^ x;
  }
}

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
///
/// {@category Hash functions}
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

  /// `out = LPS(r)` for the 512-bit value whose lanes are [r0] .. [r7],
  /// over the tables [t].
  @pragma('vm:prefer-inline')
  @pragma('vm:unsafe:no-bounds-checks')
  static void _lps(
    Int64List t,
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
    // In range: [_compress], the only caller, passes the 2048 entries of
    // the tables and an [out] of 8 lanes; each index is a byte plus a
    // multiple of 0x100 up to 0x700.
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
      out[i] = ((t[b0] ^ t[0x100 + b1]) ^ (t[0x200 + b2] ^ t[0x300 + b3])) ^
          ((t[0x400 + b4] ^ t[0x500 + b5]) ^ (t[0x600 + b6] ^ t[0x700 + b7]));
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
  @pragma('vm:unsafe:no-bounds-checks')
  void _compress(int n) {
    // In range: [_h], [_m], [_k] and [_s] have 8 lanes, and [_ch] and [_cl]
    // 96 entries, read below j + 8 for j up to 88.
    final h = _h, m = _m, k = _k, s = _s, t = _Streebog.tables;
    int j;

    // K = LPS(h ^ N)
    _lps(t, k, h[0] ^ n, h[1], h[2], h[3], h[4], h[5], h[6], h[7]);

    // E(K, m): 12 rounds of s = LPS(s ^ K[i]), K[i + 1] = LPS(K[i] ^ C[i])
    _lps(t, s, m[0] ^ k[0], m[1] ^ k[1], m[2] ^ k[2], m[3] ^ k[3], m[4] ^ k[4],
        m[5] ^ k[5], m[6] ^ k[6], m[7] ^ k[7]);
    for (j = 0; j < 96; j += 8) {
      _lps(
        t,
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
        _lps(t, s, s[0] ^ k[0], s[1] ^ k[1], s[2] ^ k[2], s[3] ^ k[3],
            s[4] ^ k[4], s[5] ^ k[5], s[6] ^ k[6], s[7] ^ k[7]);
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
  @pragma('vm:unsafe:no-bounds-checks')
  void $update(List<int> block, [int offset = 0, bool last = false]) {
    // In range: the check leaves [offset] to [offset] + 63 inside [block],
    // and [_m] has 8 lanes.
    if (offset < 0 || offset > block.length - 64) {
      throw RangeError.range(offset, 0, block.length - 64, 'offset');
    }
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
  @pragma('vm:unsafe:no-bounds-checks')
  // In range: [$update], the only caller, leaves [i] + 7 inside [block].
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
  @pragma('vm:unsafe:no-bounds-checks')
  // In range: [$update] leaves [i] + 7 inside [block], and [$finalize]
  // passes [i] up to 56 for the 64 bytes of [buffer].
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
