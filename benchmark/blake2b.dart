// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:cryptography/dart.dart' as cg;
import 'package:hashlib/hashlib.dart' as hashlib;
import 'package:pointycastle/digests/blake2b.dart' as pc;

import 'package:microbench/microbench.dart';

import '_common.dart';

class HashlibBenchmark extends SyncBenchmark {
  final Uint8List input;
  HashlibBenchmark(int size)
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
        super('hashlib', size);

  @override
  Object? run() {
    return hashlib.blake2b512.convert(input).bytes;
  }
}

class PointyCastleBenchmark extends SyncBenchmark {
  final Uint8List input;
  PointyCastleBenchmark(int size)
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
        super('PointyCastle', size);

  @override
  Object? run() {
    final d = pc.Blake2bDigest();
    return d.process(input);
  }
}

class CryptographyBenchmark extends SyncBenchmark {
  final Uint8List input;
  CryptographyBenchmark(int size)
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
        super('cryptography', size);

  @override
  Object? run() {
    return cg.DartBlake2b().hashSync(input).bytes;
  }
}

Future<void> main(List<String> args) => microbench(args, () async {
      await measureSizes('BLAKE-2b', {
        'BLAKE-2b': (size) => [
              HashlibBenchmark(size),
              PointyCastleBenchmark(size),
              CryptographyBenchmark(size),
            ],
      });
    });
