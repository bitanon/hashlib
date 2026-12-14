// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:argon2/argon2.dart' as argon2;
import 'package:cryptography/cryptography.dart' as cg;
import 'package:cryptography/dart.dart' as cg;
import 'package:hashlib/hashlib.dart';

import 'package:microbench/microbench.dart';

import '_common.dart';

// every library gets the same Uint8List password and salt
final _password = Uint8List.fromList('password'.codeUnits);
final _salt = Uint8List.fromList('some salt'.codeUnits);

class HashlibArgon2iBenchmark extends SyncBenchmark {
  final Argon2Security security;

  HashlibArgon2iBenchmark(this.security) : super('hashlib', 0);

  @override
  Object? run() {
    return Argon2(
      hashLength: 24,
      iterations: security.t,
      memorySizeKB: security.m,
      parallelism: security.p,
      salt: _salt,
      type: Argon2Type.argon2i,
    ).convert(_password);
  }
}

class HashlibArgon2dBenchmark extends SyncBenchmark {
  final Argon2Security security;

  HashlibArgon2dBenchmark(this.security) : super('hashlib', 0);

  @override
  Object? run() {
    return Argon2(
      hashLength: 24,
      iterations: security.t,
      memorySizeKB: security.m,
      parallelism: security.p,
      salt: _salt,
      type: Argon2Type.argon2d,
    ).convert(_password);
  }
}

class HashlibArgon2idBenchmark extends SyncBenchmark {
  final Argon2Security security;

  HashlibArgon2idBenchmark(this.security) : super('hashlib', 0);

  @override
  Object? run() {
    return Argon2(
      hashLength: 24,
      iterations: security.t,
      memorySizeKB: security.m,
      parallelism: security.p,
      salt: _salt,
      type: Argon2Type.argon2id,
    ).convert(_password);
  }
}

class Argon2Argon2idBenchmark extends SyncBenchmark {
  final Argon2Security security;

  Argon2Argon2idBenchmark(this.security) : super('argon2', 0);

  @override
  Object? run() {
    var parameters = argon2.Argon2Parameters(
      argon2.Argon2Parameters.ARGON2_id,
      _salt,
      version: argon2.Argon2Parameters.ARGON2_VERSION_13,
      iterations: security.t,
      memory: security.m,
      lanes: security.p,
    );
    var instance = argon2.Argon2BytesGenerator();
    instance.init(parameters);
    var res = Uint8List(24);
    instance.generateBytes(_password, res, 0, res.length);
    return res;
  }
}

typedef _CryptographyArgon2id = cg.DartArgon2id Function({
  required int parallelism,
  required int memory,
  required int iterations,
  required int hashLength,
  int? maxIsolates,
});

/// Builds the cryptography row for [security], when available.
///
/// Cryptography 2.5 on Dart 3.0 has an unfinished Argon2id implementation
/// with a different constructor, so its cells are empty.
Benchmark cryptographyArgon2id(Argon2Security security) {
  final Function constructor = cg.DartArgon2id.new;
  if (security == Argon2Security.strong ||
      constructor is! _CryptographyArgon2id) {
    return SkippedBenchmark('cryptography');
  }
  return _CryptographyArgon2idBenchmark(security, constructor);
}

class _CryptographyArgon2idBenchmark extends AsyncBenchmark {
  final Argon2Security security;
  final _CryptographyArgon2id constructor;

  _CryptographyArgon2idBenchmark(this.security, this.constructor)
      : super('cryptography', 0);

  @override
  Future<Object?> run() async {
    final algo = constructor(
      parallelism: security.p,
      memory: security.m,
      iterations: security.t,
      hashLength: 24,
      maxIsolates: 0, // single-threaded, like the others
    );
    final key = await algo.deriveKey(
      secretKey: cg.SecretKey(_password),
      nonce: _salt,
    );
    return key.extractBytes();
  }
}

const levels = [
  Argon2Security.test,
  Argon2Security.little,
  Argon2Security.moderate,
  Argon2Security.good,
  Argon2Security.strong,
  Argon2Security.owasp,
];

Future<void> main(List<String> args) => microbench(args, () async {
      await measureTable<Argon2Security>(
        'Argon2',
        levels,
        (s) => s.name,
        {
          'Argon2id': (s) => [
                HashlibArgon2idBenchmark(s),
                unless(s == Argon2Security.strong, 'argon2',
                    () => Argon2Argon2idBenchmark(s)),
                cryptographyArgon2id(s),
              ],
          'Argon2i': (s) => [HashlibArgon2iBenchmark(s)],
          'Argon2d': (s) => [HashlibArgon2dBenchmark(s)],
        },
        metric: Metric.runtime,
      );
    });
