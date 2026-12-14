// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:hashlib/hashlib.dart' as hashlib;
import 'package:xxh3/xxh3.dart' as xxh3pkg;

import 'package:microbench/microbench.dart';

import '_common.dart';

class HashlibBenchmark extends SyncBenchmark {
  // the same input type as the xxh3 package gets
  final Uint8List input;
  HashlibBenchmark(int size)
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
        super('hashlib', size);

  @override
  Object? run() {
    // an int, as the xxh3 package returns
    return hashlib.xxh3.codeBytes(input);
  }
}

class Xxh3PackageBenchmark extends SyncBenchmark {
  final Uint8List input;
  Xxh3PackageBenchmark(int size)
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
        super('xxh3', size);

  @override
  Object? run() {
    return xxh3pkg.xxh3(input);
  }
}

Future<void> main(List<String> args) => microbench(args, () async {
      await measureSizes('XXH3', {
        'XXH3': (size) => [
              HashlibBenchmark(size),
              Xxh3PackageBenchmark(size),
            ],
      });
    });
