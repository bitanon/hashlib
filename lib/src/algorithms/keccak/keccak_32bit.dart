// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:hashlib/src/core/block_hash.dart';
import 'package:hashlib/src/core/uint64.dart';

// 200-bit round constants iota mapping [little endian]
const _rc = <int>[
  0x00000001, 0x00000000, //
  0x00008082, 0x00000000,
  0x0000808a, 0x80000000,
  0x80008000, 0x80000000,
  0x0000808b, 0x00000000,
  0x80000001, 0x00000000,
  0x80008081, 0x80000000,
  0x00008009, 0x80000000,
  0x0000008a, 0x00000000,
  0x00000088, 0x00000000,
  0x80008009, 0x00000000,
  0x8000000a, 0x00000000,
  0x8000808b, 0x00000000,
  0x0000008b, 0x80000000,
  0x00008089, 0x80000000,
  0x00008003, 0x80000000,
  0x00008002, 0x80000000,
  0x00000080, 0x80000000,
  0x0000800a, 0x00000000,
  0x8000000a, 0x80000000,
  0x80008081, 0x80000000,
  0x00008080, 0x80000000,
  0x80000001, 0x00000000,
  0x80008008, 0x80000000,
];

// Rho rotation offsets, indexed by lane `x + 5y`
const _rho = <int>[
  0, 1, 62, 28, 27, //
  36, 44, 6, 55, 20,
  3, 10, 43, 25, 39,
  41, 45, 15, 21, 8,
  18, 2, 61, 56, 14,
];

// Pi destination of lane `x + 5y`: `y + 5 * ((2x + 3y) % 5)`
const _pi = <int>[
  0, 10, 20, 5, 15, //
  16, 1, 11, 21, 6,
  7, 17, 2, 12, 22,
  23, 8, 18, 3, 13,
  14, 24, 9, 19, 4,
];

/// This is an implementation of Keccak-f\[1600\] derived from
/// [FIPS-202 SHA-3 Standard][fips202] published by NIST.
///
/// Followed the optimizations in [PyCryptodome's implementation][keccak].
/// Special thanks to [tiny_sha3] for readable code and test cases.
///
/// It uses 32-bit integers to accommodate 64-bit integer operations, designed
/// specially to be supported by Web VM. It is albeit slower than the native
/// implementation. Every 64-bit lane is held in a [Uint64] register while the
/// permutation runs.
///
/// [fips202]: https://csrc.nist.gov/publications/detail/fips/202/final
/// [keccak]: https://github.com/Legrandin/pycryptodome/blob/master/src/keccak.c
/// [tiny_sha3]: https://github.com/mjosaarinen/tiny_sha3/blob/master/sha3.c
class KeccakHash extends BlockHashSink {
  /// Half the capacity in bytes: the rate is `200 - 2 * stateSize`.
  final int stateSize;

  /// The domain-separation byte appended before the final padding.
  final int paddingByte;

  /// The 1600-bit state as 32-bit words.
  late final Uint32List state = sbuffer;

  final List<Uint64> _a = List<Uint64>.generate(25, (_) => Uint64());
  final List<Uint64> _b = List<Uint64>.generate(25, (_) => Uint64());
  final List<Uint64> _c = List<Uint64>.generate(5, (_) => Uint64());
  final Uint64 _d = Uint64();

  @override
  final int hashLength;

  /// Creates a Keccak sink.
  ///
  /// Parameters:
  /// - [stateSize] is half the capacity in bytes, `(200 - rate) / 2`.
  /// - [paddingByte] is the domain-separation byte.
  /// - [outputSize] is the digest length in bytes; it defaults to [stateSize].
  KeccakHash({
    required this.stateSize,
    required this.paddingByte,
    int? outputSize, // equals to state size if not provided
  })  : assert(stateSize >= 0 && stateSize < 100,
            'The state size must be between 0 and 99'),
        hashLength = outputSize ?? stateSize,
        super(
          200 - (stateSize << 1), // rate as blockLength
          bufferLength: 200, // 1600-bit state as buffer
        );

  @override
  void reset() {
    buffer.fillRange(0, buffer.length, 0);
    super.reset();
  }

  @override
  void dispose() {
    for (final x in _a) {
      x.set(0, 0);
    }
    for (final x in _b) {
      x.set(0, 0);
    }
    for (final x in _c) {
      x.set(0, 0);
    }
    _d.set(0, 0);
    super.dispose();
  }

  @override
  void $process(List<int> chunk, int start, int end) {
    for (; start < end; start++, pos++) {
      if (pos == blockLength) {
        $update();
        pos = 0;
      }
      buffer[pos] ^= chunk[start];
    }
    if (pos == blockLength) {
      $update(buffer);
      pos = 0;
    }
  }

  @override
  void $update([List<int>? block, int offset = 0, bool last = false]) {
    int i, r, x, y;
    Uint64 t, u, v;
    final a = _a, b = _b, c = _c, d = _d;
    final s = state;

    // Load the state (little-endian: low word first)
    for (i = 0; i < 25; i++) {
      a[i].set(s[(i << 1) + 1], s[i << 1]);
    }

    for (r = 0; r < _rc.length; r += 2) {
      // ---- Theta parity ----
      for (x = 0; x < 5; x++) {
        c[x].set(
          a[x].hi ^ a[x + 5].hi ^ a[x + 10].hi ^ a[x + 15].hi ^ a[x + 20].hi,
          a[x].lo ^ a[x + 5].lo ^ a[x + 10].lo ^ a[x + 15].lo ^ a[x + 20].lo,
        );
      }

      // ---- Theta + Rho + Pi ----
      for (x = 0; x < 5; x++) {
        // d = c[x - 1] ^ rotl(c[x + 1], 1)
        d
          ..copy(c[x == 4 ? 0 : x + 1])
          ..rotl(1)
          ..xor(c[x == 0 ? 4 : x - 1]);
        for (i = x; i < 25; i += 5) {
          // b[pi[i]] = rotl(a[i] ^ d, rho[i])
          t = b[_pi[i]]
            ..copy(a[i])
            ..xor(d);
          if (i != 0) t.rotl(_rho[i]);
        }
      }

      // ---- Chi ----
      for (y = 0; y < 25; y += 5) {
        for (x = 0; x < 5; x++) {
          // a[x] = b[x] ^ (~b[x + 1] & b[x + 2])
          t = b[y + x];
          u = b[y + (x + 1) % 5];
          v = b[y + (x + 2) % 5];
          a[y + x].set(
            t.hi ^ (~u.hi & v.hi & 0xFFFFFFFF),
            t.lo ^ (~u.lo & v.lo & 0xFFFFFFFF),
          );
        }
      }

      // ---- Iota ----
      a[0].xorParts(_rc[r + 1], _rc[r]);
    }

    // Store the state back
    for (i = 0; i < 25; i++) {
      s[i << 1] = a[i].lo;
      s[(i << 1) + 1] = a[i].hi;
    }
  }

  @override
  Uint8List $finalize() {
    // Setting the signature bytes
    buffer[pos] ^= paddingByte;
    buffer[blockLength - 1] ^= 0x80;
    $update();

    if (hashLength <= stateSize) {
      return buffer.sublist(0, hashLength);
    }

    // sponge construction
    var bytes = Uint8List(hashLength);
    for (int i = 0, j = 0; i < hashLength; i++, j++) {
      if (j == blockLength) {
        $update();
        j = 0;
      }
      bytes[i] = buffer[j];
    }
    return bytes;
  }
}
