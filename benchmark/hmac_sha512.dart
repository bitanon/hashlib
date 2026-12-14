// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as crypto;
import 'package:cryptography/cryptography.dart' as cg;
import 'package:cryptography/dart.dart' as cg;
import 'package:hashlib/hashlib.dart' as hashlib;

import 'package:microbench/microbench.dart';

import '_common.dart';

Random random = Random();

final key = Uint8List.fromList(List.generate(128, (i) => random.nextInt(256)));

class HashlibBenchmark extends SyncBenchmark {
  final Uint8List input;
  HashlibBenchmark(int size)
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
        super('hashlib', size);

  @override
  Object? run() {
    return hashlib.HMAC(hashlib.sha512).by(key).convert(input).bytes;
  }
}

class CryptoBenchmark extends SyncBenchmark {
  final Uint8List input;
  CryptoBenchmark(int size)
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
        super('crypto', size);

  @override
  Object? run() {
    return crypto.Hmac(crypto.sha512, key).convert(input).bytes;
  }
}

class CryptographyBenchmark extends SyncBenchmark {
  final Uint8List input;
  final secretKey = cg.SecretKeyData(key);
  CryptographyBenchmark(int size)
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
        super('cryptography', size);

  @override
  Object? run() {
    return const cg.DartHmac(cg.DartSha512()).calculateMacSync(input,
        secretKeyData: secretKey, nonce: const []).bytes;
  }
}

Future<void> main(List<String> args) => microbench(args, () async {
      await measureSizes('HMAC(SHA-512)', {
        'HMAC(SHA-512)': (size) => [
              HashlibBenchmark(size),
              CryptoBenchmark(size),
              CryptographyBenchmark(size),
            ],
      });
    });
