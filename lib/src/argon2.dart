// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:convertlib/convertlib.dart';
import 'package:hashlib/src/algorithms/argon2/argon2.dart';

export 'package:hashlib/src/algorithms/argon2/argon2.dart';

const _defaultSecurity = Argon2Security.good;

/// Verifies if the original [password] was derived from the [encoded]
/// Argon2 hash.
///
/// The encoded hash may look like this:
/// `$argon2i$v=19$m=16,t=2,p=1$c29tZSBzYWx0$u1eU6mZFG4/OOoTdAtM5SQ`
///
/// Pass only a hash from your own store: its parameters set the memory and
/// time this call spends, so a hash from elsewhere can ask for gigabytes. To
/// bound them, pass [maxMemoryKB], [maxIterations] or [maxParallelism], such
/// as the values your own hashes use; `null` sets no limit.
///
/// Throws:
/// - [FormatException] if [encoded] is not a complete Argon2 hash with
///   valid parameters, or if `m`, `t` or `p` is above its limit.
///
/// {@category Password hashing}
bool argon2Verify(
  String encoded,
  List<int> password, {
  int? maxMemoryKB,
  int? maxIterations,
  int? maxParallelism,
}) {
  var data = fromCrypt(encoded);
  var hash = data.hashBytes();
  if (hash == null) {
    throw FormatException('No password hash in the encoded string');
  }
  var instance = Argon2.fromEncoded(
    data,
    maxMemoryKB: maxMemoryKB,
    maxIterations: maxIterations,
    maxParallelism: maxParallelism,
  );
  return instance.verify(hash, password);
}

/// Encode a password using default Argon2d algorithm
///
/// Prefer [argon2id] for passwords, as RFC 9106 does: Argon2d reads memory
/// at addresses that depend on the password, which can leak it through
/// timing.
///
/// Parameters:
/// - [password] is the raw password to be encoded
/// - [salt] should be at least 8 bytes long. 16 bytes is recommended.
/// - [security] is the parameter choice for the algorithm.
/// - [hashLength] is the number of output bytes
/// - [key] is an optional key bytes to use; the copy made of it is zeroed
///   before this returns
/// - [personalization] is optional additional data bytes
///
/// {@category Password hashing}
Argon2HashDigest argon2d(
  List<int> password,
  List<int> salt, {
  int? hashLength,
  List<int>? key,
  List<int>? personalization,
  Argon2Security security = _defaultSecurity,
}) =>
    _convert(
      Argon2(
        salt: salt,
        type: Argon2Type.argon2d,
        hashLength: hashLength,
        iterations: security.t,
        parallelism: security.p,
        memorySizeKB: security.m,
        key: key,
        personalization: personalization,
      ),
      password,
    );

/// Encode a password using default Argon2i algorithm
///
/// Prefer [argon2id] for passwords, as RFC 9106 does: Argon2i is more open
/// to time-memory trade-off attacks, which crack it with less memory.
///
/// Parameters:
/// - [password] is the raw password to be encoded
/// - [salt] should be at least 8 bytes long. 16 bytes is recommended.
/// - [security] is the parameter choice for the algorithm.
/// - [hashLength] is the number of output bytes
/// - [key] is an optional key bytes to use; the copy made of it is zeroed
///   before this returns
/// - [personalization] is optional additional data bytes
///
/// {@category Password hashing}
Argon2HashDigest argon2i(
  List<int> password,
  List<int> salt, {
  int? hashLength,
  List<int>? key,
  List<int>? personalization,
  Argon2Security security = _defaultSecurity,
}) =>
    _convert(
      Argon2(
        salt: salt,
        type: Argon2Type.argon2i,
        hashLength: hashLength,
        iterations: security.t,
        parallelism: security.p,
        memorySizeKB: security.m,
        key: key,
        personalization: personalization,
      ),
      password,
    );

/// Encode a password using default Argon2id algorithm
///
/// Parameters:
/// - [password] is the raw password to be encoded
/// - [salt] should be at least 8 bytes long. 16 bytes is recommended.
/// - [security] is the parameter choice for the algorithm.
/// - [hashLength] is the number of output bytes
/// - [key] is an optional key bytes to use; the copy made of it is zeroed
///   before this returns
/// - [personalization] is optional additional data bytes
///
/// {@category Password hashing}
Argon2HashDigest argon2id(
  List<int> password,
  List<int> salt, {
  int? hashLength,
  List<int>? key,
  List<int>? personalization,
  Argon2Security security = _defaultSecurity,
}) =>
    _convert(
      Argon2(
        salt: salt,
        type: Argon2Type.argon2id,
        hashLength: hashLength,
        iterations: security.t,
        parallelism: security.p,
        memorySizeKB: security.m,
        key: key,
        personalization: personalization,
      ),
      password,
    );

/// Hashes [password] with [argon2], then zeroes its copy of the key.
Argon2HashDigest _convert(Argon2 argon2, List<int> password) {
  try {
    return argon2.convert(password);
  } finally {
    argon2.dispose();
  }
}
