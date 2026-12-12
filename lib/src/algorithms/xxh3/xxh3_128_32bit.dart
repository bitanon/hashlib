// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:hashlib/src/core/uint64.dart';

import 'xxh3_common_32bit.dart';

/// 128-bit XXH3 for platforms without 64-bit integers (the web).
///
/// It mirrors `xxh3_128_64bit.dart` operation by operation, with every 64-bit
/// word held in a [Uint64] (two 32-bit halves).
///
/// This implementation is derived from
/// https://github.com/RedSpah/xxhash_cpp/blob/master/include/xxhash.hpp
final class XXH3Sink128bit extends XXH3SinkBase32 {
  @override
  final int hashLength = 16;

  final Uint64 _low = Uint64();
  final Uint64 _high = Uint64();
  final Uint64 _acc0 = Uint64();
  final Uint64 _acc1 = Uint64();
  final Uint64 _x = Uint64();
  final Uint64 _y = Uint64();

  @override
  void dispose() {
    _low.set(0, 0);
    _high.set(0, 0);
    _acc0.set(0, 0);
    _acc1.set(0, 0);
    _x.set(0, 0);
    _y.set(0, 0);
    super.dispose();
  }

  /// Creates a sink with [seed], or with a custom [secret], which replaces
  /// the seed. The default secret is shared, not copied.
  ///
  /// Throws [ArgumentError] if [secret] is shorter than 136 bytes.
  factory XXH3Sink128bit({int seed = 0, List<int>? secret}) {
    if (secret != null) {
      return XXH3Sink128bit._(0, copySecret(secret));
    }
    if (seed == 0) {
      return XXH3Sink128bit._(0, kSecretBytes);
    }
    return XXH3Sink128bit._(seed, deriveSecret(Uint64.of(seed)));
  }

  /// The digest of [input], with [seed], or with a custom [secret], which
  /// replaces the seed: the API of the 64-bit sink, here through a sink.
  ///
  /// Throws [ArgumentError] if [secret] is shorter than 136 bytes.
  static Uint8List bytesOf(List<int> input, int seed, List<int>? secret) =>
      (XXH3Sink128bit(seed: seed, secret: secret)..add(input)).$finalize();

  XXH3Sink128bit._(super.seed, super.secret);

  void _finalizeLong(ByteData stripe) {
    const int mergeAccStart = 11;
    accumulateLast(stripe);
    // converge into final hash
    _low
      ..setInt(messageLength)
      ..mulParts(p1h, p1l);
    _high
      ..setInt(messageLength)
      ..mulParts(p2h, p2l)
      ..not();
    mergeAccs(_low, mergeAccStart);
    mergeAccs(_high, secret.lengthInBytes - stripeLen - mergeAccStart);
    XXH3SinkBase32.avalanche(_low);
    XXH3SinkBase32.avalanche(_high);
  }

  /// `acc0 += mix16B(a, c); acc0 ^= input[b] + input[b + 8];`
  /// `acc1 += mix16B(b, c + 16); acc1 ^= input[a] + input[a + 8];`
  void _mix32B(ByteData input, int a, int b, ByteData key, int c, Uint64 sd) {
    mix16B(_x, input, a, key, c, sd);
    _acc0.add(_x);
    _x.read(input, b);
    _y.read(input, b + 8);
    _acc0.xor(_x..add(_y));

    mix16B(_x, input, b, key, c + 16, sd);
    _acc1.add(_x);
    _x.read(input, a);
    _y.read(input, a + 8);
    _acc1.xor(_x..add(_y));
  }

  /// `high = acc0 * prime64_1 + acc1 * prime64_4 + (length - seed) * prime64_2`
  void _mixHigh(int length) {
    _high
      ..copy(_acc0)
      ..mulParts(p1h, p1l);
    _x
      ..copy(_acc1)
      ..mulParts(p4h, p4l);
    _high.add(_x);
    _x
      ..setInt(length)
      ..sub(seed64)
      ..mulParts(p2h, p2l);
    _high.add(_x);
  }

