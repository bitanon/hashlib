// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:hashlib/hashlib.dart' as hashlib;
import 'package:pointycastle/digests/shake.dart' as pc;

import '_base.dart';

class HashlibBenchmark extends SyncBenchmark {
  final List<int> input;
  HashlibBenchmark(int size)
      : input = List.filled(size, 0x3f),
        super('hashlib', size);

  @override
  dynamic run() {
    return hashlib.shake128_256.convert(input).bytes;
  }
}

class PointyCastleBenchmark extends SyncBenchmark {
  final Uint8List input;
  PointyCastleBenchmark(int size)
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
        super('PointyCastle', size);

  @override
  dynamic run() {
    // 256-bit output, like `hashlib.shake128_256`
    final d = pc.SHAKEDigest(128);
    d.update(input, 0, input.length);
    final out = Uint8List(32);
    d.doFinalRange(out, 0, 32);
    return out;
  }
}

void main() async {
  print('--------- SHAKE-128 ----------');
  for (int size in [5 << 20, 1 << 10, 10]) {
    print('---- message: ${formatSize(size)} ----');
    await HashlibBenchmark(size).measureDiff([
      PointyCastleBenchmark(size),
    ]);
    print('');
  }
}
