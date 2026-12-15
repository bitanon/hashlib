// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:hashlib/src/algorithms/hkdf.dart';
import 'package:hashlib/src/core/block_hash.dart';
import 'package:hashlib/src/core/hash_digest.dart';
import 'package:hashlib/src/core/mac_base.dart';
import 'package:hashlib/src/hmac.dart';

export 'algorithms/hkdf.dart' show HKDF;

/// Extension to derive keys with [HKDF] from a [MACHash] instance.
///
/// {@category Key derivation}
extension HKDFonMACHash on MACHash {
  /// Creates an [HKDF] instance using this MAC algorithm.
  ///
  /// Parameters:
  /// - [salt] is the optional salt. Default: zero bytes of the MAC length.
  /// - [info] is the optional context information. Default: empty.
  /// - [keyLength] is the output length in bytes. Default: the MAC length.
  ///
  /// Throws [ArgumentError] if this is `poly1305`, a one-time MAC, or if
  /// [keyLength] is out of range.
  HKDF hkdf({
    List<int>? salt,
    List<int>? info,
    int? keyLength,
  }) =>
      HKDF(this, salt: salt, info: info, keyLength: keyLength);
}

/// Extension to derive keys with [HKDF] from a [BlockHashBase] instance,
/// using HMAC with that hash algorithm.
///
/// {@category Key derivation}
extension HKDFonBlockHashBase on BlockHashBase {
  /// Creates an [HKDF] instance using HMAC with this hash algorithm.
  ///
  /// Parameters:
  /// - [salt] is the optional salt. Default: zero bytes of the hash length.
  /// - [info] is the optional context information. Default: empty.
  /// - [keyLength] is the output length in bytes. Default: the hash length.
  HKDF hkdf({
    List<int>? salt,
    List<int>? info,
    int? keyLength,
  }) =>
      HKDF(HMAC(this), salt: salt, info: info, keyLength: keyLength);
}

/// Derives a key from the input keying material [ikm] using HKDF with
/// HMAC-SHA256, as defined in [RFC 5869][rfc].
///
/// Parameters:
/// - [ikm] is the input keying material.
/// - [salt] is the optional salt. Default: 32 zero bytes.
/// - [info] is the optional context information. Default: empty.
/// - [keyLength] is the output length in bytes, between 1 and 8160.
///   Default: 32.
///
/// [rfc]: https://www.rfc-editor.org/rfc/rfc5869
///
/// {@category Key derivation}
HashDigest hkdf(
  List<int> ikm, {
  List<int>? salt,
  List<int>? info,
  int? keyLength,
}) =>
    hmac_sha256.hkdf(salt: salt, info: info, keyLength: keyLength).convert(ikm);
