// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:hashlib/src/core/block_hash.dart';
import 'package:hashlib/src/core/wipe.dart';

import 'whirlpool_tables.dart';

const List<int> _c0h = whirlpoolC0h;
const List<int> _c0l = whirlpoolC0l;
const List<int> _c1h = whirlpoolC1h;
const List<int> _c1l = whirlpoolC1l;
const List<int> _c2h = whirlpoolC2h;
const List<int> _c2l = whirlpoolC2l;
const List<int> _c3h = whirlpoolC3h;
const List<int> _c3l = whirlpoolC3l;
const List<int> _rch = whirlpoolRCh;
const List<int> _rcl = whirlpoolRCl;

/// Implementation of the Whirlpool hash function, as standardized in
/// [ISO/IEC 10118-3:2018][iso].
///
/// It uses 64-bit integer operations internally which is not supported by
/// Web VM, but a lot faster.
///
/// [iso]: https://www.iso.org/standard/67116.html
final class WhirlpoolHash extends BlockHashSink implements ChainingStateSink {
  /// The chaining state: eight 64-bit words as big-endian pairs of 32-bit
  /// halves.
  @override
  final Uint32List state = Uint32List(16);

  @override
  final int hashLength = 64;

  /// Creates a new Whirlpool sink.
  WhirlpoolHash() : super(64);

  @override
  void reset() {
    state.fillRange(0, 16, 0);
    super.reset();
  }

  @override
  void dispose() {
    wipe(state);
    super.dispose();
  }

