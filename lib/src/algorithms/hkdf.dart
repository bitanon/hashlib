// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:hashlib/src/core/hash_digest.dart';
import 'package:hashlib/src/core/kdf_base.dart';
import 'package:hashlib/src/core/mac_base.dart';
import 'package:hashlib/src/core/wipe.dart';
import 'package:hashlib/src/hmac.dart';
import 'package:hashlib/src/poly1305.dart';

/// HMAC-based Extract-and-Expand Key Derivation Function (HKDF), as defined
/// in [RFC 5869][rfc].
///
/// HKDF turns input keying material (IKM) of any quality into one or more
/// cryptographically strong keys. It runs in two stages:
///
/// - [extract]: `PRK = MAC(salt, IKM)` concentrates the entropy of the IKM
///   into a fixed-length pseudorandom key.
/// - [expand]: `OKM = T(1) | T(2) | ...`, where
///   `T(i) = MAC(PRK, T(i - 1) | info | i)`, stretches the PRK into
///   [derivedKeyLength] bytes of output keying material bound to [info].
///
/// [convert] runs both stages. Use [expand] alone when the input is already a
/// pseudorandom key (for example, in TLS 1.3 key schedules).
///
/// **Note**: HKDF is designed for high-entropy inputs such as Diffie-Hellman
/// shared secrets. It is not a password hash: use Argon2, scrypt or PBKDF2
/// for passwords.
///
/// [rfc]: https://www.rfc-editor.org/rfc/rfc5869
///
/// {@category Key derivation}
final class HKDF extends KeyDerivatorBase {
  @override
  String get name => '${algo.name}/HKDF';

  /// The MAC algorithm used for both stages, e.g. `HMAC(sha256)`.
  final MACHash algo;

  /// The optional salt for [extract]. When `null`, a string of [hashLength]
  /// zero bytes is used, as specified by RFC 5869.
  final List<int>? salt;

  /// The optional context and application specific information for [expand].
  final List<int> info;

  /// The output length in bytes of the underlying MAC.
  final int hashLength;

  @override
  final int derivedKeyLength;

  const HKDF._({
    required this.algo,
    required this.salt,
    required this.info,
    required this.hashLength,
    required this.derivedKeyLength,
  });

  /// Creates an HKDF instance.
  ///
  /// Parameters:
  /// - [mac] is the MAC algorithm, e.g. `HMAC(sha256)` or `sha256.hmac`.
  /// - [salt] is the optional salt. Default: [hashLength] zero bytes.
  /// - [info] is the optional context information. Default: empty.
  /// - [keyLength] is the output length in bytes, between 1 and
  ///   `255 * hashLength`. Default: [hashLength].
  ///
  /// Throws [ArgumentError] if [mac] is `poly1305`, a one-time MAC, or if
  /// [keyLength] is out of range.
  factory HKDF(
    MACHash mac, {
    List<int>? salt,
    List<int>? info,
    int? keyLength,
  }) {
    if (identical(mac, poly1305)) {
      throw ArgumentError('Poly1305 is a one-time MAC; use HMAC instead');
    }
    // An HMAC is as long as its hash, whose sink costs no hashing to make;
    // a keyed sink of the MAC hashes a padded key first.
    final hashLength = mac is HMAC
        ? mac.algo.createSink().hashLength
        : mac.by(const <int>[]).createSink().hashLength;
    keyLength ??= hashLength;
    if (keyLength < 1 || keyLength > 255 * hashLength) {
      throw ArgumentError.value(
        keyLength,
        'keyLength',
        'must be between 1 and ${255 * hashLength}',
      );
    }
    return HKDF._(
      algo: mac,
      salt: salt,
      info: info ?? const <int>[],
      hashLength: hashLength,
      derivedKeyLength: keyLength,
    );
  }

  /// HKDF-Extract: derives a pseudorandom key of [hashLength] bytes from the
  /// input keying material [ikm].
  HashDigest extract(List<int> ikm) =>
      algo.sign(salt ?? Uint8List(hashLength), ikm);

  /// HKDF-Expand: derives [derivedKeyLength] bytes of output keying material
  /// from the pseudorandom key [prk].
  HashDigest expand(List<int> prk) {
    int i, j, k;
    Uint8List block = Uint8List(0);
    final result = Uint8List(derivedKeyLength);
    final mac = algo.by(prk);
    final sink = mac.createSink();
    final counter = Uint8List(1);
    k = 0;
    for (i = 1; k < derivedKeyLength; i++) {
      // T(i) = MAC(PRK, T(i - 1) | info | i)
      sink.reset();
      sink.add(block);
      sink.add(info);
      counter[0] = i;
      sink.add(counter);
      wipe(block);
      block = sink.$finalize();
      for (j = 0; j < block.length && k < derivedKeyLength; j++, k++) {
        result[k] = block[j];
      }
    }
    wipe(block);
    sink.dispose();
    mac.dispose();
    return HashDigest(result);
  }

  /// Derives [derivedKeyLength] bytes of output keying material from the
  /// input keying material [ikm] by running [extract] then [expand].
  @override
  HashDigest convert(List<int> ikm) {
    final prk = extract(ikm).bytes;
    final okm = expand(prk);
    wipe(prk);
    return okm;
  }
}
