// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:hashlib/hashlib.dart';
import 'package:pointycastle/key_derivators/scrypt.dart' as pc;
import 'package:pointycastle/export.dart' show ScryptParameters;

import 'package:microbench/microbench.dart';

import '_common.dart';

// every library gets the same Uint8List password and salt
final _password = Uint8List.fromList('long password'.codeUnits);
final _salt = Uint8List.fromList('secret salt'.codeUnits);

class HashlibBenchmark extends SyncBenchmark {
  final ScryptSecurity security;

  HashlibBenchmark(this.security) : super('hashlib', 0);

  @override
  Object? run() {
    return Scrypt.fromSecurity(
      security,
      salt: _salt,
      derivedKeyLength: 64,
    ).convert(_password);
  }
}

class PointyCastleBenchmark extends SyncBenchmark {
  final ScryptSecurity security;

  PointyCastleBenchmark(this.security) : super('PointyCastle', 0);

  @override
  Object? run() {
    final scrypt = pc.Scrypt();
    scrypt
        .init(ScryptParameters(security.N, security.r, security.p, 64, _salt));
    final out = Uint8List(64);
    scrypt.deriveKey(_password, 0, out, 0);
    return out;
  }
}

const levels = [
  ScryptSecurity.test,
  ScryptSecurity.little,
  ScryptSecurity.moderate,
  ScryptSecurity.good,
  ScryptSecurity.strong,
  ScryptSecurity.owasp,
];

Future<void> main(List<String> args) => microbench(args, () async {
      await measureTable<ScryptSecurity>(
        'scrypt',
        levels,
        (s) => s.name,
        {
          'scrypt': (s) => [
                HashlibBenchmark(s),
                unless(s == ScryptSecurity.strong, 'PointyCastle',
                    () => PointyCastleBenchmark(s)),
              ],
        },
        metric: Metric.runtime,
      );
    });
