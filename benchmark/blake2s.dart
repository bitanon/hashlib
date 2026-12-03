// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:cryptography/dart.dart' as cg;
import 'package:hashlib/hashlib.dart' as hashlib;

import '_base.dart';

class HashlibBenchmark extends SyncBenchmark {
  final Uint8List input;
  HashlibBenchmark(int size)
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
        super('hashlib', size);

  @override
  dynamic run() {
    return hashlib.blake2s256.convert(input).bytes;
  }
}

class CryptographyBenchmark extends SyncBenchmark {
  final Uint8List input;
  CryptographyBenchmark(int size)
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
        super('cryptography', size);

  @override
  dynamic run() {
    return cg.DartBlake2s().hashSync(input).bytes;
  }
}

void main() async {
  print('--------- BLAKE-2s ----------');
  for (int size in [5 << 20, 1 << 10, 10]) {
    print('---- message: ${formatSize(size)} ----');
    await HashlibBenchmark(size).measureDiff([
      CryptographyBenchmark(size),
    ]);
    print('');
  }
}
