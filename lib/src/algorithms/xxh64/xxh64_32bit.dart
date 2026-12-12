// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:hashlib/src/core/uint64.dart';
import 'package:hashlib/src/core/block_hash.dart';

// prime64_1 = 0x9E3779B185EBCA87
const int _p1h = 0x9E3779B1, _p1l = 0x85EBCA87;
// prime64_2 = 0xC2B2AE3D27D4EB4F
const int _p2h = 0xC2B2AE3D, _p2l = 0x27D4EB4F;
// prime64_3 = 0x165667B19E3779F9
const int _p3h = 0x165667B1, _p3l = 0x9E3779F9;
// prime64_4 = 0x85EBCA77C2B2AE63
const int _p4h = 0x85EBCA77, _p4l = 0xC2B2AE63;
// prime64_5 = 0x27D4EB2F165667C5
const int _p5h = 0x27D4EB2F, _p5l = 0x165667C5;

/// XXHash64 for platforms without 64-bit integers (the web).
///
/// It mirrors `xxh64_64bit.dart` operation by operation, with every 64-bit
/// word held in a [Uint64] (two 32-bit halves).
///
/// This implementation is derived from
/// https://github.com/easyaspi314/xxhash-clean/blob/master/xxhash64-ref.c
final class XXHash64Sink extends BlockHashSink {
  /// The seed of this hash.
  final int seed;

  @override
  final int hashLength = 8;

  final Uint64 _seed;
  final Uint64 _acc1 = Uint64();
  final Uint64 _acc2 = Uint64();
  final Uint64 _acc3 = Uint64();
  final Uint64 _acc4 = Uint64();
  final Uint64 _hash = Uint64();
  final Uint64 _tmp = Uint64();

  /// Creates a sink with the given [seed].
  XXHash64Sink(this.seed)
      : _seed = Uint64.of(seed),
        super(32) {
    reset();
  }

  @override
  void reset() {
    _acc1
      ..copy(_seed)
      ..addParts(_p1h, _p1l)
      ..addParts(_p2h, _p2l);
    _acc2
      ..copy(_seed)
      ..addParts(_p2h, _p2l);
    _acc3.copy(_seed);
    _acc4
      ..copy(_seed)
      ..subParts(_p1h, _p1l);
    super.reset();
  }

  @override
  void dispose() {
    _acc1.set(0, 0);
    _acc2.set(0, 0);
    _acc3.set(0, 0);
    _acc4.set(0, 0);
    _hash.set(0, 0);
    _tmp.set(0, 0);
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
    if (pos == blockLength) {
      $update();
      pos = 0;
    }
  }

  /// `acc = rotl(acc + (h:l) * prime64_2, 31) * prime64_1`
  @pragma('vm:prefer-inline')
  void _accumulate(Uint64 acc, int h, int l) {
    _tmp
      ..set(h, l)
      ..mulParts(_p2h, _p2l);
    acc
      ..add(_tmp)
      ..rotl(31)
      ..mulParts(_p1h, _p1l);
  }

  @override
  void $update([List<int>? block, int offset = 0, bool last = false]) {
    _accumulate(_acc1, sbuffer[1], sbuffer[0]);
    _accumulate(_acc2, sbuffer[3], sbuffer[2]);
    _accumulate(_acc3, sbuffer[5], sbuffer[4]);
    _accumulate(_acc4, sbuffer[7], sbuffer[6]);
  }

  /// `hash = (hash ^ accumulate(0, a)) * prime64_1 + prime64_4`
  @pragma('vm:prefer-inline')
  void _merge(Uint64 a) {
    final t = Uint64();
    _accumulate(t, a.hi, a.lo);
    _hash
      ..xor(t)
      ..mulParts(_p1h, _p1l)
      ..addParts(_p4h, _p4l);
  }

  @override
  Uint8List $finalize() {
    int i, t;
    final hash = _hash;
    final v = Uint64();

    if (messageLength < 32) {
      hash
        ..copy(_seed)
        ..addParts(_p5h, _p5l);
    } else {
      // accumulate
      hash
        ..copy(_acc1)
        ..rotl(1);
      hash.add(v
        ..copy(_acc2)
        ..rotl(7));
      hash.add(v
        ..copy(_acc3)
        ..rotl(12));
      hash.add(v
        ..copy(_acc4)
        ..rotl(18));

      // merge round
      _merge(_acc1);
      _merge(_acc2);
      _merge(_acc3);
      _merge(_acc4);
    }

    hash.add(v..setInt(messageLength));

    // process the remaining data
    for (i = t = 0; t + 8 <= pos; i += 2, t += 8) {
      v.set(0, 0);
      _accumulate(v, sbuffer[i + 1], sbuffer[i]);
      hash
        ..xor(v)
        ..rotl(27)
        ..mulParts(_p1h, _p1l)
        ..addParts(_p4h, _p4l);
    }
    for (; t + 4 <= pos; ++i, t += 4) {
      v
        ..set(0, sbuffer[i])
        ..mulParts(_p1h, _p1l);
      hash
        ..xor(v)
        ..rotl(23)
        ..mulParts(_p2h, _p2l)
        ..addParts(_p3h, _p3l);
    }
    for (; t < pos; t++) {
      v
        ..set(0, buffer[t])
        ..mulParts(_p5h, _p5l);
      hash
        ..xor(v)
        ..rotl(11)
        ..mulParts(_p1h, _p1l);
    }

    // avalanche
    hash
      ..xorShr(33)
      ..mulParts(_p2h, _p2l)
      ..xorShr(29)
      ..mulParts(_p3h, _p3l)
      ..xorShr(32);

    final out = Uint8List(8);
    hash.writeBE(out, 0);
    return out;
  }
}
