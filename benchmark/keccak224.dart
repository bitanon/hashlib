// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:hashlib/hashlib.dart' as hashlib;
import 'package:pointycastle/digests/keccak.dart' as pc;
import 'package:sha3/sha3.dart' as sha3pkg;

import '_base.dart';

class HashlibBenchmark extends SyncBenchmark {
  final Uint8List input;
  HashlibBenchmark(int size)
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
        super('hashlib', size);

  @override
  dynamic run() {
    return hashlib.keccak224.convert(input).bytes;
  }
}

class PointyCastleBenchmark extends SyncBenchmark {
  final Uint8List input;
  PointyCastleBenchmark(int size)
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
        super('PointyCastle', size);

  @override
  dynamic run() {
    final d = pc.KeccakDigest(224);
    return d.process(input);
  }
}

class Sha3Benchmark extends SyncBenchmark {
  final Uint8List input;
  Sha3Benchmark(int size)
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
        super('sha3', size);

  @override
  dynamic run() {
    return sha3pkg
        .SHA3(224, sha3pkg.KECCAK_PADDING, 224)
        .update(input)
        .digest();
  }
}

void main() async {
  print('--------- Keccak-224 ----------');
  for (int size in [5 << 20, 1 << 10, 10]) {
    print('---- message: ${formatSize(size)} ----');
    await HashlibBenchmark(size).measureDiff([
      Sha3Benchmark(size),
      PointyCastleBenchmark(size),
    ]);
    print('');
  }
}