  @override
  void $update(List<int> block, [int offset = 0, bool last = false]) {
    int m0, m1, m2, m3, m4, m5, m6, m7;
    int k0, k1, k2, k3, k4, k5, k6, k7;
    int s0, s1, s2, s3, s4, s5, s6, s7;
    int l0, l1, l2, l3, l4, l5, l6, l7;
    int x0, x1, x2, x3, x4, x5, x6, x7;

    if (block is Uint8List) {
      m0 = _word8(block, offset);
      m1 = _word8(block, offset + 8);
      m2 = _word8(block, offset + 16);
      m3 = _word8(block, offset + 24);
      m4 = _word8(block, offset + 32);
      m5 = _word8(block, offset + 40);
      m6 = _word8(block, offset + 48);
      m7 = _word8(block, offset + 56);
    } else {
      m0 = _word(block, offset);
      m1 = _word(block, offset + 8);
      m2 = _word(block, offset + 16);
      m3 = _word(block, offset + 24);
      m4 = _word(block, offset + 32);
      m5 = _word(block, offset + 40);
      m6 = _word(block, offset + 48);
      m7 = _word(block, offset + 56);
    }

    k0 = (state[0] << 32) | state[1];
    k1 = (state[2] << 32) | state[3];
    k2 = (state[4] << 32) | state[5];
    k3 = (state[6] << 32) | state[7];
    k4 = (state[8] << 32) | state[9];
    k5 = (state[10] << 32) | state[11];
    k6 = (state[12] << 32) | state[13];
    k7 = (state[14] << 32) | state[15];

    s0 = m0 ^ k0;
    s1 = m1 ^ k1;
    s2 = m2 ^ k2;
    s3 = m3 ^ k3;
    s4 = m4 ^ k4;
    s5 = m5 ^ k5;
    s6 = m6 ^ k6;
    s7 = m7 ^ k7;

    for (int r = 0; r < 10; r++) {
      // the key schedule: K = rho[c(r)](K)
      x0 = k0 >>> 56;
      x1 = (k7 >>> 48) & 0xFF;
      x2 = (k6 >>> 40) & 0xFF;
      x3 = (k5 >>> 32) & 0xFF;
      x4 = (k4 >>> 24) & 0xFF;
      x5 = (k3 >>> 16) & 0xFF;
      x6 = (k2 >>> 8) & 0xFF;
      x7 = k1 & 0xFF;
      l0 = ((_c0h[x0] ^
                  _c1h[x1] ^
                  _c2h[x2] ^
                  _c3h[x3] ^
                  _c0l[x4] ^
                  _c1l[x5] ^
                  _c2l[x6] ^
                  _c3l[x7] ^
                  _rch[r]) <<
              32) |
          (_c0l[x0] ^
              _c1l[x1] ^
              _c2l[x2] ^
              _c3l[x3] ^
              _c0h[x4] ^
              _c1h[x5] ^
              _c2h[x6] ^
              _c3h[x7] ^
              _rcl[r]);
      x0 = k1 >>> 56;
      x1 = (k0 >>> 48) & 0xFF;
      x2 = (k7 >>> 40) & 0xFF;
      x3 = (k6 >>> 32) & 0xFF;
      x4 = (k5 >>> 24) & 0xFF;
      x5 = (k4 >>> 16) & 0xFF;
      x6 = (k3 >>> 8) & 0xFF;
      x7 = k2 & 0xFF;
      l1 = ((_c0h[x0] ^
                  _c1h[x1] ^
                  _c2h[x2] ^
                  _c3h[x3] ^
                  _c0l[x4] ^
                  _c1l[x5] ^
                  _c2l[x6] ^
                  _c3l[x7]) <<
              32) |
          (_c0l[x0] ^
              _c1l[x1] ^
              _c2l[x2] ^
              _c3l[x3] ^
              _c0h[x4] ^
              _c1h[x5] ^
              _c2h[x6] ^
              _c3h[x7]);
      x0 = k2 >>> 56;
      x1 = (k1 >>> 48) & 0xFF;
      x2 = (k0 >>> 40) & 0xFF;
      x3 = (k7 >>> 32) & 0xFF;
      x4 = (k6 >>> 24) & 0xFF;
      x5 = (k5 >>> 16) & 0xFF;
      x6 = (k4 >>> 8) & 0xFF;
      x7 = k3 & 0xFF;
      l2 = ((_c0h[x0] ^
                  _c1h[x1] ^
                  _c2h[x2] ^
                  _c3h[x3] ^
                  _c0l[x4] ^
                  _c1l[x5] ^
                  _c2l[x6] ^
                  _c3l[x7]) <<
              32) |
          (_c0l[x0] ^
              _c1l[x1] ^
              _c2l[x2] ^
              _c3l[x3] ^
              _c0h[x4] ^
              _c1h[x5] ^
              _c2h[x6] ^
              _c3h[x7]);
      x0 = k3 >>> 56;
      x1 = (k2 >>> 48) & 0xFF;
      x2 = (k1 >>> 40) & 0xFF;
      x3 = (k0 >>> 32) & 0xFF;
      x4 = (k7 >>> 24) & 0xFF;
      x5 = (k6 >>> 16) & 0xFF;
      x6 = (k5 >>> 8) & 0xFF;
      x7 = k4 & 0xFF;
      l3 = ((_c0h[x0] ^
                  _c1h[x1] ^
                  _c2h[x2] ^
                  _c3h[x3] ^
                  _c0l[x4] ^
                  _c1l[x5] ^
                  _c2l[x6] ^
                  _c3l[x7]) <<
              32) |
          (_c0l[x0] ^
              _c1l[x1] ^
              _c2l[x2] ^
              _c3l[x3] ^
              _c0h[x4] ^
              _c1h[x5] ^
              _c2h[x6] ^
              _c3h[x7]);
      x0 = k4 >>> 56;
      x1 = (k3 >>> 48) & 0xFF;
      x2 = (k2 >>> 40) & 0xFF;
      x3 = (k1 >>> 32) & 0xFF;
      x4 = (k0 >>> 24) & 0xFF;
      x5 = (k7 >>> 16) & 0xFF;
      x6 = (k6 >>> 8) & 0xFF;
      x7 = k5 & 0xFF;
      l4 = ((_c0h[x0] ^
                  _c1h[x1] ^
                  _c2h[x2] ^
                  _c3h[x3] ^
                  _c0l[x4] ^
                  _c1l[x5] ^
                  _c2l[x6] ^
                  _c3l[x7]) <<
              32) |
          (_c0l[x0] ^
              _c1l[x1] ^
              _c2l[x2] ^
              _c3l[x3] ^
              _c0h[x4] ^
              _c1h[x5] ^
              _c2h[x6] ^
              _c3h[x7]);
      x0 = k5 >>> 56;
      x1 = (k4 >>> 48) & 0xFF;
      x2 = (k3 >>> 40) & 0xFF;
      x3 = (k2 >>> 32) & 0xFF;
      x4 = (k1 >>> 24) & 0xFF;
      x5 = (k0 >>> 16) & 0xFF;
      x6 = (k7 >>> 8) & 0xFF;
      x7 = k6 & 0xFF;
      l5 = ((_c0h[x0] ^
                  _c1h[x1] ^
                  _c2h[x2] ^
                  _c3h[x3] ^
                  _c0l[x4] ^
                  _c1l[x5] ^
                  _c2l[x6] ^
                  _c3l[x7]) <<
              32) |
          (_c0l[x0] ^
              _c1l[x1] ^
              _c2l[x2] ^
              _c3l[x3] ^
              _c0h[x4] ^
              _c1h[x5] ^
              _c2h[x6] ^
              _c3h[x7]);
      x0 = k6 >>> 56;
      x1 = (k5 >>> 48) & 0xFF;
      x2 = (k4 >>> 40) & 0xFF;
      x3 = (k3 >>> 32) & 0xFF;
      x4 = (k2 >>> 24) & 0xFF;
      x5 = (k1 >>> 16) & 0xFF;
      x6 = (k0 >>> 8) & 0xFF;
      x7 = k7 & 0xFF;
      l6 = ((_c0h[x0] ^
                  _c1h[x1] ^
                  _c2h[x2] ^
                  _c3h[x3] ^
                  _c0l[x4] ^
                  _c1l[x5] ^
                  _c2l[x6] ^
                  _c3l[x7]) <<
              32) |
          (_c0l[x0] ^
              _c1l[x1] ^
              _c2l[x2] ^
              _c3l[x3] ^
              _c0h[x4] ^
              _c1h[x5] ^
              _c2h[x6] ^
              _c3h[x7]);
      x0 = k7 >>> 56;
      x1 = (k6 >>> 48) & 0xFF;
      x2 = (k5 >>> 40) & 0xFF;
      x3 = (k4 >>> 32) & 0xFF;
      x4 = (k3 >>> 24) & 0xFF;
      x5 = (k2 >>> 16) & 0xFF;
      x6 = (k1 >>> 8) & 0xFF;
      x7 = k0 & 0xFF;
      l7 = ((_c0h[x0] ^
                  _c1h[x1] ^
                  _c2h[x2] ^
                  _c3h[x3] ^
                  _c0l[x4] ^
                  _c1l[x5] ^
                  _c2l[x6] ^
                  _c3l[x7]) <<
              32) |
          (_c0l[x0] ^
              _c1l[x1] ^
              _c2l[x2] ^
              _c3l[x3] ^
              _c0h[x4] ^
              _c1h[x5] ^
              _c2h[x6] ^
              _c3h[x7]);
      k0 = l0;
      k1 = l1;
      k2 = l2;
      k3 = l3;
      k4 = l4;
      k5 = l5;
      k6 = l6;
      k7 = l7;

      // the state: S = rho[K](S)
      x0 = s0 >>> 56;
      x1 = (s7 >>> 48) & 0xFF;
      x2 = (s6 >>> 40) & 0xFF;
      x3 = (s5 >>> 32) & 0xFF;
      x4 = (s4 >>> 24) & 0xFF;
      x5 = (s3 >>> 16) & 0xFF;
      x6 = (s2 >>> 8) & 0xFF;
      x7 = s1 & 0xFF;
      l0 = k0 ^
          (((_c0h[x0] ^
                      _c1h[x1] ^
                      _c2h[x2] ^
                      _c3h[x3] ^
                      _c0l[x4] ^
                      _c1l[x5] ^
                      _c2l[x6] ^
                      _c3l[x7]) <<
                  32) |
              (_c0l[x0] ^
                  _c1l[x1] ^
                  _c2l[x2] ^
                  _c3l[x3] ^
                  _c0h[x4] ^
                  _c1h[x5] ^
                  _c2h[x6] ^
                  _c3h[x7]));
      x0 = s1 >>> 56;
      x1 = (s0 >>> 48) & 0xFF;
      x2 = (s7 >>> 40) & 0xFF;
      x3 = (s6 >>> 32) & 0xFF;
      x4 = (s5 >>> 24) & 0xFF;
      x5 = (s4 >>> 16) & 0xFF;
      x6 = (s3 >>> 8) & 0xFF;
      x7 = s2 & 0xFF;
      l1 = k1 ^
          (((_c0h[x0] ^
                      _c1h[x1] ^
                      _c2h[x2] ^
                      _c3h[x3] ^
                      _c0l[x4] ^
                      _c1l[x5] ^
                      _c2l[x6] ^
                      _c3l[x7]) <<
                  32) |
              (_c0l[x0] ^
                  _c1l[x1] ^
                  _c2l[x2] ^
                  _c3l[x3] ^
                  _c0h[x4] ^
                  _c1h[x5] ^
                  _c2h[x6] ^
                  _c3h[x7]));
      x0 = s2 >>> 56;
      x1 = (s1 >>> 48) & 0xFF;
      x2 = (s0 >>> 40) & 0xFF;
      x3 = (s7 >>> 32) & 0xFF;
      x4 = (s6 >>> 24) & 0xFF;
      x5 = (s5 >>> 16) & 0xFF;
      x6 = (s4 >>> 8) & 0xFF;
      x7 = s3 & 0xFF;
      l2 = k2 ^
          (((_c0h[x0] ^
                      _c1h[x1] ^
                      _c2h[x2] ^
                      _c3h[x3] ^
                      _c0l[x4] ^
                      _c1l[x5] ^
                      _c2l[x6] ^
                      _c3l[x7]) <<
                  32) |
              (_c0l[x0] ^
                  _c1l[x1] ^
                  _c2l[x2] ^
                  _c3l[x3] ^
                  _c0h[x4] ^
                  _c1h[x5] ^
                  _c2h[x6] ^
                  _c3h[x7]));
      x0 = s3 >>> 56;
      x1 = (s2 >>> 48) & 0xFF;
      x2 = (s1 >>> 40) & 0xFF;
      x3 = (s0 >>> 32) & 0xFF;
      x4 = (s7 >>> 24) & 0xFF;
      x5 = (s6 >>> 16) & 0xFF;
      x6 = (s5 >>> 8) & 0xFF;
      x7 = s4 & 0xFF;
      l3 = k3 ^
          (((_c0h[x0] ^
                      _c1h[x1] ^
                      _c2h[x2] ^
                      _c3h[x3] ^
                      _c0l[x4] ^
                      _c1l[x5] ^
                      _c2l[x6] ^
                      _c3l[x7]) <<
                  32) |
              (_c0l[x0] ^
                  _c1l[x1] ^
                  _c2l[x2] ^
                  _c3l[x3] ^
                  _c0h[x4] ^
                  _c1h[x5] ^
                  _c2h[x6] ^
                  _c3h[x7]));
      x0 = s4 >>> 56;
      x1 = (s3 >>> 48) & 0xFF;
      x2 = (s2 >>> 40) & 0xFF;
      x3 = (s1 >>> 32) & 0xFF;
      x4 = (s0 >>> 24) & 0xFF;
      x5 = (s7 >>> 16) & 0xFF;
      x6 = (s6 >>> 8) & 0xFF;
      x7 = s5 & 0xFF;
      l4 = k4 ^
          (((_c0h[x0] ^
                      _c1h[x1] ^
                      _c2h[x2] ^
                      _c3h[x3] ^
                      _c0l[x4] ^
                      _c1l[x5] ^
                      _c2l[x6] ^
                      _c3l[x7]) <<
                  32) |
              (_c0l[x0] ^
                  _c1l[x1] ^
                  _c2l[x2] ^
                  _c3l[x3] ^
                  _c0h[x4] ^
                  _c1h[x5] ^
                  _c2h[x6] ^
                  _c3h[x7]));
      x0 = s5 >>> 56;
      x1 = (s4 >>> 48) & 0xFF;
      x2 = (s3 >>> 40) & 0xFF;
      x3 = (s2 >>> 32) & 0xFF;
      x4 = (s1 >>> 24) & 0xFF;
      x5 = (s0 >>> 16) & 0xFF;
      x6 = (s7 >>> 8) & 0xFF;
      x7 = s6 & 0xFF;
      l5 = k5 ^
          (((_c0h[x0] ^
                      _c1h[x1] ^
                      _c2h[x2] ^
                      _c3h[x3] ^
                      _c0l[x4] ^
                      _c1l[x5] ^
                      _c2l[x6] ^
                      _c3l[x7]) <<
                  32) |
              (_c0l[x0] ^
                  _c1l[x1] ^
                  _c2l[x2] ^
                  _c3l[x3] ^
                  _c0h[x4] ^
                  _c1h[x5] ^
                  _c2h[x6] ^
                  _c3h[x7]));
      x0 = s6 >>> 56;
      x1 = (s5 >>> 48) & 0xFF;
      x2 = (s4 >>> 40) & 0xFF;
      x3 = (s3 >>> 32) & 0xFF;
      x4 = (s2 >>> 24) & 0xFF;
      x5 = (s1 >>> 16) & 0xFF;
      x6 = (s0 >>> 8) & 0xFF;
      x7 = s7 & 0xFF;
      l6 = k6 ^
          (((_c0h[x0] ^
                      _c1h[x1] ^
                      _c2h[x2] ^
                      _c3h[x3] ^
                      _c0l[x4] ^
                      _c1l[x5] ^
                      _c2l[x6] ^
                      _c3l[x7]) <<
                  32) |
              (_c0l[x0] ^
                  _c1l[x1] ^
                  _c2l[x2] ^
                  _c3l[x3] ^
                  _c0h[x4] ^
                  _c1h[x5] ^
                  _c2h[x6] ^
                  _c3h[x7]));
      x0 = s7 >>> 56;
      x1 = (s6 >>> 48) & 0xFF;
      x2 = (s5 >>> 40) & 0xFF;
      x3 = (s4 >>> 32) & 0xFF;
      x4 = (s3 >>> 24) & 0xFF;
      x5 = (s2 >>> 16) & 0xFF;
      x6 = (s1 >>> 8) & 0xFF;
      x7 = s0 & 0xFF;
      l7 = k7 ^
          (((_c0h[x0] ^
                      _c1h[x1] ^
                      _c2h[x2] ^
                      _c3h[x3] ^
                      _c0l[x4] ^
                      _c1l[x5] ^
                      _c2l[x6] ^
                      _c3l[x7]) <<
                  32) |
              (_c0l[x0] ^
                  _c1l[x1] ^
                  _c2l[x2] ^
                  _c3l[x3] ^
                  _c0h[x4] ^
                  _c1h[x5] ^
                  _c2h[x6] ^
                  _c3h[x7]));
      s0 = l0;
      s1 = l1;
      s2 = l2;
      s3 = l3;
      s4 = l4;
      s5 = l5;
      s6 = l6;
      s7 = l7;
    }

    // Miyaguchi-Preneel: H = W[H](m) ^ H ^ m
    _store(0, s0 ^ m0);
    _store(2, s1 ^ m1);
    _store(4, s2 ^ m2);
    _store(6, s3 ^ m3);
    _store(8, s4 ^ m4);
    _store(10, s5 ^ m5);
    _store(12, s6 ^ m6);
    _store(14, s7 ^ m7);
  }

