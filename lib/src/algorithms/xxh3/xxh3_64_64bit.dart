// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:hashlib/src/core/block_hash.dart';
import 'package:hashlib/src/core/wipe.dart';

import 'xxh3_common_64bit.dart';

const int _mask32 = 0xFFFFFFFF;

const int _stripeLen = 64;
const int _midsizeMax = 240;
const int _minSecretSize = 136;

/// This implementation is derived from
/// https://github.com/RedSpah/xxhash_cpp/blob/master/include/xxhash.hpp
final class XXH3Sink64bit extends BlockHashSink {
  /// The seed of this hash.
  final int seed;

  /// The number of stripes in one block: `(secret length - 64) / 8`.
  final int rounds;

  /// The secret used to scramble the input.
  final Uint8List secret;

  /// The eight 64-bit accumulators.
  final Uint64List acc = Uint64List(8);
  late final Uint64List _stripe = Uint64List(_stripeLen >>> 3);
  late final Uint8List _stripe8 = Uint8List.view(_stripe.buffer);

  /// The block buffer viewed as 64-bit words.
  late final Uint64List qbuffer = Uint64List.view(buffer.buffer);

  /// The [secret] viewed as 64-bit words.
  final Uint64List secret64;

  /// The [secret] viewed as [ByteData], for unaligned reads.
  final ByteData secretBD;
  final Uint64List _scrambleKey;

  @override
  final int hashLength = 8;

  /// The first 32-bit xxHash prime.
  static const int prime32_1 = 0x9E3779B1;

  /// The second 32-bit xxHash prime.
  static const int prime32_2 = 0x85EBCA77;

  /// The third 32-bit xxHash prime.
  static const int prime32_3 = 0xC2B2AE3D;

  /// The first 64-bit xxHash prime.
  static const int prime64_1 = 0x9E3779B185EBCA87;

  /// The second 64-bit xxHash prime.
  static const int prime64_2 = 0xC2B2AE3D27D4EB4F;

  /// The third 64-bit xxHash prime.
  static const int prime64_3 = 0x165667B19E3779F9;

  /// The fourth 64-bit xxHash prime.
  static const int prime64_4 = 0x85EBCA77C2B2AE63;

  /// The fifth 64-bit xxHash prime.
  static const int prime64_5 = 0x27D4EB2F165667C5;

  /// Creates a sink with [seed], or with a custom [secret], which replaces
  /// the seed. The default secret is shared, not copied.
  ///
  /// Throws [ArgumentError] if [secret] is shorter than 136 bytes.
  factory XXH3Sink64bit({int seed = 0, List<int>? secret}) {
    if (secret != null) {
      return XXH3Sink64bit._(0, XXH3Secret.custom(secret));
    }
    if (seed == 0) {
      return XXH3Sink64bit._(0, XXH3Secret.standard);
    }
    return XXH3Sink64bit._(seed, XXH3Secret.seeded(seed));
  }

  XXH3Sink64bit._(this.seed, XXH3Secret key)
      : secret = key.bytes,
        rounds = key.rounds,
        secret64 = key.words,
        secretBD = key.data,
        _scrambleKey = key.scramble,
        super(key.rounds << 6) {
    reset();
  }

  /// The XXH3 hash of [input] as an `int`, with [seed], or with a custom
  /// [secret], which replaces the seed. Up to 240 bytes are hashed straight
  /// from [input], without a sink, a block buffer or a copy of the secret.
  ///
  /// Throws [ArgumentError] if [secret] is shorter than 136 bytes.
  static int codeOf(List<int> input, int seed, List<int>? secret) {
    final n = input.length;
    if (n > _midsizeMax) {
      return (XXH3Sink64bit(seed: seed, secret: secret)..add(input))._finish();
    }
    // Up to 240 bytes, a seed is applied on the fly to the default secret.
    final ByteData key;
    if (secret == null) {
      key = XXH3Secret.standard.data;
    } else {
      key = secretData(secret);
      seed = 0;
    }
    return _finalizeShort(bytesData(input), n, key, seed);
  }

  /// The digest of [input]: [codeOf] as 8 big-endian bytes.
  ///
  /// Throws [ArgumentError] if [secret] is shorter than 136 bytes.
  @pragma('vm:prefer-inline')
  static Uint8List bytesOf(List<int> input, int seed, List<int>? secret) =>
      _bytes(codeOf(input, seed, secret));

  @override
  void reset() {
    acc[0] = prime32_3;
    acc[1] = prime64_1;
    acc[2] = prime64_2;
    acc[3] = prime64_3;
    acc[4] = prime64_4;
    acc[5] = prime32_2;
    acc[6] = prime64_5;
    acc[7] = prime32_1;
    super.reset();
  }

