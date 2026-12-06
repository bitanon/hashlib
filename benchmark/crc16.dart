// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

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
    return hashlib.crc16code(input);
  }
}

void main(List<String> args) => runMain(args, () async {
      await measureSizes('CRC16', {
        'CRC16': (size) => [
              HashlibBenchmark(size),
            ],
      });
    });
