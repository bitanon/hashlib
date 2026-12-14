// Copyright (c) 2024, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:hashlib/src/core/mac_base.dart';
import 'package:hashlib/src/hmac.dart';
import 'package:hashlib/src/md5.dart';
import 'package:hashlib/src/sha1.dart';
import 'package:hashlib/src/sha256.dart';
import 'package:hashlib/src/sha3_256.dart';
import 'package:hashlib/src/sha512.dart';

import 'pbkdf2.dart';

/// This contains some recommended parameters for [PBKDF2] algorithm.
///
/// Each preset derives one block of its hash, such as 32 bytes for SHA-256:
/// every further block would cost the defender another pass of the
/// iterations, while an attacker needs only the first.
///
/// {@category Key derivation}
final class PBKDF2Security {
  /// A descriptive name for this security profile.
  final String name;

  /// The number of iterations
  final int c;

  /// The length of the derived key
  final int dklen;

  /// The underlying algorithm
  final MACHash mac;

  /// Creates a custom [PBKDF2Security] profile.
  ///
  /// Parameters:
  /// - [name] is a descriptive name for this profile.
  /// - [c] is the number of iterations.
  /// - [mac] is the underlying [MACHash] (e.g. an HMAC instance).
  /// - [dklen] is the length of the derived key in bytes.
  const PBKDF2Security(
    this.name, {
    required this.c,
    required this.mac,
    required this.dklen,
  });

  /// Provides a very low security. Use it only for test purposes.
  ///
  /// It uses MD5/HMAC algorithm with a cost of 10.
  ///
  /// **WARNING: Not recommended for general use.**
  static const test = PBKDF2Security('test', mac: HMAC(md5), c: 10, dklen: 16);

  /// Provides low security. Can be used on low-end devices.
  ///
  /// It uses SHA3-256/HMAC algorithm with 100 iterations.
  ///
  /// **WARNING: Not recommended for general use.**
  static const little =
      PBKDF2Security('little', mac: HMAC(sha3_256), c: 100, dklen: 32);

  /// Provides moderate security.
  ///
  /// It uses SHA-256/HMAC algorithm with 3,000 iterations.
  ///
  /// **WARNING: Below the [OWASP][link] minimum for passwords; prefer
  /// [owasp2].**
  ///
  /// [link]: https://cheatsheetseries.owasp.org/cheatsheets/Password_Storage_Cheat_Sheet.html
  static const moderate =
      PBKDF2Security('moderate', mac: hmac_sha256, c: 3000, dklen: 32);

  /// Provides good security.
  ///
  /// It uses SHA-256/HMAC algorithm with 50,000 iterations and a 32-byte key.
  ///
  /// **WARNING: Below the [OWASP][link] minimum for passwords; prefer
  /// [owasp2].**
  ///
  /// [link]: https://cheatsheetseries.owasp.org/cheatsheets/Password_Storage_Cheat_Sheet.html
  static const good =
      PBKDF2Security('good', mac: hmac_sha256, c: 50000, dklen: 32);

  /// Provides strong security. It uses similar parameters as [owasp2].
  ///
  /// It uses SHA-256/HMAC algorithm with 600,000 iterations and a 32-byte
  /// key.
  static const strong =
      PBKDF2Security('strong', mac: HMAC(sha256), c: 600000, dklen: 32);

  /// Provides strong security recommended by [OWASP][link].
  ///
  /// It uses SHA1/HMAC algorithm with 1,300,000 iterations and a 20-byte key.
  ///
  /// [link]: https://cheatsheetseries.owasp.org/cheatsheets/Password_Storage_Cheat_Sheet.html
  static const owasp =
      PBKDF2Security('owasp1', mac: HMAC(sha1), c: 1300000, dklen: 20);

  /// Provides strong security recommended by [OWASP][link].
  ///
  /// It uses SHA-256/HMAC algorithm with 600,000 iterations and a 32-byte
  /// key.
  ///
  /// [link]: https://cheatsheetseries.owasp.org/cheatsheets/Password_Storage_Cheat_Sheet.html
  static const owasp2 =
      PBKDF2Security('owasp2', mac: HMAC(sha256), c: 600000, dklen: 32);

  /// Provides strong security recommended by [OWASP][link].
  ///
  /// It uses SHA-512/HMAC algorithm with 210,000 iterations and a 64-byte key.
  ///
  /// [link]: https://cheatsheetseries.owasp.org/cheatsheets/Password_Storage_Cheat_Sheet.html
  static const owasp3 =
      PBKDF2Security('owasp3', mac: HMAC(sha512), c: 210000, dklen: 64);
}