  @override
  void dispose() {
    wipe(acc);
    wipe(_stripe);
    super.dispose();
  }

  @override
  void $process(List<int> chunk, int start, int end) {
    final buffer = this.buffer;
    final n = blockLength;
    int p = pos, k, l;
    messageLength += end - start;

    // A [Uint8List] is hashed in place, block by block, without copying it
    // into the buffer. A block is hashed only once more input follows it.
    if (chunk is Uint8List && p + end - start > n) {
      if (p > 0) {
        buffer.setRange(p, n, chunk, start);
        start += n - p;
        $update();
        p = 0;
      }
      // In place only when the input is 8-byte aligned, as a Uint64List
      // view requires; otherwise the loop below copies it into the buffer.
      if (end - start > n && ((chunk.offsetInBytes + start) & 7) == 0) {
        final data = Uint64List.view(
          chunk.buffer,
          chunk.offsetInBytes + start,
          (end - start) >>> 3,
        );
        l = n >>> 3;
        for (k = 0; end - start > n; start += n, k += l) {
          _accumulate(data, k, rounds, true);
        }
        // [$finalize] reads the last stripe of the message: the bytes that
        // the buffer will not hold go to its end, as if copied there.
        k = _stripeLen - (end - start);
        if (k > 0) {
          buffer.setRange(n - k, n, chunk, start - k);
        }
      }
    }

    while (start < end) {
      // A full block is processed only once more input follows it: the
      // final stripes are hashed by [$finalize].
      if (p == n) {
        $update();
        p = 0;
      }
      k = p + end - start;
      if (k > n) k = n;
      if (chunk is Uint8List) {
        buffer.setRange(p, k, chunk, start);
        start += k - p;
        p = k;
      } else {
        for (; p < k; p++, start++) {
          buffer[p] = chunk[start];
        }
      }
    }
    pos = p;
  }

  @pragma('vm:prefer-inline')
  static int _crossSwap(int x) => (x & _mask32) * (x >>> 32);

  @override
  @pragma('vm:prefer-inline')
  void $update([List<int>? block, int offset = 0, bool last = false]) =>
      _accumulate(qbuffer, 0, rounds, true);

  /// Accumulates [stripes] stripes of [data] from word [offset], then
  /// scrambles the accumulators if [scramble] is set (after a full block).
  void _accumulate(Uint64List data, int offset, int stripes, bool scramble) {
    final s = secret64;
    final acc = this.acc;
    int a0, a1, a2, a3, a4, a5, a6, a7, n, l, v;

    a0 = acc[0];
    a1 = acc[1];
    a2 = acc[2];
    a3 = acc[3];
    a4 = acc[4];
    a5 = acc[5];
    a6 = acc[6];
    a7 = acc[7];

    // accumulate: one stripe of 8 lanes per round
    l = offset;
    for (n = 0; n < stripes; n++, l += 8) {
      v = data[l];
      a1 += v;
      v ^= s[n];
      a0 += (v & _mask32) * (v >>> 32);
      v = data[l + 1];
      a0 += v;
      v ^= s[n + 1];
      a1 += (v & _mask32) * (v >>> 32);
      v = data[l + 2];
      a3 += v;
      v ^= s[n + 2];
      a2 += (v & _mask32) * (v >>> 32);
      v = data[l + 3];
      a2 += v;
      v ^= s[n + 3];
      a3 += (v & _mask32) * (v >>> 32);
      v = data[l + 4];
      a5 += v;
      v ^= s[n + 4];
      a4 += (v & _mask32) * (v >>> 32);
      v = data[l + 5];
      a4 += v;
      v ^= s[n + 5];
      a5 += (v & _mask32) * (v >>> 32);
      v = data[l + 6];
      a7 += v;
      v ^= s[n + 6];
      a6 += (v & _mask32) * (v >>> 32);
      v = data[l + 7];
      a6 += v;
      v ^= s[n + 7];
      a7 += (v & _mask32) * (v >>> 32);
    }

    if (scramble) {
      final key = _scrambleKey;
      a0 ^= a0 >>> 47;
      a0 ^= key[0];
      a0 *= prime32_1;
      a1 ^= a1 >>> 47;
      a1 ^= key[1];
      a1 *= prime32_1;
      a2 ^= a2 >>> 47;
      a2 ^= key[2];
      a2 *= prime32_1;
      a3 ^= a3 >>> 47;
      a3 ^= key[3];
      a3 *= prime32_1;
      a4 ^= a4 >>> 47;
      a4 ^= key[4];
      a4 *= prime32_1;
      a5 ^= a5 >>> 47;
      a5 ^= key[5];
      a5 *= prime32_1;
      a6 ^= a6 >>> 47;
      a6 ^= key[6];
      a6 *= prime32_1;
      a7 ^= a7 >>> 47;
      a7 ^= key[7];
      a7 *= prime32_1;
    }
    acc[0] = a0;
    acc[1] = a1;
    acc[2] = a2;
    acc[3] = a3;
    acc[4] = a4;
    acc[5] = a5;
    acc[6] = a6;
    acc[7] = a7;
  }

