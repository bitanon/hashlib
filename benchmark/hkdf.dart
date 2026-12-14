// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:hashlib/hashlib.dart';
import 'package:pointycastle/export.dart' show HkdfParameters;
import 'package:pointycastle/pointycastle.dart' as pc;

import 'package:microbench/microbench.dart';

import '_common.dart';

final _ikm = Uint8List.fromList(List.generate(32, (i) => i));
final _salt = Uint8List.fromList(List.generate(32, (i) => 255 - i));
final _info = Uint8List.fromList("hashlib hkdf benchmark".codeUnits);

class HashlibBenchmark extends SyncBenchmark {
  HashlibBenchmark(int size) : super('hashlib', size);

  // built in run(), like the PointyCastle derivator
  @override
  Object? run() =>
      sha256.hkdf(salt: _salt, info: _info, keyLength: size).convert(_ikm);
}

class PointyCastleBenchmark extends SyncBenchmark {
  PointyCastleBenchmark(int size) : super('PointyCastle', size);

  @override
  Object? run() {
    final kdf = pc.KeyDerivator('SHA-256/HKDF');
    kdf.init(HkdfParameters(_ikm, size, _salt, _info));
    return kdf.process(Uint8List(0));
  }
}

/// Derived key lengths: one hash output, a few blocks, and the most
/// HKDF-SHA256 allows (255 x 32 bytes).
const keySizes = [32, 256, 8160];

Future<void> main(List<String> args) => microbench(args, () async {
      await measureSizes(
        'HKDF',
        {
          'HKDF-SHA256': (size) => [
                HashlibBenchmark(size),
                PointyCastleBenchmark(size),
              ],
        },
        sizes: keySizes,
        unit: 'key',
      );
    });
