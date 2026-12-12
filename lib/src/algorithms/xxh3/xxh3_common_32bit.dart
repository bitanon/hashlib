// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:hashlib/src/core/uint64.dart';
import 'package:hashlib/src/core/block_hash.dart';

/// The stripe length in bytes.
const int stripeLen = 64;

/// The longest input hashed without the striped loop.
const int midsizeMax = 240;

/// The shortest secret accepted.
const int minSecretSize = 136;

/// The first 32-bit xxHash prime.
const int prime32_1 = 0x9E3779B1;

/// The second 32-bit xxHash prime.
const int prime32_2 = 0x85EBCA77;

/// The third 32-bit xxHash prime.
const int prime32_3 = 0xC2B2AE3D;
// prime64_1 = 0x9E3779B185EBCA87
/// The high and low halves of `prime64_1 = 0x9E3779B185EBCA87`.
const int p1h = 0x9E3779B1, p1l = 0x85EBCA87;
// prime64_2 = 0xC2B2AE3D27D4EB4F
/// The high and low halves of `prime64_2 = 0xC2B2AE3D27D4EB4F`.
const int p2h = 0xC2B2AE3D, p2l = 0x27D4EB4F;
// prime64_3 = 0x165667B19E3779F9
/// The high and low halves of `prime64_3 = 0x165667B19E3779F9`.
const int p3h = 0x165667B1, p3l = 0x9E3779F9;
// prime64_4 = 0x85EBCA77C2B2AE63
/// The high and low halves of `prime64_4 = 0x85EBCA77C2B2AE63`.
const int p4h = 0x85EBCA77, p4l = 0xC2B2AE63;
// prime64_5 = 0x27D4EB2F165667C5
/// The high and low halves of `prime64_5 = 0x27D4EB2F165667C5`.
const int p5h = 0x27D4EB2F, p5l = 0x165667C5;

// Pseudorandom secret taken directly from FARSH (little-endian)
/// The default secret, taken from FARSH (little-endian).
const List<int> kSecret = <int>[
  0xb8, 0xfe, 0x6c, 0x39, 0x23, 0xa4, 0x4b, 0xbe, 0x7c, 0x01, 0x81, 0x2c, //
  0xf7, 0x21, 0xad, 0x1c, 0xde, 0xd4, 0x6d, 0xe9, 0x83, 0x90, 0x97, 0xdb,
  0x72, 0x40, 0xa4, 0xa4, 0xb7, 0xb3, 0x67, 0x1f, 0xcb, 0x79, 0xe6, 0x4e,
  0xcc, 0xc0, 0xe5, 0x78, 0x82, 0x5a, 0xd0, 0x7d, 0xcc, 0xff, 0x72, 0x21,
  0xb8, 0x08, 0x46, 0x74, 0xf7, 0x43, 0x24, 0x8e, 0xe0, 0x35, 0x90, 0xe6,
  0x81, 0x3a, 0x26, 0x4c, 0x3c, 0x28, 0x52, 0xbb, 0x91, 0xc3, 0x00, 0xcb,
  0x88, 0xd0, 0x65, 0x8b, 0x1b, 0x53, 0x2e, 0xa3, 0x71, 0x64, 0x48, 0x97,
  0xa2, 0x0d, 0xf9, 0x4e, 0x38, 0x19, 0xef, 0x46, 0xa9, 0xde, 0xac, 0xd8,
  0xa8, 0xfa, 0x76, 0x3f, 0xe3, 0x9c, 0x34, 0x3f, 0xf9, 0xdc, 0xbb, 0xc7,
  0xc7, 0x0b, 0x4f, 0x1d, 0x8a, 0x51, 0xe0, 0x4b, 0xcd, 0xb4, 0x59, 0x31,
  0xc8, 0x9f, 0x7e, 0xc9, 0xd9, 0x78, 0x73, 0x64, 0xea, 0xc5, 0xac, 0x83,
  0x34, 0xd3, 0xeb, 0xc3, 0xc5, 0x81, 0xa0, 0xff, 0xfa, 0x13, 0x63, 0xeb,
  0x17, 0x0d, 0xdd, 0x51, 0xb7, 0xf0, 0xda, 0x49, 0xd3, 0x16, 0x55, 0x26,
  0x29, 0xd4, 0x68, 0x9e, 0x2b, 0x16, 0xbe, 0x58, 0x7d, 0x47, 0xa1, 0xfc,
  0x8f, 0xf8, 0xb8, 0xd1, 0x7a, 0xd0, 0x31, 0xce, 0x45, 0xcb, 0x3a, 0x8f,
  0x95, 0x16, 0x04, 0x28, 0xaf, 0xd7, 0xfb, 0xca, 0xbb, 0x4b, 0x40, 0x7e,
];

