// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:crypto/crypto.dart' as crypto;
import 'package:cryptography/dart.dart' as cg;
import 'package:hash/hash.dart' as hash;
import 'package:hashlib/hashlib.dart' as hashlib;
import 'package:pointycastle/digests/sha256.dart' as pc;

import 'package:microbench/microbench.dart';

import '_common.dart';

class HashlibBenchmark extends SyncBenchmark {
  final Uint8List input;
  HashlibBenchmark(int size)
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
        super('hashlib', size);

  @override
  Object? run() {
    return hashlib.sha256.convert(input).bytes;
  }
}

class CryptoBenchmark extends SyncBenchmark {
  final Uint8List input;
  CryptoBenchmark(int size)
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
        super('crypto', size);

  @override
  Object? run() {
    return crypto.sha256.convert(input).bytes;
  }
}

class HashBenchmark extends SyncBenchmark {
  final Uint8List input;
  HashBenchmark(int size)
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
        super('hash', size);

  @override
  Object? run() {
    return hash.SHA256().update(input).digest();
  }
}

class PointyCastleBenchmark extends SyncBenchmark {
  final Uint8List input;
  PointyCastleBenchmark(int size)
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
        super('PointyCastle', size);

  @override
  Object? run() {
    final d = pc.SHA256Digest();
    return d.process(input);
  }
}

class CryptographyBenchmark extends SyncBenchmark {
  final Uint8List input;
  CryptographyBenchmark(int size)
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
        super('cryptography', size);

  @override
  Object? run() {
    return const cg.DartSha256().hashSync(input).bytes;
  }
}

Future<void> main(List<String> args) => microbench(args, () async {
      await measureSizes('SHA-256', {
        'SHA-256': (size) => [
              HashlibBenchmark(size),
              CryptoBenchmark(size),
              HashBenchmark(size),
              PointyCastleBenchmark(size),
              CryptographyBenchmark(size),
            ],
      });
    });
