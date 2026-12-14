// Copyright (c) 2024, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:bcrypt/bcrypt.dart' as bc;
import 'package:hashlib/hashlib.dart';
import 'package:hashlib/random.dart';

import 'package:microbench/microbench.dart';

import '_common.dart';

class HashlibBenchmark extends SyncBenchmark {
  final salt = randomBytes(16);
  final BcryptSecurity security;
  // package:bcrypt takes only a String password
  final password = Uint8List.fromList('long password'.codeUnits);

  HashlibBenchmark(this.security) : super('hashlib', 0);

  @override
  Object? run() {
    return bcryptDigest(password, salt: salt, security: security);
  }
}

class BcryptPackageBenchmark extends SyncBenchmark {
  final BcryptSecurity security;
  final String salt;

  BcryptPackageBenchmark(this.security)
      : salt = bc.BCrypt.gensalt(prefix: r'$2b', logRounds: security.nb),
        super('bcrypt', 0);

  @override
  Object? run() {
    return bc.BCrypt.hashpw('long password', salt);
  }
}

const levels = [
  BcryptSecurity.test,
  BcryptSecurity.little,
  BcryptSecurity.moderate,
  BcryptSecurity.good,
  BcryptSecurity.strong,
  BcryptSecurity.owasp,
];

Future<void> main(List<String> args) => microbench(args, () async {
      await measureTable<BcryptSecurity>(
        'bcrypt',
        levels,
        (s) => s.name,
        {
          'bcrypt': (s) => [
                HashlibBenchmark(s),
                // package:bcrypt rejects a cost below 4, as `test` has
                unless(s.nb < 4 || s == BcryptSecurity.strong, 'bcrypt',
                    () => BcryptPackageBenchmark(s)),
              ],
        },
        metric: Metric.runtime,
      );
    });
