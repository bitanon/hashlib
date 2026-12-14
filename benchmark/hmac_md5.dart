// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as crypto;
import 'package:hash/hash.dart' as hash;
import 'package:hashlib/hashlib.dart' as hashlib;

import 'package:microbench/microbench.dart';

import '_common.dart';

Random random = Random();

final key = Uint8List.fromList(List.generate(64, (i) => random.nextInt(256)));

class HashlibBenchmark extends SyncBenchmark {
  final Uint8List input;
  HashlibBenchmark(int size)
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
        super('hashlib', size);

  @override
  Object? run() {
    return hashlib.HMAC(hashlib.md5).by(key).convert(input).bytes;
  }
}

class CryptoBenchmark extends SyncBenchmark {
  final Uint8List input;
  CryptoBenchmark(int size)
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
        super('crypto', size);

  @override
  Object? run() {
    return crypto.Hmac(crypto.md5, key).convert(input).bytes;
  }
}

class HashBenchmark extends SyncBenchmark {
  final Uint8List input;
  HashBenchmark(int size)
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
        super('hash', size);

  @override
  Object? run() {
    return hash.Hmac(hash.MD5(), key).update(input).digest();
  }
}

Future<void> main(List<String> args) => microbench(args, () async {
      await measureSizes('HMAC(MD5)', {
        'HMAC(MD5)': (size) => [
              HashlibBenchmark(size),
              CryptoBenchmark(size),
              HashBenchmark(size),
            ],
      });
    });
