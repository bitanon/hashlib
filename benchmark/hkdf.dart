// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:hashlib/hashlib.dart';
import 'package:pointycastle/export.dart' show HkdfParameters;
import 'package:pointycastle/pointycastle.dart' as pc;

import '_base.dart';

final _ikm = Uint8List.fromList(List.generate(32, (i) => i));
final _salt = Uint8List.fromList(List.generate(32, (i) => 255 - i));
final _info = Uint8List.fromList("hashlib hkdf benchmark".codeUnits);

class HashlibBenchmark extends SyncBenchmark {
  HashlibBenchmark(int size) : super('hashlib', size);

  // built in run(), like the PointyCastle derivator
  @override
  dynamic run() =>
      sha256.hkdf(salt: _salt, info: _info, keyLength: size).convert(_ikm);
}

class PointyCastleBenchmark extends SyncBenchmark {
  PointyCastleBenchmark(int size) : super('PointyCastle', size);

  @override
  dynamic run() {
    final kdf = pc.KeyDerivator('SHA-256/HKDF');
    kdf.init(HkdfParameters(_ikm, size, _salt, _info));
    return kdf.process(Uint8List(0));
  }
}

void main() {
  print('--------- HKDF-SHA256 ----------');
  for (final size in [32, 256, 8160]) {
    HashlibBenchmark(size).measureDiff([
      PointyCastleBenchmark(size),
    ]);
  }
}
