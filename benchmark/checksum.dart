// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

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
    return hashlib.crc64.convert(input).bytes;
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

void main() async {
  for (final entry in {
    'CRC16': CRC16Benchmark.new,
    'CRC32': CRC32Benchmark.new,
    'CRC64': CRC64Benchmark.new,
    'Adler-32': Adler32Benchmark.new,
  }.entries) {
    print('--------- ${entry.key} ----------');
    for (int size in [5 << 20, 1 << 10, 10]) {
      print('---- message: ${formatSize(size)} ----');
      await entry.value(size, 'hashlib').measureRate();
      print('');
    }
  }
}
