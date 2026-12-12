// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:hashlib/src/core/hash_digest.dart';
import 'package:hashlib/src/core/uint64.dart';

import 'xxh3_common_32bit.dart';

/// 64-bit XXH3 for platforms without 64-bit integers (the web).
///
/// It mirrors `xxh3_64_64bit.dart` operation by operation, with every 64-bit
/// word held in a [Uint64] (two 32-bit halves).
///
/// This implementation is derived from
/// https://github.com/RedSpah/xxhash_cpp/blob/master/include/xxhash.hpp
final class XXH3Sink64bit extends XXH3SinkBase32 {
  @override
  final int hashLength = 8;

  final Uint64 _hash = Uint64();
  final Uint64 _lhs = Uint64();
  final Uint64 _rhs = Uint64();
  final Uint64 _mix = Uint64();

  @override
  void dispose() {
    _hash.set(0, 0);
    _lhs.set(0, 0);
    _rhs.set(0, 0);
    _mix.set(0, 0);
    super.dispose();
  }

  /// Creates a sink with [seed], or with a custom [secret], which replaces
  /// the seed. The default secret is shared, not copied.
  ///
  /// Throws [ArgumentError] if [secret] is shorter than 136 bytes.
  factory XXH3Sink64bit({int seed = 0, List<int>? secret}) {
    if (secret != null) {
      return XXH3Sink64bit._(0, copySecret(secret));
    }
    if (seed == 0) {
      return XXH3Sink64bit._(0, kSecretBytes);
    }
    return XXH3Sink64bit._(seed, deriveSecret(Uint64.of(seed)));
  }

  /// The digest of [input], with [seed], or with a custom [secret], which
  /// replaces the seed: the API of the 64-bit sink, here through a sink.
  ///
  /// Throws [ArgumentError] if [secret] is shorter than 136 bytes.
  static Uint8List bytesOf(List<int> input, int seed, List<int>? secret) =>
      (XXH3Sink64bit(seed: seed, secret: secret)..add(input)).$finalize();

  /// [bytesOf] as an `int`, read as `HashDigest.number()` reads it: not
  /// exact above 2^53 on the web.
  ///
  /// Throws [ArgumentError] if [secret] is shorter than 136 bytes.
  static int codeOf(List<int> input, int seed, List<int>? secret) =>
      HashDigest(bytesOf(input, seed, secret)).number();

  XXH3Sink64bit._(super.seed, super.secret);

  void _finalizeLong(ByteData stripe) {
    const int mergeAccStart = 11;
    accumulateLast(stripe);
    // converge into final hash: uint64_t merge_accs
    _hash
      ..setInt(messageLength)
      ..mulParts(p1h, p1l);
    mergeAccs(_hash, mergeAccStart);
    XXH3SinkBase32.avalanche(_hash);
  }

  /// `hash += mix16B(...)`
  @pragma('vm:prefer-inline')
  void _addMix16B(ByteData input, int i, ByteData key, int j) {
    mix16B(_mix, input, i, key, j, seed64);
    _hash.add(_mix);
  }

  void _finalizeShort(ByteData input, int length, ByteData key) {
    int a, b, c, i;
    final hash = _hash, lhs = _lhs, rhs = _rhs;
    if (length == 0) {
      // hash_t<N> len_0to16
      hash.copy(seed64);
      hash.xor(_mix..read(key, 56));
      hash.xor(_mix..read(key, 64));
      XXH3SinkBase32.midsizeAvalanche(hash);
    } else if (length <= 3) {
      // hash_t<N> len_1to3
      a = input.getUint8(0);
      b = input.getUint8(length >>> 1);
      c = input.getUint8(length - 1);
      hash.set(0, key.getUint32(0, Endian.little));
      hash.xorParts(0, key.getUint32(4, Endian.little));
      hash.add(seed64);
      hash.xorParts(
          0, ((a << 16) | (b << 24) | c | (length << 8)) & 0xFFFFFFFF);
      XXH3SinkBase32.midsizeAvalanche(hash);
    } else if (length <= 8) {
      // hash_t<N> len_4to8
      a = input.getUint32(0, Endian.little);
      b = input.getUint32(length - 4, Endian.little);
      hash.read(key, 8);
      hash.xor(_mix..read(key, 16));
      // hash -= seed ^ (swap32(seed) << 32)
      _mix
        ..copy(seed64)
        ..xorParts(Uint64.swap32(seed64.lo), 0);
      hash.sub(_mix);
      hash.xorParts(a, b);
      _rrmxmx(hash, length);
    } else if (length <= 16) {
      // hash_t<N> len_9to16
      lhs.read(key, 24);
      lhs.xor(_mix..read(key, 32));
      lhs.add(seed64);

      rhs.read(key, 40);
      rhs.xor(_mix..read(key, 48));
      rhs.sub(seed64);

      lhs.xor(_mix..read(input, 0));
      rhs.xor(_mix..read(input, length - 8));

      // hash = length + swap64(lhs) + rhs + mul128fold64(lhs, rhs)
      hash.set(0, length);
      hash.add(_mix
        ..copy(lhs)
        ..swap());
      hash.add(rhs);
      Uint64.mul128fold64(lhs, rhs, _mix, v);
      hash.add(_mix);
      XXH3SinkBase32.avalanche(hash);
    } else if (length <= 128) {
      // hash_t<N> len_17to128
      hash
        ..set(0, length)
        ..mulParts(p1h, p1l);
      if (length > 32) {
        if (length > 64) {
          if (length > 96) {
            _addMix16B(input, 48, key, 96);
            _addMix16B(input, length - 64, key, 112);
          }
          _addMix16B(input, 32, key, 64);
          _addMix16B(input, length - 48, key, 80);
        }
        _addMix16B(input, 16, key, 32);
        _addMix16B(input, length - 32, key, 48);
      }
      _addMix16B(input, 0, key, 0);
      _addMix16B(input, length - 16, key, 16);
      XXH3SinkBase32.avalanche(hash);
    } else {
      // hash_t<N> len_129to240
      const int startOffset = 3;
      const int lastOffset = 17;
      hash
        ..set(0, length)
        ..mulParts(p1h, p1l);
      // first 128 bytes
      for (i = 0; i < 128; i += 16) {
        _addMix16B(input, i, key, i);
      }
      XXH3SinkBase32.avalanche(hash);
      // remaining bytes
      for (i = 128; i + 16 <= length; i += 16) {
        _addMix16B(input, i, key, startOffset + i - 128);
      }
      // last byte
      _addMix16B(input, length - 16, key, minSecretSize - lastOffset);
      XXH3SinkBase32.avalanche(hash);
    }
  }

  /// rrmxmx: the 4-to-8 bytes finalizer.
  void _rrmxmx(Uint64 hash, int length) {
    // hash ^= rotl(hash, 49) ^ rotl(hash, 24)
    _mix
      ..copy(hash)
      ..rotl(49);
    v
      ..copy(hash)
      ..rotl(24);
    hash
      ..xor(_mix)
      ..xor(v)
      ..mulParts(0x9FB21C65, 0x1E98DF25);
    // hash ^= (hash >>> 35) + length
    _mix
      ..copy(hash)
      ..shr(35)
      ..addParts(0, length);
    hash
      ..xor(_mix)
      ..mulParts(0x9FB21C65, 0x1E98DF25)
      ..xorShr(28);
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
    final out = Uint8List(8);
    _hash.writeBE(out, 0);
    return out;
  }
}