/// The default secret, shared by every unseeded sink: they never write it.
final Uint8List kSecretBytes = Uint8List.fromList(kSecret);

/// The default secret, ready to be read with [Uint64.read].
final ByteData kSecretBD = kSecretBytes.buffer.asByteData();

/// Derives the secret for a non-zero [seed]: even 64-bit lanes get the seed
/// added, odd lanes get it subtracted.
Uint8List deriveSecret(Uint64 seed) {
  final secret = Uint8List.fromList(kSecret);
  final bd = secret.buffer.asByteData();
  final v = Uint64();
  for (int i = 0; i < secret.length; i += 8) {
    v.read(bd, i);
    if ((i & 8) == 0) {
      v.add(seed);
    } else {
      v.sub(seed);
    }
    bd.setUint32(i, v.lo, Endian.little);
    bd.setUint32(i + 4, v.hi, Endian.little);
  }
  return secret;
}

/// Validates and copies a user-supplied secret.
Uint8List copySecret(List<int> secret) {
  final key = Uint8List.fromList(secret);
  if (key.lengthInBytes < minSecretSize) {
    throw ArgumentError('The secret length must be at least $minSecretSize');
  }
  return key;
}

/// The parts shared by the 64-bit and 128-bit XXH3 sinks on platforms
/// without 64-bit integers (the web). It mirrors the 64-bit implementations
/// in `xxh3_64_64bit.dart` and `xxh3_128_64bit.dart` operation by operation.
abstract class XXH3SinkBase32 extends BlockHashSink {
  /// The seed of this hash.
  final int seed;

  /// The number of stripes in one block: `(secret length - 64) / 8`.
  final int rounds;

  /// The secret used to scramble the input.
  final Uint8List secret;

  /// The [seed] as a [Uint64].
  final Uint64 seed64;

  /// The [secret] viewed as [ByteData], for unaligned reads.
  late final ByteData secretBD = secret.buffer.asByteData();

  /// The eight 64-bit accumulators.
  final List<Uint64> acc = List<Uint64>.generate(8, (_) => Uint64());

  // scratch registers
  /// A scratch register.
  final Uint64 v = Uint64();

  /// A scratch register.
  final Uint64 s = Uint64();

  /// A scratch register.
  final Uint64 t1 = Uint64();

  /// A scratch register.
  final Uint64 t2 = Uint64();

  /// A scratch register.
  final Uint64 t3 = Uint64();

  /// Creates a sink over [secret], remembering [seed].
  XXH3SinkBase32(this.seed, this.secret)
      : seed64 = Uint64.of(seed),
        rounds = (secret.lengthInBytes - stripeLen) >>> 3,
        super((secret.lengthInBytes - stripeLen) >>> 3 << 6) {
    reset();
  }

  @override
  void reset() {
    acc[0].set(0, prime32_3);
    acc[1].set(p1h, p1l);
    acc[2].set(p2h, p2l);
    acc[3].set(p3h, p3l);
    acc[4].set(p4h, p4l);
    acc[5].set(0, prime32_2);
    acc[6].set(p5h, p5l);
    acc[7].set(0, prime32_1);
    super.reset();
  }

  @override
  void dispose() {
    for (final x in acc) {
      x.set(0, 0);
    }
    v.set(0, 0);
    s.set(0, 0);
    t1.set(0, 0);
    t2.set(0, 0);
    t3.set(0, 0);
    super.dispose();
  }

  @override
  void $process(List<int> chunk, int start, int end) {
    messageLength += end - start;
    for (; start < end; start++, pos++) {
      if (pos == blockLength) {
        $update();
        pos = 0;
      }
      buffer[pos] = chunk[start];
    }
  }

