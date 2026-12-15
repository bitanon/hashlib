// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:hashlib/src/algorithms/pbkdf2/pbkdf2.dart';
import 'package:hashlib/src/algorithms/pbkdf2/security.dart';
import 'package:hashlib/src/core/block_hash.dart';
import 'package:hashlib/src/core/hash_digest.dart';
import 'package:hashlib/src/core/mac_base.dart';
import 'package:hashlib/src/hmac.dart';
import 'package:hashlib/src/sha256.dart';

export 'algorithms/pbkdf2/pbkdf2.dart' show PBKDF2;
export 'algorithms/pbkdf2/security.dart' show PBKDF2Security;

/// Extension to the HashBase to get an [PBKDF2] instance
///
/// {@category Key derivation}
extension PBKDF2onMACHashBase on MACHash {
  /// Creates a [PBKDF2] instance that uses this MAC.
  ///
  /// Parameters:
  /// - [salt] should be a new random salt for each password.
  /// - [iterations] is the work factor. OWASP asks for at least 600,000 with
  ///   SHA-256, 210,000 with SHA-512 and 1,300,000 with SHA-1.
  /// - [keyLength] is the length of the derived key in bytes. Default: 64.
  ///   A key no longer than the hash output (32 bytes for SHA-256) costs one
  ///   pass of the [iterations]; each further block costs another.
  ///
  /// For a preset, use [PBKDF2.fromSecurity] with `mac: this`.
  ///
  /// Throws:
  /// - [ArgumentError] if this is `poly1305`, a one-time MAC, or if a
  ///   parameter is out of range (see [PBKDF2.new]).
  PBKDF2 pbkdf2(
    List<int> salt, {
    required int iterations,
    int keyLength = 64,
  }) =>
      PBKDF2(this, iterations, salt: salt, keyLength: keyLength);
}

/// Extension on [BlockHashBase] to get an [PBKDF2] instance
///
/// {@category Key derivation}
extension PBKDF2onBlockHashBase on BlockHashBase {
  /// Creates a [PBKDF2] instance that uses HMAC with this hash.
  ///
  /// Parameters:
  /// - [salt] should be a new random salt for each password.
  /// - [iterations] is the work factor. OWASP asks for at least 600,000 with
  ///   SHA-256, 210,000 with SHA-512 and 1,300,000 with SHA-1.
  /// - [keyLength] is the length of the derived key in bytes. Default: 64.
  ///   A key no longer than the hash output (32 bytes for SHA-256) costs one
  ///   pass of the [iterations]; each further block costs another.
  ///
  /// For a preset, use [PBKDF2.fromSecurity] with `mac: HMAC(this)`.
  PBKDF2 pbkdf2(
    List<int> salt, {
    required int iterations,
    int keyLength = 64,
  }) =>
      PBKDF2(HMAC(this), iterations, salt: salt, keyLength: keyLength);
}

/// PBKDF2 derived from [RFC-8018][rfc], which internally uses [sha256] hash
/// function for key derivation.
///
/// Parameters:
/// - [password] is the raw password to be encoded.
/// - [salt] should be a new random salt for each password, such as
///   `randomBytes(16)`.
/// - [iterations] is the work factor. OWASP asks for at least 600,000 with
///   SHA-256.
/// - [keyLength] is the length of the generated key in bytes. Default: 64.
///   A key of 32 bytes or less costs one pass of the [iterations]; 64 bytes
///   cost two.
///
/// The strength of the generated key depends on the number of [iterations].
/// The idea is to prevent a brute force attack on the original password by
/// making the key derivation time long. For a preset, use
/// [PBKDF2.fromSecurity], such as with [PBKDF2Security.owasp2].
///
/// Throws:
/// - [ArgumentError] if a parameter is out of range (see [PBKDF2.new]).
///
/// [rfc]: https://www.rfc-editor.org/rfc/rfc8018.html#section-5.2
///
/// {@category Key derivation}
HashDigest pbkdf2(
  List<int> password,
  List<int> salt,
  int iterations, [
  int keyLength = 64,
]) =>
    hmac_sha256
        .pbkdf2(salt, iterations: iterations, keyLength: keyLength)
        .convert(password);
