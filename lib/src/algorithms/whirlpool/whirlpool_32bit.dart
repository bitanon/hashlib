// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:hashlib/src/core/block_hash.dart';
import 'package:hashlib/src/core/wipe.dart';
import 'package:hashlib/src/core/uint64.dart';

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
/// It uses 32-bit integers to accommodate 64-bit integer operations, designed
/// specially to be supported by Web VM. It is albeit slower than the native
/// implementation. Every 64-bit word is held in a [Uint64] register.
///
/// [iso]: https://www.iso.org/standard/67116.html
///
/// {@category Hash functions}
final class WhirlpoolHash extends BlockHashSink implements ChainingStateSink {
  /// The chaining state: eight 64-bit words as big-endian pairs of 32-bit
  /// halves.
  @override
  final Uint32List state = Uint32List(16);

  @override
  final int hashLength = 64;

  final List<Uint64> _m = List<Uint64>.generate(8, (_) => Uint64());
  final List<Uint64> _k = List<Uint64>.generate(8, (_) => Uint64());
  final List<Uint64> _s = List<Uint64>.generate(8, (_) => Uint64());
  final List<Uint64> _l = List<Uint64>.generate(8, (_) => Uint64());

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
    for (final x in [..._m, ..._k, ..._s, ..._l]) {
      x.set(0, 0);
    }
    super.dispose();
  }

  /// One round function rho: `dst[i] = XOR of Ct[byte t of src[i - t]]`,
  /// followed by `^ key[i]` when [key] is given.
  ///
  /// C4..C7 are C0..C3 with the 32-bit halves swapped.
  @pragma('vm:prefer-inline')
  static void _rho(List<Uint64> src, List<Uint64> dst, List<Uint64>? key) {
    int x0, x1, x2, x3, x4, x5, x6, x7, hi, lo;
    for (int i = 0; i < 8; i++) {
      x0 = src[i].hi >>> 24;
      x1 = (src[(i - 1) & 7].hi >>> 16) & 0xFF;
      x2 = (src[(i - 2) & 7].hi >>> 8) & 0xFF;
      x3 = src[(i - 3) & 7].hi & 0xFF;
      x4 = src[(i - 4) & 7].lo >>> 24;
      x5 = (src[(i - 5) & 7].lo >>> 16) & 0xFF;
      x6 = (src[(i - 6) & 7].lo >>> 8) & 0xFF;
      x7 = src[(i - 7) & 7].lo & 0xFF;
      hi = _c0h[x0] ^
          _c1h[x1] ^
          _c2h[x2] ^
          _c3h[x3] ^
          _c0l[x4] ^
          _c1l[x5] ^
          _c2l[x6] ^
          _c3l[x7];
      lo = _c0l[x0] ^
          _c1l[x1] ^
          _c2l[x2] ^
          _c3l[x3] ^
          _c0h[x4] ^
          _c1h[x5] ^
          _c2h[x6] ^
          _c3h[x7];
      if (key != null) {
        hi ^= key[i].hi;
        lo ^= key[i].lo;
      }
      dst[i].set(hi, lo);
    }
  }

  @override
  void $update(List<int> block, [int offset = 0, bool last = false]) {
    // the same check as the VM copy, which reads [block] without bounds
    // checks
    if (offset < 0 || offset > block.length - 64) {
      throw RangeError.range(offset, 0, block.length - 64, 'offset');
    }
    final m = _m;
    // every block sets k and s before reading them, so the three lists can
    // trade places freely
    List<Uint64> k = _k, s = _s, l = _l, t;
    for (int i = 0, j = offset; i < 8; i++, j += 8) {
      m[i].set(
        ((block[j] & 0xFF) << 24) |
            ((block[j + 1] & 0xFF) << 16) |
            ((block[j + 2] & 0xFF) << 8) |
            (block[j + 3] & 0xFF),
        ((block[j + 4] & 0xFF) << 24) |
            ((block[j + 5] & 0xFF) << 16) |
            ((block[j + 6] & 0xFF) << 8) |
            (block[j + 7] & 0xFF),
      );
      k[i].set(state[i << 1], state[(i << 1) + 1]);
      s[i].set(m[i].hi ^ k[i].hi, m[i].lo ^ k[i].lo);
    }

    for (int r = 0; r < 10; r++) {
      // the key schedule: K = rho[c(r)](K)
      _rho(k, l, null);
      l[0].set(l[0].hi ^ _rch[r], l[0].lo ^ _rcl[r]);
      t = k;
      k = l;
      l = t;

      // the state: S = rho[K](S)
      _rho(s, l, k);
      t = s;
      s = l;
      l = t;
    }

    // Miyaguchi-Preneel: H = W[H](m) ^ H ^ m
    for (int i = 0; i < 8; i++) {
      state[i << 1] ^= s[i].hi ^ m[i].hi;
      state[(i << 1) + 1] ^= s[i].lo ^ m[i].lo;
    }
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
