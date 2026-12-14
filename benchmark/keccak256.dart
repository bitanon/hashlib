// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:hashlib/hashlib.dart' as hashlib;
import 'package:pointycastle/digests/keccak.dart' as pc;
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
    return hashlib.keccak256.convert(input).bytes;
  }
}

class PointyCastleBenchmark extends SyncBenchmark {
  final Uint8List input;
  PointyCastleBenchmark(int size)
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
        super('PointyCastle', size);

  @override
  Object? run() {
    final d = pc.KeccakDigest(256);
    return d.process(input);
  }
}

class Sha3Benchmark extends SyncBenchmark {
  final Uint8List input;
  Sha3Benchmark(int size)
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
        super('sha3', size);

  @override
  Object? run() {
    return sha3pkg
        .SHA3(256, sha3pkg.KECCAK_PADDING, 256)
        .update(input)
        .digest();
  }
}

Future<void> main(List<String> args) => microbench(args, () async {
      await measureSizes('Keccak-256', {
        'Keccak-256': (size) => [
              HashlibBenchmark(size),
              PointyCastleBenchmark(size),
              Sha3Benchmark(size),
            ],
      });
    });
