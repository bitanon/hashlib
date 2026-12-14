// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:archive/archive.dart' as archive;
import 'package:hashlib/hashlib.dart' as hashlib;

import 'package:microbench/microbench.dart';

import '_common.dart';

class HashlibBenchmark extends SyncBenchmark {
  final Uint8List input;
  HashlibBenchmark(int size)
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
        super('hashlib', size);

  @override
  Object? run() {
    // CRC-64/XZ, the variant `archive` implements
    return hashlib.CRC64(hashlib.CRC64Params.xz).codeBytes(input);
  }
}

class ArchiveBenchmark extends SyncBenchmark {
  final Uint8List input;
  ArchiveBenchmark(int size)
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
        super('archive', size);

  @override
  Object? run() {
    return archive.getCrc64(input);
  }
}

Future<void> main(List<String> args) => microbench(args, () async {
      await measureSizes('CRC64', {
        'CRC64': (size) => [
              HashlibBenchmark(size),
              ArchiveBenchmark(size),
            ],
      });
    });
