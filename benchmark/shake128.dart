// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:hashlib/hashlib.dart' as hashlib;
import 'package:pointycastle/digests/shake.dart' as pc;
import 'package:sha3/sha3.dart' as sha3pkg;

import 'package:microbench/microbench.dart';

import '_common.dart';

class HashlibBenchmark extends SyncBenchmark {
  final Uint8List input;
  HashlibBenchmark(int size)
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
        super('hashlib', size);

  @override
  Object? run() {
    return hashlib.shake128_256.convert(input).bytes;
  }
}

class PointyCastleBenchmark extends SyncBenchmark {
  final Uint8List input;
  PointyCastleBenchmark(int size)
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
        super('PointyCastle', size);

  @override
  Object? run() {
    // 256-bit output, like `hashlib.shake128_256`
    final d = pc.SHAKEDigest(128);
    d.update(input, 0, input.length);
    final out = Uint8List(32);
    d.doFinalRange(out, 0, 32);
    return out;
  }
}

class Sha3Benchmark extends SyncBenchmark {
  final Uint8List input;
  Sha3Benchmark(int size)
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
        super('sha3', size);

  @override
  Object? run() {
    // 256-bit output, like `hashlib.shake128_256`
    return sha3pkg.SHA3(128, sha3pkg.SHAKE_PADDING, 256).update(input).digest();
  }
}

Future<void> main(List<String> args) => microbench(args, () async {
      await measureSizes('SHAKE-128', {
        'SHAKE-128': (size) => [
              HashlibBenchmark(size),
              PointyCastleBenchmark(size),
              Sha3Benchmark(size),
            ],
      });
    });
