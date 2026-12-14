// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:cryptography/cryptography.dart' as cg;
import 'package:cryptography/dart.dart' as cg;
import 'package:hashlib/hashlib.dart';
import 'package:pointycastle/export.dart' show Pbkdf2Parameters;
import 'package:pointycastle/pointycastle.dart' as pc;

import 'package:microbench/microbench.dart';

import '_common.dart';

// every library gets the same Uint8List password and salt
final _password = Uint8List.fromList('some password'.codeUnits);
final _salt = Uint8List.fromList('some salt'.codeUnits);

class HashlibBenchmark extends SyncBenchmark {
  final PBKDF2Security security;

  HashlibBenchmark(this.security) : super('hashlib', 0);

  @override
  Object? run() {
    return PBKDF2
        .fromSecurity(security, salt: _salt, keyLength: 64)
        .convert(_password);
  }
}

class PointyCastleBenchmark extends SyncBenchmark {
  final PBKDF2Security security;

  PointyCastleBenchmark(this.security) : super('PointyCastle', 0);

  @override
  Object? run() {
    var pbkdf2 = pc.KeyDerivator('SHA-256/HMAC/PBKDF2');
    pbkdf2.init(Pbkdf2Parameters(_salt, security.c, 64));
    var out = Uint8List(64);
    pbkdf2.deriveKey(_password, 0, out, 0);
    return out;
  }
}

class CryptographyBenchmark extends AsyncBenchmark {
  final PBKDF2Security security;

  CryptographyBenchmark(this.security) : super('cryptography', 0);

  @override
  Future<Object?> run() async {
    final pbkdf2 = cg.DartPbkdf2(
      macAlgorithm: const cg.DartHmac(cg.DartSha256()),
      iterations: security.c,
      bits: 64 * 8,
      // no 1 ms pause every 2000 iterations, which it adds by default
      pausePeriod: Duration.zero,
    );
    final key = await pbkdf2.deriveKey(
      secretKey: cg.SecretKey(_password),
      nonce: _salt,
    );
    return key.extractBytes();
  }
}

const levels = [
  PBKDF2Security.test,
  PBKDF2Security.little,
  PBKDF2Security.moderate,
  PBKDF2Security.good,
  PBKDF2Security.strong,
  PBKDF2Security.owasp,
];

Future<void> main(List<String> args) => microbench(args, () async {
      await measureTable<PBKDF2Security>(
        'PBKDF2',
        levels,
        (s) => s.name,
        {
          'PBKDF2-HMAC-SHA256': (s) => [
                HashlibBenchmark(s),
                unless(s == PBKDF2Security.strong, 'PointyCastle',
                    () => PointyCastleBenchmark(s)),
                unless(s == PBKDF2Security.strong, 'cryptography',
                    () => CryptographyBenchmark(s)),
              ],
        },
        metric: Metric.runtime,
      );
    });
