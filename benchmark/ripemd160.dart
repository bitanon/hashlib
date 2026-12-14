// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:hash/hash.dart' as hash;
import 'package:hashlib/hashlib.dart' as hashlib;
import 'package:pointycastle/digests/ripemd160.dart' as pc;

import 'package:microbench/microbench.dart';

import '_common.dart';

class HashlibBenchmark extends SyncBenchmark {
  final Uint8List input;
  HashlibBenchmark(int size)
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
        super('hashlib', size);

  @override
  Object? run() {
    return hashlib.ripemd160.convert(input).bytes;
  }
}

class HashBenchmark extends SyncBenchmark {
  final Uint8List input;
  HashBenchmark(int size)
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
        super('hash', size);

  @override
  Object? run() {
    return hash.RIPEMD160().update(input).digest();
  }
}

class PointyCastleBenchmark extends SyncBenchmark {
  final Uint8List input;
  PointyCastleBenchmark(int size)
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
        super('PointyCastle', size);

  @override
  Object? run() {
    final d = pc.RIPEMD160Digest();
    return d.process(input);
  }
}

Future<void> main(List<String> args) => microbench(args, () async {
      await measureSizes('RIPEMD-160', {
        'RIPEMD-160': (size) => [
              HashlibBenchmark(size),
              HashBenchmark(size),
              PointyCastleBenchmark(size),
            ],
      });
    });
