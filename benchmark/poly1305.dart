// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart' as cg;
import 'package:cryptography/dart.dart' as cg;
import 'package:hashlib/hashlib.dart' as hashlib;
import 'package:pointycastle/api.dart';
import 'package:pointycastle/macs/poly1305.dart' as pc;

import 'package:microbench/microbench.dart';

import '_common.dart';

Random random = Random();

final key = Uint8List.fromList(List.generate(16, (i) => random.nextInt(256)));
final secret =
    Uint8List.fromList(List.generate(16, (i) => random.nextInt(256)));

class HashlibBenchmark extends SyncBenchmark {
  final Uint8List input;
  final Uint8List keyData;
  HashlibBenchmark(int size)
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
        keyData = Uint8List.fromList([...key, ...secret]),
        super('hashlib', size);

  @override
  Object? run() {
    return hashlib.poly1305auth(input, keyData);
  }
}

class PointyCastleBenchmark extends SyncBenchmark {
  final Uint8List input;
  final Uint8List keyData;
  PointyCastleBenchmark(int size)
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
        keyData = Uint8List.fromList([...key, ...secret]),
        super('PointyCastle', size);

  @override
  Object? run() {
    final d = pc.Poly1305();
    d.init(KeyParameter(keyData));
    return d.process(input);
  }
}

class CryptographyBenchmark extends SyncBenchmark {
  // the same input type as the other libraries get
  final Uint8List input;
  final cg.SecretKeyData secretKey;
  CryptographyBenchmark(int size)
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
        secretKey = cg.SecretKeyData(Uint8List.fromList([...key, ...secret])),
        super('cryptography', size);

  @override
  Object? run() {
    return cg.DartPoly1305().calculateMacSync(input,
        secretKeyData: secretKey, nonce: const []).bytes;
  }
}

Future<void> main(List<String> args) => microbench(args, () async {
      await measureSizes('Poly1305', {
        'Poly1305': (size) => [
              HashlibBenchmark(size),
              PointyCastleBenchmark(size),
              CryptographyBenchmark(size),
            ],
      });
    });