  /// Reads the big-endian 64-bit word at [i] of [block].
  @pragma('vm:prefer-inline')
  static int _word(List<int> block, int i) =>
      ((block[i] & 0xFF) << 56) |
      ((block[i + 1] & 0xFF) << 48) |
      ((block[i + 2] & 0xFF) << 40) |
      ((block[i + 3] & 0xFF) << 32) |
      ((block[i + 4] & 0xFF) << 24) |
      ((block[i + 5] & 0xFF) << 16) |
      ((block[i + 6] & 0xFF) << 8) |
      (block[i + 7] & 0xFF);

  /// Reads the big-endian 64-bit word at [i] of [block], whose values are
  /// bytes already.
  @pragma('vm:prefer-inline')
  static int _word8(Uint8List block, int i) =>
      (block[i] << 56) |
      (block[i + 1] << 48) |
      (block[i + 2] << 40) |
      (block[i + 3] << 32) |
      (block[i + 4] << 24) |
      (block[i + 5] << 16) |
      (block[i + 6] << 8) |
      block[i + 7];

  /// XORs the 64-bit [value] into the chaining word at [i] of [state].
  @pragma('vm:prefer-inline')
  void _store(int i, int value) {
    state[i] ^= value >>> 32;
    state[i + 1] ^= value;
  }

