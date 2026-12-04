// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:archive/archive.dart' as archive;
import 'package:hashlib/hashlib.dart' as hashlib;

import '_base.dart';

class HashlibBenchmark extends SyncBenchmark {
  final String input;
  HashlibBenchmark(int size)
      : input = String.fromCharCodes(List.filled(size, 0x3f)),
        super('hashlib', size);

  @override
  dynamic run() {
    // CRC-64/XZ, the variant `archive` implements
    return hashlib.crc64code(input, params: hashlib.CRC64Params.xz);
  }
}

class ArchiveBenchmark extends SyncBenchmark {
  final String input;
  ArchiveBenchmark(int size)
      : input = String.fromCharCodes(List.filled(size, 0x3f)),
        super('archive', size);

  @override
  dynamic run() {
    return archive.getCrc64(input.codeUnits);
  }
}

void main() async {
  print('--------- CRC64 ----------');
  for (int size in [5 << 20, 1 << 10, 10]) {
    print('---- message: ${formatSize(size)} ----');
    await HashlibBenchmark(size).measureDiff([
      ArchiveBenchmark(size),
    ]);
    print('');
  }
}