  @pragma('vm:prefer-inline')
  static int _avalanche(int hash) {
    hash ^= hash >>> 37;
    hash *= 0x165667919E3779F9;
    hash ^= hash >>> 32;
    return hash;
  }

  @pragma('vm:prefer-inline')
  static int _midsizeAvalanche(int hash) {
    hash ^= hash >>> 33;
    hash *= prime64_2;
    hash ^= hash >>> 29;
    hash *= prime64_3;
    hash ^= hash >>> 32;
    return hash;
  }

  @pragma('vm:prefer-inline')
  static int _rrmxmx(int hash, int length) {
    hash ^= _rotl64(hash, 49) ^ _rotl64(hash, 24);
    hash *= 0x9FB21C651E98DF25;
    hash ^= (hash >>> 35) + length;
    hash *= 0x9FB21C651E98DF25;
    hash ^= hash >>> 28;
    return hash;
  }

  int _finalizeLong(ByteData stripe, int at) {
    // void hash_long_internal_loop
    int hash;
    int t, i, v, a, b;
    const int lastAccStart = 7;
    const int mergeAccStart = 11;

    // last partial block: the stripes before the last stripe
    if (pos > _stripeLen) {
      _accumulate(qbuffer, 0, (pos - 1) >>> 6, false);
    }

    // last stripe
    t = secret.lengthInBytes - _stripeLen - lastAccStart;
    for (i = 0; i < acc.length; i++, t += 8) {
      v = stripe.getUint64(at + (i << 3), Endian.little);
      acc[i ^ 1] += v;
      v ^= secretBD.getUint64(t, Endian.little);
      acc[i] += _crossSwap(v);
    }

    // converge into final hash: uint64_t merge_accs
    hash = messageLength * prime64_1;
    t = mergeAccStart;
    for (i = 0; i < 8; i += 2, t += 16) {
      a = acc[i] ^ secretBD.getUint64(t, Endian.little);
      b = acc[i + 1] ^ secretBD.getUint64(t + 8, Endian.little);
      hash += _mul128fold64(a, b);
    }

    // avalanche
    return _avalanche(hash);
  }

  @pragma('vm:prefer-inline')
  static int _swap32(int x) =>
      ((x << 24) & 0xff000000) |
      ((x << 8) & 0x00ff0000) |
      ((x >>> 8) & 0x0000ff00) |
      ((x >>> 24) & 0x000000ff);

  @pragma('vm:prefer-inline')
  static int _swap64(int x) =>
      ((x << 56) & 0xff00000000000000) |
      ((x << 40) & 0x00ff000000000000) |
      ((x << 24) & 0x0000ff0000000000) |
      ((x << 8) & 0x000000ff00000000) |
      ((x >>> 8) & 0x00000000ff000000) |
      ((x >>> 24) & 0x0000000000ff0000) |
      ((x >>> 40) & 0x000000000000ff00) |
      ((x >>> 56) & 0x00000000000000ff);

  @pragma('vm:prefer-inline')
  static int _rotl64(int x, int n) => (x << n) | (x >>> (64 - n));

  // Multiply two 64-bit numbers to get 128-bit number and
  // xor the low bits of the product with the high bits
  @pragma('vm:prefer-inline')
  static int _mul128fold64(int a, int b) {
    int al, ah, bl, bh, ll, hl, lh, hh, cross, upper, lower;

    al = a & _mask32;
    ah = a >>> 32;
    bl = b & _mask32;
    bh = b >>> 32;

    ll = al * bl;
    hl = ah * bl;
    lh = al * bh;
    hh = ah * bh;

    cross = (ll >>> 32) + (hl & _mask32) + lh;
    upper = (hl >>> 32) + (cross >>> 32) + hh;
    lower = (cross << 32) | (ll & _mask32);

    return upper ^ lower;
  }

  static int _mix16B(ByteData input, int i, ByteData key, int j, int seed) {
    int lhs, rhs;
    lhs = input.getUint64(i, Endian.little);
    rhs = input.getUint64(i + 8, Endian.little);
    lhs ^= key.getUint64(j, Endian.little) + seed;
    rhs ^= key.getUint64(j + 8, Endian.little) - seed;
    return _mul128fold64(lhs, rhs);
  }

