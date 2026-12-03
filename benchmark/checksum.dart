// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:archive/archive.dart' as archive;
import 'package:hashlib/hashlib.dart' as hashlib;

import '_base.dart';

class CRC16Benchmark extends SyncBenchmark {
  final List<int> input;
  CRC16Benchmark(int size, [String name = 'CRC16'])
      : input = List.filled(size, 0x3f),
        super(name, size);

  @override
  dynamic run() {
    return hashlib.crc16.convert(input).bytes;
  }
}

class CRC32Benchmark extends SyncBenchmark {
  final List<int> input;
  CRC32Benchmark(int size, [String name = 'CRC32'])
      : input = List.filled(size, 0x3f),
        super(name, size);

  @override
  dynamic run() {
    return hashlib.crc32.convert(input).bytes;
  }
}

class CRC64Benchmark extends SyncBenchmark {
  final List<int> input;
  CRC64Benchmark(int size, [String name = 'CRC64'])
      : input = List.filled(size, 0x3f),
        super(name, size);

  @override
  dynamic run() {
    // CRC-64/XZ, the variant `archive` implements
    return const hashlib.CRC64(hashlib.CRC64Params.xz).convert(input).bytes;
  }
}

class Adler32Benchmark extends SyncBenchmark {
  final List<int> input;
  Adler32Benchmark(int size, [String name = 'Adler32'])
      : input = List.filled(size, 0x3f),
        super(name, size);

  @override
  dynamic run() {
    return hashlib.adler32.convert(input).bytes;
  }
}

class ArchiveCRC32Benchmark extends SyncBenchmark {
  final List<int> input;
  ArchiveCRC32Benchmark(int size)
      : input = List.filled(size, 0x3f),
        super('archive', size);

  @override
  dynamic run() {
    return archive.getCrc32(input);
  }
}

class ArchiveCRC64Benchmark extends SyncBenchmark {
  final List<int> input;
  ArchiveCRC64Benchmark(int size)
      : input = List.filled(size, 0x3f),
        super('archive', size);

  @override
  dynamic run() {
    return archive.getCrc64(input);
  }
}

class ArchiveAdler32Benchmark extends SyncBenchmark {
  final List<int> input;
  ArchiveAdler32Benchmark(int size)
      : input = List.filled(size, 0x3f),
        super('archive', size);

  @override
  dynamic run() {
    return archive.getAdler32(input);
  }
}

void main() async {
  final peers = <String, SyncBenchmark Function(int)>{
    'CRC32': ArchiveCRC32Benchmark.new,
    'CRC64': ArchiveCRC64Benchmark.new,
    'Adler-32': ArchiveAdler32Benchmark.new,
  };
  for (final entry in {
    'CRC16': CRC16Benchmark.new,
    'CRC32': CRC32Benchmark.new,
    'CRC64': CRC64Benchmark.new,
    'Adler-32': Adler32Benchmark.new,
  }.entries) {
    print('--------- ${entry.key} ----------');
    for (int size in [5 << 20, 1 << 10, 10]) {
      print('---- message: ${formatSize(size)} ----');
      final peer = peers[entry.key];
      await entry.value(size, 'hashlib').measureDiff([
        if (peer != null) peer(size),
      ]);
      print('');
    }
  }
}
