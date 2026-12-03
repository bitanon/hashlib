// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:hashlib/hashlib.dart' as hashlib;
import 'package:pointycastle/digests/shake.dart' as pc;
import 'package:sha3/sha3.dart' as sha3pkg;

import '_base.dart';

class HashlibBenchmark extends SyncBenchmark {
  final Uint8List input;
  HashlibBenchmark(int size)
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
        super('hashlib', size);

  @override
  dynamic run() {
    return hashlib.shake256_512.convert(input).bytes;
  }
}

class PointyCastleBenchmark extends SyncBenchmark {
  final Uint8List input;
  PointyCastleBenchmark(int size)
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
        super('PointyCastle', size);

  @override
  dynamic run() {
    // 512-bit output, like `hashlib.shake256_512`
    final d = pc.SHAKEDigest(256);
    d.update(input, 0, input.length);
    final out = Uint8List(64);
    d.doFinalRange(out, 0, 64);
    return out;
  }
}

class Sha3Benchmark extends SyncBenchmark {
  final Uint8List input;
  Sha3Benchmark(int size)
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
        super('sha3', size);

  @override
  dynamic run() {
    // 512-bit output, like `hashlib.shake256_512`
    return sha3pkg.SHA3(256, sha3pkg.SHAKE_PADDING, 512).update(input).digest();
  }
}

void main() async {
  print('--------- SHAKE-256 ----------');
  for (int size in [5 << 20, 1 << 10, 10]) {
    print('---- message: ${formatSize(size)} ----');
    await HashlibBenchmark(size).measureDiff([
      Sha3Benchmark(size),
      PointyCastleBenchmark(size),
    ]);
    print('');
  }
}