  static int _finalizeShort(
    ByteData input,
    int length,
    ByteData key,
    int seed,
  ) {
    int hash, lhs, rhs, a, b, c, i;
    if (length == 0) {
      // hash_t<N> len_0to16
      hash = seed;
      hash ^= key.getUint64(56, Endian.little);
      hash ^= key.getUint64(64, Endian.little);
      return _midsizeAvalanche(hash);
    } else if (length <= 3) {
      // hash_t<N> len_1to3
      a = input.getUint8(0);
      b = input.getUint8(length >>> 1);
      c = input.getUint8(length - 1);
      hash = key.getUint32(0, Endian.little);
      hash ^= key.getUint32(4, Endian.little);
      hash += seed;
      hash ^= (a << 16) | (b << 24) | (c) | (length << 8);
      return _midsizeAvalanche(hash);
    } else if (length <= 8) {
      // hash_t<N> len_4to8
      lhs = input.getUint32(0, Endian.little);
      rhs = input.getUint32(length - 4, Endian.little);
      hash = key.getUint64(8, Endian.little);
      hash ^= key.getUint64(16, Endian.little);
      hash -= seed ^ ((_swap32(seed) & _mask32) << 32);
      hash ^= (lhs << 32) | rhs;
      return _rrmxmx(hash, length);
    } else if (length <= 16) {
      // hash_t<N> len_9to16
      lhs = key.getUint64(24, Endian.little);
      lhs ^= key.getUint64(32, Endian.little);
      lhs += seed;

      rhs = key.getUint64(40, Endian.little);
      rhs ^= key.getUint64(48, Endian.little);
      rhs -= seed;

      lhs ^= input.getUint64(0, Endian.little);
      rhs ^= input.getUint64(length - 8, Endian.little);

      hash = length + _swap64(lhs) + rhs + _mul128fold64(lhs, rhs);
      return _avalanche(hash);
    } else if (length <= 128) {
      // hash_t<N> len_17to128
      hash = length * prime64_1;
      if (length > 32) {
        if (length > 64) {
          if (length > 96) {
            hash += _mix16B(input, 48, key, 96, seed);
            hash += _mix16B(input, length - 64, key, 112, seed);
          }
          hash += _mix16B(input, 32, key, 64, seed);
          hash += _mix16B(input, length - 48, key, 80, seed);
        }
        hash += _mix16B(input, 16, key, 32, seed);
        hash += _mix16B(input, length - 32, key, 48, seed);
      }
      hash += _mix16B(input, 0, key, 0, seed);
      hash += _mix16B(input, length - 16, key, 16, seed);
      return _avalanche(hash);
    } else {
      // hash_t<N> len_129to240
      const int startOffset = 3;
      const int lastOffset = 17;
      hash = length * prime64_1;
      // first 128 bytes
      for (i = 0; i < 128; i += 16) {
        hash += _mix16B(input, i, key, i, seed);
      }
      hash = _avalanche(hash);
      // remaining bytes
      for (i = 128; i + 16 <= length; i += 16) {
        c = startOffset + i - 128;
        hash += _mix16B(input, i, key, c, seed);
      }
      // last byte
      c = _minSecretSize - lastOffset;
      hash += _mix16B(input, length - 16, key, c, seed);
      return _avalanche(hash);
    }
  }

  @override
  Uint8List $finalize() => _bytes(_finish());

  /// The hash of the message added so far.
  int _finish() {
    ByteData key;
    int i, j, hash;

    if (messageLength <= _midsizeMax) {
      // The block is at least 576 bytes, so no block was processed yet and
      // the whole message is in the buffer.
      if (seed == 0) {
        key = secretBD;
      } else {
        key = XXH3Secret.standard.data;
      }
      hash = _finalizeShort(bdata, messageLength, key, seed);
    } else {
      // The last 64 bytes of the message, read in place when the buffer
      // holds them. When it holds fewer, the rest are the tail of the
      // previous block, still in place after them.
      if (pos >= _stripeLen) {
        hash = _finalizeLong(bdata, pos - _stripeLen);
      } else {
        j = pos - _stripeLen + blockLength;
        for (i = 0; i < _stripeLen; ++i) {
          if (j == blockLength) j = 0;
          _stripe8[i] = buffer[j++];
        }
        hash = _finalizeLong(_stripe.buffer.asByteData(), 0);
      }
    }
    return hash;
  }

  /// [hash] as 8 big-endian bytes.
  @pragma('vm:prefer-inline')
  static Uint8List _bytes(int hash) {
    final out = Uint8List(8);
    out[0] = hash >>> 56;
    out[1] = hash >>> 48;
    out[2] = hash >>> 40;
    out[3] = hash >>> 32;
    out[4] = hash >>> 24;
    out[5] = hash >>> 16;
    out[6] = hash >>> 8;
    out[7] = hash;
    return out;
  }
}