  void _finalizeShort(ByteData input, int length, ByteData key) {
    int i, a, b, c, x, y;
    final low = _low, high = _high;
    if (length == 0) {
      // hash_t<N> len_0to16
      low.copy(seed64);
      low.xor(_x..read(key, 64));
      low.xor(_x..read(key, 72));

      high.copy(seed64);
      high.xor(_x..read(key, 80));
      high.xor(_x..read(key, 88));

      XXH3SinkBase32.midsizeAvalanche(low);
      XXH3SinkBase32.midsizeAvalanche(high);
    } else if (length <= 3) {
      // hash_t<N> len_1to3
      a = input.getUint8(0);
      b = input.getUint8(length >>> 1);
      c = input.getUint8(length - 1);
      x = ((a << 16) | (b << 24) | c | (length << 8)) & 0xFFFFFFFF;
      y = Uint64.swap32(x);
      y = ((y << 13) | (y >>> 19)) & 0xFFFFFFFF;

      low.set(0, key.getUint32(0, Endian.little));
      low.xorParts(0, key.getUint32(4, Endian.little));
      low.add(seed64);
      low.xorParts(0, x);

      high.set(0, key.getUint32(8, Endian.little));
      high.xorParts(0, key.getUint32(12, Endian.little));
      high.sub(seed64);
      high.xorParts(0, y);

      XXH3SinkBase32.midsizeAvalanche(low);
      XXH3SinkBase32.midsizeAvalanche(high);
    } else if (length <= 8) {
      // hash_t<N> len_4to8
      a = input.getUint32(0, Endian.little);
      b = input.getUint32(length - 4, Endian.little);

      // x = key[16] ^ key[24]; x += seed ^ (swap32(seed) << 32)
      _x.read(key, 16);
      _x.xor(_y..read(key, 24));
      _y
        ..copy(seed64)
        ..xorParts(Uint64.swap32(seed64.lo), 0);
      _x.add(_y);
      // x ^= (rhs << 32) | lhs
      _x.xorParts(b, a);

      // (low, high) = x * (prime64_1 + (length << 2))
      _y
        ..set(p1h, p1l)
        ..addParts(0, length << 2);
      Uint64.mul128(_x, _y, low, high);

      // high += low << 1
      _x
        ..copy(low)
        ..shl(1);
      high.add(_x);
      // low ^= high >>> 3
      _x
        ..copy(high)
        ..shr(3);
      low
        ..xor(_x)
        ..xorShr(35)
        ..mulParts(0x9FB21C65, 0x1E98DF25)
        ..xorShr(28);

      XXH3SinkBase32.avalanche(high);
    } else if (length <= 16) {
      // hash_t<N> len_9to16
      _acc0.read(key, 32);
      _acc0.xor(_x..read(key, 40));
      _acc0.sub(seed64);
      _acc0.xor(_x..read(input, 0));
      _acc0.xor(_x..read(input, length - 8));

      _acc1.read(key, 48);
      _acc1.xor(_x..read(key, 56));
      _acc1.add(seed64);
      _acc1.xor(_x..read(input, length - 8));

      // (low, high) = lhs * prime64_1
      _y.set(p1h, p1l);
      Uint64.mul128(_acc0, _y, low, high);
      // low += (length - 1) << 54
      low.addParts((length - 1) << 22, 0);
      // high += (rhs & 0xFFFFFFFF00000000) + (rhs & 0xFFFFFFFF) * prime32_2
      high.addParts(_acc1.hi, 0);
      Uint64.mul32(_acc1.lo, prime32_2, _x);
      high.add(_x);

      // low ^= swap64(high)
      _x
        ..copy(high)
        ..swap();
      low.xor(_x);
      // (low, t) = low * prime64_2; high = t + high * prime64_2
      _y.set(p2h, p2l);
      high.mulParts(p2h, p2l);
      Uint64.mul128(low, _y, low, _x);
      high.add(_x);

      XXH3SinkBase32.avalanche(low);
      XXH3SinkBase32.avalanche(high);
    } else if (length <= 128) {
      // hash_t<N> len_17to128
      _acc0
        ..set(0, length)
        ..mulParts(p1h, p1l);
      _acc1.set(0, 0);
      if (length > 32) {
        if (length > 64) {
          if (length > 96) {
            _mix32B(input, 48, length - 64, key, 96, seed64);
          }
          _mix32B(input, 32, length - 48, key, 64, seed64);
        }
        _mix32B(input, 16, length - 32, key, 32, seed64);
      }
      _mix32B(input, 0, length - 16, key, 0, seed64);

      low
        ..copy(_acc0)
        ..add(_acc1);
      _mixHigh(length);
      XXH3SinkBase32.avalanche(low);
      XXH3SinkBase32.avalanche(high);
      high.negate();
    } else {
      // hash_t<N> len_129to240
      const int startOffset = 3;
      const int lastOffset = 17;
      _acc0
        ..set(0, length)
        ..mulParts(p1h, p1l);
      _acc1.set(0, 0);
      // first 128 bytes
      for (i = 0; i < 128; i += 32) {
        _mix32B(input, i, i + 16, key, i, seed64);
      }
      XXH3SinkBase32.avalanche(_acc0);
      XXH3SinkBase32.avalanche(_acc1);
      // remaining bytes
      for (i = 128; i + 32 <= length; i += 32) {
        _mix32B(input, i, i + 16, key, startOffset + i - 128, seed64);
      }
      // last byte
      final negSeed = Uint64()
        ..copy(seed64)
        ..negate();
      _mix32B(
        input,
        length - 16,
        length - 32,
        key,
        minSecretSize - lastOffset - 16,
        negSeed,
      );
      // mid-range avalanche
      low
        ..copy(_acc0)
        ..add(_acc1);
      XXH3SinkBase32.avalanche(low);
      _mixHigh(length);
      XXH3SinkBase32.avalanche(high);
      high.negate();
    }
  }

  @override
  Uint8List $finalize() {
    final input8 = Uint8List(midsizeMax);
    final input = input8.buffer.asByteData();
    final length = collectInput(input8);
    if (length >= 0) {
      _finalizeShort(input, length, shortKey);
    } else {
      _finalizeLong(input);
    }
    // combine: high first, then low (both big-endian)
    final out = Uint8List(16);
    _high.writeBE(out, 0);
    _low.writeBE(out, 8);
    return out;
  }
}