  /// Accumulates one 64-byte stripe read from [input] at byte [offset],
  /// mixed with the secret at byte [secretOffset].
  void accumulateStripe(ByteData input, int offset, int secretOffset) {
    int i;
    for (i = 0; i < 8; i++) {
      v.read(input, offset + (i << 3));
      // acc[i ^ 1] += v
      acc[i ^ 1].add(v);
      // v ^= secret
      s.read(secretBD, secretOffset + (i << 3));
      v.xor(s);
      // acc[i] += (v & mask32) * (v >>> 32)
      Uint64.mul32(v.lo, v.hi, t1);
      acc[i].add(t1);
    }
  }

  @override
  void $update([List<int>? block, int offset = 0, bool last = false]) {
    int n, i, k;
    // accumulate
    for (n = 0; n < rounds; n++) {
      accumulateStripe(bdata, n << 6, n << 3);
    }
    // scramble
    k = secret.lengthInBytes - stripeLen;
    for (i = 0; i < 8; ++i) {
      s.read(secretBD, k + (i << 3));
      acc[i]
        ..xorShr(47)
        ..xor(s)
        ..mulParts(0, prime32_1);
    }
  }

  /// Accumulates the last partial block and the final [stripe].
  void accumulateLast(ByteData stripe) {
    const int lastAccStart = 7;
    int t, n;
    // last partial block
    for (t = n = 0; t + stripeLen < pos; n++, t += stripeLen) {
      accumulateStripe(bdata, n << 6, n << 3);
    }
    // last stripe
    accumulateStripe(
      stripe,
      0,
      secret.lengthInBytes - stripeLen - lastAccStart,
    );
  }

  /// `out += mul128fold64(acc[i] ^ secret[t], acc[i + 1] ^ secret[t + 8])`
  /// for the four accumulator pairs, starting at secret byte [t].
  void mergeAccs(Uint64 out, int t) {
    for (int i = 0; i < 8; i += 2, t += 16) {
      t2
        ..read(secretBD, t)
        ..xor(acc[i]);
      t3
        ..read(secretBD, t + 8)
        ..xor(acc[i + 1]);
      Uint64.mul128fold64(t2, t3, t2, t1);
      out.add(t2);
    }
  }

  /// `out = mul128fold64(input[i] ^ (key[j] + seed),
  ///                     input[i + 8] ^ (key[j + 8] - seed))`
  void mix16B(
    Uint64 out,
    ByteData input,
    int i,
    ByteData key,
    int j,
    Uint64 seed,
  ) {
    out
      ..read(key, j)
      ..add(seed);
    v.read(input, i);
    out.xor(v);
    t3
      ..read(key, j + 8)
      ..sub(seed);
    v.read(input, i + 8);
    t3.xor(v);
    Uint64.mul128fold64(out, t3, out, t1);
  }

  /// `h ^= h >>> 37; h *= 0x165667919E3779F9; h ^= h >>> 32`
  static void avalanche(Uint64 h) {
    h
      ..xorShr(37)
      ..mulParts(0x16566791, 0x9E3779F9)
      ..xorShr(32);
  }

  /// The xxh64 avalanche.
  static void midsizeAvalanche(Uint64 h) {
    h
      ..xorShr(33)
      ..mulParts(p2h, p2l)
      ..xorShr(29)
      ..mulParts(p3h, p3l)
      ..xorShr(32);
  }

  /// Copies the buffered tail of the message into a fresh 240-byte block.
  ///
  /// For short messages, the whole message is copied and its length is
  /// returned. For long messages, only the last 64-byte stripe is copied (as
  /// the 64-bit implementations do) and `-1` is returned.
  int collectInput(Uint8List input8) {
    int i, j;
    if (messageLength <= midsizeMax) {
      // The block is at least 576 bytes, so no block was processed yet and
      // the whole message is in the buffer.
      input8.setRange(0, messageLength, buffer);
      return messageLength;
    }
    // When the buffer holds fewer than 64 bytes, the rest are the tail of
    // the previous block, which is still in place after them.
    j = pos - stripeLen;
    if (j < 0) j += blockLength;
    for (i = 0; i < stripeLen; ++i) {
      if (j == blockLength) j = 0;
      input8[i] = buffer[j++];
    }
    return -1;
  }

  /// The key used by the short-input paths: the seed is applied on the fly
  /// there, so a seeded hash reads the default secret.
  ByteData get shortKey => seed == 0 ? secretBD : kSecretBD;
}
