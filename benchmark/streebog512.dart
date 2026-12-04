// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:hashlib/hashlib.dart' as hashlib;

import '_base.dart';

class HashlibBenchmark extends SyncBenchmark {
  final Uint8List input;
  HashlibBenchmark(int size)
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
        super('hashlib', size);

  @override
  dynamic run() {
    return hashlib.streebog512.convert(input).bytes;
  }
}

void main() async {
  print('--------- Streebog-512 ----------');
  for (int size in [5 << 20, 1 << 10, 10]) {
    print('---- message: ${formatSize(size)} ----');
    await HashlibBenchmark(size).measureDiff();
    print('');
  }
}
