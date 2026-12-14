// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:crypto/crypto.dart' as crypto;
import 'package:hashlib/hashlib.dart' as hashlib;
import 'package:pointycastle/digests/sha512t.dart' as pc;

import 'package:microbench/microbench.dart';

import '_common.dart';

class HashlibBenchmark extends SyncBenchmark {
  final Uint8List input;
  HashlibBenchmark(int size)
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
        super('hashlib', size);

  @override
  Object? run() {
    return hashlib.sha512t224.convert(input).bytes;
  }
}

class CryptoBenchmark extends SyncBenchmark {
  final Uint8List input;
  CryptoBenchmark(int size)
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
        super('crypto', size);

  @override
  Object? run() {
    return crypto.sha512224.convert(input).bytes;
  }
}

class PointyCastleBenchmark extends SyncBenchmark {
  final Uint8List input;
  PointyCastleBenchmark(int size)
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
        super('PointyCastle', size);

  @override
  Object? run() {
    final d = pc.SHA512tDigest(28);
    return d.process(input);
  }
}

Future<void> main(List<String> args) => microbench(args, () async {
      await measureSizes('SHA-512/224', {
        'SHA-512/224': (size) => [
              HashlibBenchmark(size),
              CryptoBenchmark(size),
              PointyCastleBenchmark(size),
            ],
      });
    });
