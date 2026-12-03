// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as crypto;
import 'package:hash/hash.dart' as hash;
import 'package:hashlib/hashlib.dart' as hashlib;

import '_base.dart';

Random random = Random();

final key = Uint8List.fromList(List.generate(64, (i) => random.nextInt(256)));

class HashlibBenchmark extends SyncBenchmark {
  final Uint8List input;
  HashlibBenchmark(int size)
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
        super('hashlib', size);

  @override
  dynamic run() {
    return hashlib.HMAC(hashlib.md5).by(key).convert(input).bytes;
  }
}

class CryptoBenchmark extends SyncBenchmark {
  final Uint8List input;
  CryptoBenchmark(int size)
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
        super('crypto', size);

  @override
  dynamic run() {
    return crypto.Hmac(crypto.md5, key).convert(input).bytes;
  }
}

class HashBenchmark extends SyncBenchmark {
  final Uint8List input;
  HashBenchmark(int size)
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
        super('hash', size);

  @override
  dynamic run() {
    return hash.Hmac(hash.MD5(), key).update(input).digest();
  }
}

void main() async {
  print('------- HMAC(MD5) --------');
  for (int size in [5 << 20, 1 << 10, 10]) {
    print('---- message: ${formatSize(size)} ----');
    await HashlibBenchmark(size).measureDiff([
      CryptoBenchmark(size),
      HashBenchmark(size),
    ]);
    print('');
  }
}
