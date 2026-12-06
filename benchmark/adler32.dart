// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:archive/archive.dart' as archive;
import 'package:hashlib/hashlib.dart' as hashlib;

import 'package:microbench/microbench.dart';

import '_common.dart';

class HashlibBenchmark extends SyncBenchmark {
  final String input;
  HashlibBenchmark(int size)
      : input = String.fromCharCodes(List.filled(size, 0x3f)),
        super('hashlib', size);

  @override
  Object? run() {
    return hashlib.adler32code(input);
  }
}

class ArchiveBenchmark extends SyncBenchmark {
  final String input;
  ArchiveBenchmark(int size)
      : input = String.fromCharCodes(List.filled(size, 0x3f)),
        super('archive', size);

  @override
  Object? run() {
    return archive.getAdler32(input.codeUnits);
  }
}

void main(List<String> args) => runMain(args, () async {
      await measureSizes('Adler-32', {
        'Adler-32': (size) => [
              HashlibBenchmark(size),
              ArchiveBenchmark(size),
            ],
      });
    });
