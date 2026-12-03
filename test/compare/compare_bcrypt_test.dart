// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// ignore_for_file: library_annotations

@Tags(['vm-only'])

import 'dart:convert';

import 'package:bcrypt/bcrypt.dart' as bc;
import 'package:hashlib/hashlib.dart';
import 'package:hashlib/random.dart';
import 'package:test/test.dart';

// Differential tests of bcrypt against package:bcrypt.
void main() {
  group('bcrypt package comparison', () {
    // ASCII passwords; package:bcrypt rejects any longer than 72 bytes
    String password(int n) => randomString(n, numeric: true, lower: true);

    test('same hash from the same salt', () {
      for (final version in ['2a', '2b', '2y']) {
        for (final n in [1, 5, 20, 55, 71, 72]) {
          final pw = password(n);
          final salt = bc.BCrypt.gensalt(prefix: '\$$version', logRounds: 4);
          expect(bcrypt(utf8.encode(pw), salt), bc.BCrypt.hashpw(pw, salt),
              reason: 'Version: $version, password length: $n');
        }
      }
    });

    test('each verifies the other', () {
      for (final n in [1, 8, 32, 72]) {
        final pw = password(n);
        final ours = bcrypt(utf8.encode(pw), bcryptSalt(nb: 4));
        expect(bc.BCrypt.checkpw(pw, ours), isTrue, reason: ours);
        final theirs = bc.BCrypt.hashpw(
            pw, bc.BCrypt.gensalt(prefix: r'$2b', logRounds: 4));
        expect(bcryptVerify(theirs, utf8.encode(pw)), isTrue, reason: theirs);
        expect(bcryptVerify(theirs, utf8.encode('!$pw')), isFalse);
      }
    });
  });
}