  @override
  Uint8List $finalize() {
    // Adding the signature byte
    buffer[pos++] = 0x80;

    // If no more space left in buffer for the 256-bit message length
    if (pos > 32) {
      for (; pos < 64; pos++) {
        buffer[pos] = 0;
      }
      $update(buffer);
      pos = 0;
    }

    // Fill remaining buffer: all but the last 64 bits of the length are zero
    for (; pos < 56; pos++) {
      buffer[pos] = 0;
    }

    // Append original message length in bits to message
    int hi = messageLength ~/ 0x20000000;
    int lo = (messageLength & 0x1FFFFFFF) << 3;
    buffer[56] = hi >>> 24;
    buffer[57] = hi >>> 16;
    buffer[58] = hi >>> 8;
    buffer[59] = hi;
    buffer[60] = lo >>> 24;
    buffer[61] = lo >>> 16;
    buffer[62] = lo >>> 8;
    buffer[63] = lo;

    // Update with the final block
    $update(buffer);

    // Convert the state to 8-bit byte array
    var bytes = Uint8List(hashLength);
    for (int j = 0, i = 0; j < hashLength; i++, j += 4) {
      bytes[j] = state[i] >>> 24;
      bytes[j + 1] = state[i] >>> 16;
      bytes[j + 2] = state[i] >>> 8;
      bytes[j + 3] = state[i];
    }
    return bytes;
  }
}
